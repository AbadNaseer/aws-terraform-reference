output "alb_dns_name" {
  description = "Public DNS of the ALB. Point your Route53 record here."
  value       = module.alb.alb_dns_name
}

output "alb_zone_id" {
  description = "ALB hosted zone ID (for Route53 alias records)."
  value       = module.alb.alb_zone_id
}

output "db_endpoint" {
  description = "RDS endpoint."
  value       = module.db.endpoint
  sensitive   = true
}

output "db_secret_arn" {
  description = "Secrets Manager ARN with DB credentials."
  value       = module.db.connection_secret_arn
}

output "ecs_cluster" {
  description = "ECS cluster name."
  value       = module.api.cluster_name
}

output "ecs_service" {
  description = "ECS service name."
  value       = module.api.service_name
}

output "dashboard_url" {
  description = "CloudWatch dashboard URL."
  value       = module.obs.dashboard_url
}

output "ci_deploy_role_arn" {
  description = "IAM role ARN GitHub Actions should assume (null if OIDC not configured)."
  value       = length(module.ci_oidc) > 0 ? module.ci_oidc[0].role_arn : null
}
