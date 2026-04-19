# aws-terraform-reference

A production-grade reference architecture for running a containerized web service on AWS — written in plain, composable Terraform modules with no wrappers.

Drop-in blueprint for teams that want: **VPC → ALB + WAF → ECS Fargate → RDS Postgres**, with observability, GitHub Actions OIDC deploys, and dev/prod branching baked in.

```
┌──────────────┐
│   Internet   │
└──────┬───────┘
       │ HTTPS (TLS 1.3)
       ▼
 ┌───────────┐     ┌───────────────┐
 │   WAFv2   │ ──► │  ALB (public) │
 └───────────┘     └──────┬────────┘
                          │
                  ┌───────▼────────┐
                  │  ECS Fargate   │  ← Auto-scale on CPU
                  │  (private net) │    Secrets → Secrets Manager
                  └───────┬────────┘
                          │ SG ➔ SG
                  ┌───────▼────────┐
                  │ RDS Postgres   │  ← Multi-AZ (prod)
                  │  (isolated)    │    gp3 autoscaling
                  └────────────────┘

 Observability: CloudWatch dashboard + 7 alarms → SNS → email
 Deploys:      GitHub Actions OIDC (no long-lived AWS keys)
```

## Why this exists

Most public Terraform examples are either toy-tier (single `main.tf`, hardcoded values) or over-abstracted Terragrunt + module-of-modules monsters that hide what AWS actually does.

This repo sits in the middle: **six focused modules, one composition file, prod/dev branching via a single `is_prod` local**. You can read the whole thing in an afternoon and ship it the next day.

## What you get

| Module | Purpose | Highlights |
|---|---|---|
| [`modules/vpc`](modules/vpc/) | 3-AZ VPC | Public / private / isolated DB subnets, NAT GWs (per-AZ for prod, single for dev), S3 gateway endpoint, VPC flow logs |
| [`modules/alb`](modules/alb/) | Application Load Balancer | HTTP→HTTPS 301, TLS 1.3, `drop_invalid_header_fields`, `/healthz` target group |
| [`modules/waf`](modules/waf/) | WAFv2 (regional) | AWS managed rule groups, SQLi, IP reputation, per-IP rate limit, optional geo-block, logging with header redaction |
| [`modules/ecs-service`](modules/ecs-service/) | ECS Fargate service | Container Insights, split exec/task IAM, SSM execute-command, circuit breaker + auto-rollback, target-tracking autoscale |
| [`modules/rds-postgres`](modules/rds-postgres/) | RDS Postgres 16 | Multi-AZ, gp3 autoscaling, enhanced monitoring, Performance Insights, Secrets Manager JSON bundle |
| [`modules/github-oidc`](modules/github-oidc/) | GitHub Actions OIDC | No long-lived AWS keys; trust scoped to `repo:sub` per ref/environment |
| [`modules/observability`](modules/observability/) | CloudWatch + SNS | Dashboard (ALB / ECS / RDS) + 7 alarms with alarm + OK actions |

## Quick start

```bash
# 1. Clone
git clone https://github.com/AbadNaseer/aws-terraform-reference.git
cd aws-terraform-reference/example

# 2. Configure
cp terraform.tfvars.example terraform.tfvars
$EDITOR terraform.tfvars      # set region, project, certificate_arn

# 3. Provision (dev defaults are cheap: single NAT, t4g.micro RDS, 2 tasks)
terraform init
terraform plan
terraform apply
```

Outputs include the ALB DNS name (point Route53 at it), the RDS secret ARN, and the GitHub Actions deploy role ARN if you configured it.

## Dev vs prod

A single `local.is_prod = var.environment == "prod"` in [`example/main.tf`](example/main.tf) flips these knobs:

| Knob | dev | prod |
|---|---|---|
| NAT gateways | 1 (shared) | 3 (one per AZ) |
| ALB deletion protection | off | on |
| WAF rate limit / 5min | 10,000 | 2,000 |
| ECS CPU / memory | 256 / 512 | 1024 / 2048 |
| ECS desired / max tasks | 2 / 5 | 3 / 30 |
| RDS instance class | `db.t4g.micro` | `db.t4g.medium` |
| RDS Multi-AZ | off | on |
| RDS deletion protection | off | on |
| RDS final snapshot | skip | take |

## CI/CD

Three workflows under `.github/workflows/`:

- **[`terraform-plan.yml`](.github/workflows/terraform-plan.yml)** — on PR: `fmt` + `validate` + `tflint` + `tfsec` + `checkov`, then plan and post as PR comment.
- **[`terraform-apply.yml`](.github/workflows/terraform-apply.yml)** — on merge to `main`: plan + apply, gated by `production` environment.
- **[`terraform-drift.yml`](.github/workflows/terraform-drift.yml)** — weekly cron: `plan -detailed-exitcode`, open GitHub issue if drift is found.

All three auth to AWS via **GitHub OIDC** — no long-lived access keys in CI. Bootstrap steps:

1. `apply` with `github_repositories = ["YourUser/your-repo"]` to provision the OIDC provider + deploy role.
2. Set repo variables: `AWS_PLAN_ROLE_ARN`, `AWS_APPLY_ROLE_ARN`, `AWS_REGION`.
3. (Recommended) Create a `production` GitHub Environment with required reviewers for the apply role.

## Security posture

- **TLS 1.3** on the ALB, plain HTTP 301-redirected.
- **WAFv2** in front of the ALB with managed rule groups + per-IP rate limiting.
- **Private subnets** for all compute. ALB is the only public component.
- **SG → SG** ingress rules (no CIDR allowlists for internal traffic).
- **Secrets Manager** for DB credentials — the container reads them via ECS `secrets`, never env vars from state.
- **Encryption at rest** on RDS, CloudWatch Logs, and S3 (where applicable).
- **VPC flow logs** (REJECT traffic) shipped to CloudWatch Logs.
- **Least-privilege IAM** — ECS task and execution roles are separate; OIDC trust is scoped to specific repo + ref.

Scanned on every PR with `tfsec` and `checkov`.

## Repo layout

```
aws-terraform-reference/
├── example/                   # Composition — wires all modules together
├── modules/
│   ├── vpc/
│   ├── alb/
│   ├── waf/
│   ├── ecs-service/
│   ├── rds-postgres/
│   ├── github-oidc/
│   └── observability/
├── docs/
│   ├── architecture.md        # Traffic flow, trust boundaries, decisions
│   └── runbook.md             # Day-2 ops: deploys, rollbacks, secret rotation
└── .github/workflows/         # plan / apply / drift
```

## Requirements

- Terraform `>= 1.6.0`
- AWS provider `>= 5.40.0`
- An AWS account with an ACM certificate in the deploy region

## Further reading

- [docs/architecture.md](docs/architecture.md) — traffic flow, trust boundaries, design decisions
- [docs/runbook.md](docs/runbook.md) — day-2 operations, deploys, rollbacks, incident response

## License

MIT — see [LICENSE](LICENSE).

## Author

Built by **[Abad Naseer](https://github.com/AbadNaseer)** — DevOps & Cloud Engineer, founder of [FalcoFlow](https://falcoflow.com).
