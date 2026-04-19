# `vpc` module

3-AZ VPC with public, private, and database subnet tiers, NAT gateways, VPC flow logs, and a free S3 gateway endpoint.

## What it creates

- **VPC** with DNS support + DNS hostnames
- **Subnets** — 3 public, 3 private (app), 3 database — tagged for EKS ELB discovery
- **NAT Gateways** — one per AZ (HA), or one shared (cost-optimized via `single_nat_gateway = true`)
- **Route tables** — one public, one per NAT-backed private, one shared database (no egress)
- **S3 gateway endpoint** — keeps S3 traffic off NAT, saves money
- **VPC flow logs** to CloudWatch (REJECT traffic by default, configurable)
- **DB subnet group** ready for RDS

## Usage

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name       = "prod"
  cidr_block = "10.0.0.0/16"
  azs        = ["us-east-1a", "us-east-1b", "us-east-1c"]

  single_nat_gateway = false  # HA: one NAT per AZ

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}
```

## Cost note

Three NAT Gateways are ~$96/mo *before* data processing. For dev/staging set `single_nat_gateway = true` to collapse to one. For prod keep it at one-per-AZ — losing a NAT takes the corresponding AZ offline for egress.
