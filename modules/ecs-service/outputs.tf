output "cluster_name" {
  description = "ECS cluster name."
  value       = local.cluster_name
}

output "cluster_arn" {
  description = "ECS cluster ARN."
  value       = local.cluster_arn
}

output "service_name" {
  description = "ECS service name."
  value       = aws_ecs_service.this.name
}

output "service_arn" {
  description = "ECS service ARN."
  value       = aws_ecs_service.this.id
}

output "task_definition_arn" {
  description = "Latest task definition ARN."
  value       = aws_ecs_task_definition.this.arn
}

output "task_security_group_id" {
  description = "Security group attached to tasks — use as source in RDS/Redis SGs."
  value       = aws_security_group.tasks.id
}

output "task_role_arn" {
  description = "IAM role assumed by the container itself (for AWS API calls)."
  value       = aws_iam_role.task.arn
}

output "task_role_name" {
  description = "Task role name (for attaching additional policies from outside)."
  value       = aws_iam_role.task.name
}

output "execution_role_arn" {
  description = "IAM role used by ECS to pull images / write logs / read secrets."
  value       = aws_iam_role.execution.arn
}

output "log_group_name" {
  description = "CloudWatch log group for container logs."
  value       = aws_cloudwatch_log_group.this.name
}
