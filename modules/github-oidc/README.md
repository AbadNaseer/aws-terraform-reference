# `github-oidc` module

Lets GitHub Actions authenticate to AWS with short-lived credentials — **no static access keys stored anywhere**. Uses OIDC federation scoped to specific repos and refs.

## What it creates

- **OIDC provider** for `token.actions.githubusercontent.com` (skip with `create_oidc_provider = false` if one already exists)
- **IAM role** with a trust policy that only allows AssumeRoleWithWebIdentity from the repos and refs you specify
- Optional managed policy attachments + inline policy for least-privilege deploy permissions

## Usage

```hcl
module "ci_oidc" {
  source = "../../modules/github-oidc"

  role_name = "github-actions-deploy-prod"

  github_repositories = ["AbadNaseer/my-app"]
  allowed_refs = [
    "refs/heads/main",
    "environment:prod",
  ]

  # Minimum permissions to push images + update ECS service
  inline_policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchCheckLayerAvailability",
          "ecr:CompleteLayerUpload",
          "ecr:InitiateLayerUpload",
          "ecr:PutImage",
          "ecr:UploadLayerPart",
          "ecs:UpdateService",
          "ecs:DescribeServices",
          "ecs:DescribeTaskDefinition",
          "ecs:RegisterTaskDefinition",
          "iam:PassRole",
        ]
        Resource = "*"
      },
    ]
  })

  tags = { Environment = "prod" }
}

output "deploy_role_arn" {
  value = module.ci_oidc.role_arn
}
```

## Then in your workflow

```yaml
permissions:
  id-token: write   # required for OIDC
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::ACCOUNT_ID:role/github-actions-deploy-prod
          aws-region: us-east-1
```

## Why this matters

Stored AWS keys in GitHub secrets are the #1 way production environments get compromised. OIDC federation means the token is ephemeral (expires in minutes), scoped (this repo, this branch only), and rotated automatically. No secret to leak.
