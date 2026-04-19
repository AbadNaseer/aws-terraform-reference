# `ecs-service` module

ECS Fargate service wired to an ALB target group, with auto-scaling, execute-command, circuit-breaker rollback, and proper IAM role separation.

## What it creates

- **ECS cluster** — created if one isn't provided, Container Insights on, FARGATE + FARGATE_SPOT capacity providers
- **Task definition** — awsvpc networking, linux/x86_64, configurable CPU/memory
- **Service** — deployment circuit breaker with auto-rollback, execute-command enabled, grace period for slow starters
- **Security group** — ingress only from the ALB SG (no public exposure)
- **IAM** — split execution role (ECR, logs, secrets) and task role (app-level AWS calls)
- **Auto-scaling** — target tracking on CPU with fast scale-out, conservative scale-in
- **CloudWatch log group** — retention-configurable

## Usage

```hcl
module "api" {
  source = "../../modules/ecs-service"

  name                  = "api"
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn

  container_image = "1234567890.dkr.ecr.us-east-1.amazonaws.com/api:v1.2.3"
  container_port  = 8080

  cpu    = 1024
  memory = 2048

  min_capacity           = 3
  max_capacity           = 30
  target_cpu_utilization = 60

  environment = {
    LOG_LEVEL = "info"
    NODE_ENV  = "production"
  }

  secrets = {
    DATABASE_URL = module.db.connection_secret_arn
  }

  tags = { Environment = "prod" }
}
```

## Safe-by-default choices

- `deployment_circuit_breaker` enabled with auto-rollback — a bad image won't degrade the service silently
- `desired_count` is `ignore_changes`'d — scaling policies own the replica count, not Terraform
- `assign_public_ip = false` — tasks are private; egress via NAT
- Execute-command on by default — IAM-gated shell access to a task for debugging without SSH
