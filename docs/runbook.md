# Runbook

Day-2 operations for a deployment built from this reference.

## Deploy a new application version

The Terraform-managed ECS service intentionally **ignores `desired_count`** on updates, so scaling activity during a release does not fight Terraform. Image rollouts happen via the application repo's CI/CD, not `terraform apply`.

Typical flow from a GitHub Actions deploy workflow in your **application** repo:

```bash
# Build + push image to ECR
docker build -t $ECR_URI:$SHA .
docker push $ECR_URI:$SHA

# Register new task definition revision with the new image
aws ecs register-task-definition \
  --family "$TASK_FAMILY" \
  --cli-input-json "$(aws ecs describe-task-definition \
    --task-definition "$TASK_FAMILY" \
    --query 'taskDefinition' \
    | jq --arg img "$ECR_URI:$SHA" \
        '.containerDefinitions[0].image = $img | del(.taskDefinitionArn, .revision, .status, .requiresAttributes, .compatibilities, .registeredAt, .registeredBy)')"

# Update service to use the new revision
aws ecs update-service \
  --cluster "$CLUSTER" \
  --service "$SERVICE" \
  --force-new-deployment
```

The deployment circuit breaker will **auto-rollback** if tasks fail health checks.

## Manual rollback

If a bad deploy slipped past the circuit breaker (e.g., passes health checks but returns 5xx for one code path):

```bash
# List task definition revisions
aws ecs list-task-definitions --family-prefix "$TASK_FAMILY" --sort DESC

# Roll back to a known-good revision
aws ecs update-service \
  --cluster "$CLUSTER" \
  --service "$SERVICE" \
  --task-definition "$TASK_FAMILY:<N>"
```

## Exec into a running task

SSM session-manager is wired in via the task role. No SSH, no bastion.

```bash
aws ecs execute-command \
  --cluster "$CLUSTER" \
  --task "$TASK_ARN" \
  --container "$CONTAINER_NAME" \
  --interactive \
  --command "/bin/sh"
```

Find running task ARNs with `aws ecs list-tasks --cluster $CLUSTER --service-name $SERVICE`.

## Rotate the database password

The password is managed by `random_password` and stored in Secrets Manager. Rotation is a three-step flow:

1. Taint the password resource to force regeneration:
   ```bash
   cd example/
   terraform taint 'module.db.random_password.master'
   ```
2. `terraform apply` — this generates a new password, updates the RDS master password, and writes the new value into Secrets Manager.
3. Force-new-deployment the ECS service so tasks pick up the rotated secret:
   ```bash
   aws ecs update-service --cluster "$CLUSTER" --service "$SERVICE" --force-new-deployment
   ```

The service will do a rolling replace; there is no downtime if `desired_count >= 2`.

## Respond to a drift alert

The weekly `terraform-drift` workflow opens a GitHub issue when the plan shows unexpected changes. Triage:

1. Read the plan output in the issue.
2. If the drift is a **manual change made out-of-band** — decide whether to codify (update Terraform to match) or revert (`terraform apply` to restore).
3. If the drift is **AWS-side** (provider default changed, upstream resource re-created) — usually safe to `apply`, but read the diff carefully.

Never close a drift issue without either applying or explicitly reverting. Drift that sits unacknowledged is a slow-motion outage.

## Respond to alarms

The observability module ships these alarms to SNS. Email subscriptions require confirmation.

| Alarm | Usual cause | First check |
|---|---|---|
| `alb-5xx` | Task health, application bug, DB unavailable | ECS service events, RDS status |
| `alb-unhealthy-hosts` | Health check failing | `/healthz` on a task (exec in), SG rules |
| `ecs-cpu` | Traffic spike, runaway code | CloudWatch dashboard, scale-out events |
| `ecs-memory` | Memory leak, under-provisioned | Task definition memory, recent deploys |
| `rds-cpu` | Missing index, expensive query | Performance Insights, slow-query log |
| `rds-connections` | Pool leak, retry storm | App connection pool config |
| `rds-free-storage` | Normal growth or runaway log table | gp3 autoscaling max, log retention |

All alarms have both `alarm_actions` and `ok_actions` wired to SNS, so resolution is visible too.

## Add a GitHub repo to the OIDC trust

Edit `example/main.tf`:

```hcl
module "ci_oidc" {
  github_repositories = [
    "AbadNaseer/your-service",
    "AbadNaseer/another-service",   # add here
  ]
}
```

Then `terraform apply`. The trust policy regenerates with the new subject. Repos are authorized per-ref according to `allowed_refs` (defaults to `refs/heads/main` in prod).

## Enable remote state (recommended before first prod apply)

Uncomment the `backend "s3"` block in `example/versions.tf` and fill in your bucket/table names. Before doing so, bootstrap the bucket and DynamoDB lock table in a separate, minimal Terraform configuration — they have to exist before the backend can initialize.

```hcl
backend "s3" {
  bucket         = "my-tfstate-bucket"
  key            = "aws-reference/prod/terraform.tfstate"
  region         = "us-east-1"
  dynamodb_table = "terraform-locks"
  encrypt        = true
}
```

Then `terraform init -migrate-state` to move from local to remote.

## Destroy

```bash
cd example/
terraform destroy
```

In prod, `deletion_protection` is on for the ALB and RDS. Clear those flags with an `apply` before destroying.
