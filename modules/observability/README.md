# `observability` module

CloudWatch dashboard + alarms covering the ALB, ECS service, and RDS instance. SNS topic for alarm fan-out — plug PagerDuty, Slack, or email subscribers into it.

## Alarms

| Alarm | Metric | Default threshold |
|-------|--------|-------------------|
| `alb-5xx` | `HTTPCode_Target_5XX_Count` | > 10/min (2 consecutive) |
| `alb-unhealthy-hosts` | `UnHealthyHostCount` | > 0 (2 consecutive) |
| `ecs-cpu` | `CPUUtilization` | > 80% for 3 min |
| `ecs-memory` | `MemoryUtilization` | > 80% for 3 min |
| `rds-cpu` | `CPUUtilization` | > 80% for 3 min |
| `rds-connections` | `DatabaseConnections` | > 80 avg |
| `rds-free-storage` | `FreeStorageSpace` | < 10 GiB |

Every alarm has both `alarm_actions` and `ok_actions` → SNS, so recovery pings close the loop.

## Dashboard widgets

- ALB request rate + 4xx/5xx counts
- ALB target latency (p50 / p95 / p99)
- ECS CPU & memory utilization
- RDS CPU / connections / freeable memory

## Usage

```hcl
module "obs" {
  source = "../../modules/observability"

  name = "api-prod"

  alb_arn_suffix          = module.alb.alb_arn  # use .arn_suffix in production
  target_group_arn_suffix = module.alb.target_group_arn

  ecs_cluster_name = module.api.cluster_name
  ecs_service_name = module.api.service_name
  rds_instance_id  = module.db.db_instance_id

  alarm_email = "oncall@example.com"

  tags = { Environment = "prod" }
}
```

> **Note on `arn_suffix`** — the ALB and target group modules expose full ARNs. For CloudWatch dimensions you need just the suffix (`app/name/hash`). Production use: expose `arn_suffix` from those modules and wire here.
