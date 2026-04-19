# `waf` module

Regional WAFv2 Web ACL associated with an ALB. Ships with AWS-managed rule groups covering the OWASP baseline plus per-IP rate limiting.

## Rules (in priority order)

| # | Rule | Action |
|---|------|--------|
| 10 | `AWSManagedRulesCommonRuleSet` | Managed |
| 20 | `AWSManagedRulesKnownBadInputsRuleSet` | Managed |
| 30 | `AWSManagedRulesAmazonIpReputationList` | Managed |
| 40 | `AWSManagedRulesSQLiRuleSet` | Managed |
| 50 | Per-IP rate limit (default 2000 / 5min) | Block |
| 60 | Geo-block (opt-in) | Block |

## Usage

```hcl
module "waf" {
  source = "../../modules/waf"

  name                = "api"
  alb_arn             = module.alb.alb_arn
  rate_limit_per_5min = 1000

  # Optional geo-block
  blocked_country_codes = ["RU", "KP"]

  tags = { Environment = "prod" }
}
```

## Logging

Full request sampling to CloudWatch log group `aws-waf-logs-<name>`. `Authorization` and `Cookie` headers are redacted.
