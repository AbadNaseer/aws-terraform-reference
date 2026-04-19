# `alb` module

Public-facing Application Load Balancer with HTTPS termination, HTTP→HTTPS redirect, and a target group wired for ECS/Fargate (IP target type).

## What it creates

- **ALB** — internet-facing, deletion-protected by default, cross-zone LB enabled, `drop_invalid_header_fields = true`
- **Security group** — ingress 80/443 from `allowed_cidrs` (default: `0.0.0.0/0`)
- **Listeners**
  - `:80` — 301 redirect to HTTPS
  - `:443` — HTTPS with TLS 1.3 policy, forwards to target group
- **Target group** — `ip` target type (for Fargate), health checks on `/healthz` by default, fast deregistration for quick deploys
- **Access logs** — optional, writes to caller-provided S3 bucket

## Usage

```hcl
module "alb" {
  source = "../../modules/alb"

  name              = "api"
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = aws_acm_certificate.api.arn

  target_port       = 8080
  health_check_path = "/healthz"

  tags = { Environment = "prod" }
}
```

## Security notes

- TLS policy defaults to `ELBSecurityPolicy-TLS13-1-2-2021-06` — TLS 1.3 preferred, TLS 1.2 floor
- `drop_invalid_header_fields = true` protects against request smuggling
- Deletion protection on by default — disable explicitly for dev
