locals {
  name = "${var.project}-${var.environment}"

  is_prod = var.environment == "prod"
}

# ---------------------------------------------------------------------------
# Network
# ---------------------------------------------------------------------------

module "vpc" {
  source = "../modules/vpc"

  name       = local.name
  cidr_block = var.vpc_cidr
  azs        = var.azs

  single_nat_gateway = !local.is_prod
  enable_flow_logs   = true

  tags = { Environment = var.environment }
}

# ---------------------------------------------------------------------------
# Load balancer + WAF
# ---------------------------------------------------------------------------

module "alb" {
  source = "../modules/alb"

  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = var.certificate_arn

  target_port       = var.container_port
  health_check_path = "/"

  enable_deletion_protection = local.is_prod

  tags = { Environment = var.environment }
}

module "waf" {
  source = "../modules/waf"

  name                = local.name
  alb_arn             = module.alb.alb_arn
  rate_limit_per_5min = local.is_prod ? 2000 : 10000

  tags = { Environment = var.environment }
}

# ---------------------------------------------------------------------------
# ECS Fargate service
# ---------------------------------------------------------------------------

module "api" {
  source = "../modules/ecs-service"

  name                  = "${local.name}-api"
  vpc_id                = module.vpc.vpc_id
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.alb.alb_security_group_id
  target_group_arn      = module.alb.target_group_arn

  container_image = var.container_image
  container_port  = var.container_port

  cpu    = local.is_prod ? 1024 : 256
  memory = local.is_prod ? 2048 : 512

  desired_count = local.is_prod ? 3 : 2
  min_capacity  = local.is_prod ? 3 : 1
  max_capacity  = local.is_prod ? 30 : 5

  environment = {
    ENVIRONMENT = var.environment
    REGION      = var.region
  }

  secrets = {
    DATABASE_URL = module.db.connection_secret_arn
  }

  tags = { Environment = var.environment }
}

# ---------------------------------------------------------------------------
# Database
# ---------------------------------------------------------------------------

module "db" {
  source = "../modules/rds-postgres"

  name                       = "${local.name}-db"
  vpc_id                     = module.vpc.vpc_id
  db_subnet_group_name       = module.vpc.db_subnet_group_name
  allowed_security_group_ids = [module.api.task_security_group_id]

  instance_class    = local.is_prod ? "db.t4g.medium" : "db.t4g.micro"
  allocated_storage = local.is_prod ? 50 : 20
  multi_az          = local.is_prod

  deletion_protection = local.is_prod
  skip_final_snapshot = !local.is_prod

  parameters = [
    { name = "log_statement", value = "ddl" },
    { name = "log_min_duration_statement", value = "500" },
  ]

  tags = { Environment = var.environment }
}

# ---------------------------------------------------------------------------
# GitHub Actions OIDC (only if repos were provided)
# ---------------------------------------------------------------------------

module "ci_oidc" {
  count  = length(var.github_repositories) > 0 ? 1 : 0
  source = "../modules/github-oidc"

  role_name           = "${local.name}-deploy"
  github_repositories = var.github_repositories
  allowed_refs        = local.is_prod ? ["refs/heads/main"] : ["refs/heads/*"]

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
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer",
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

  tags = { Environment = var.environment }
}

# ---------------------------------------------------------------------------
# Observability
# ---------------------------------------------------------------------------

module "obs" {
  source = "../modules/observability"

  name = local.name

  alb_arn_suffix          = module.alb.alb_arn_suffix
  target_group_arn_suffix = module.alb.target_group_arn_suffix

  ecs_cluster_name = module.api.cluster_name
  ecs_service_name = module.api.service_name
  rds_instance_id  = module.db.db_instance_id

  alarm_email = var.alarm_email

  tags = { Environment = var.environment }
}
