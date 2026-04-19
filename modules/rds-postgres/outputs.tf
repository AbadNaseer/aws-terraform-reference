output "db_instance_id" {
  description = "RDS instance identifier."
  value       = aws_db_instance.this.id
}

output "db_instance_arn" {
  description = "RDS instance ARN."
  value       = aws_db_instance.this.arn
}

output "endpoint" {
  description = "Connection endpoint (host:port)."
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "DB host address."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "DB port."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Initial database name."
  value       = aws_db_instance.this.db_name
}

output "security_group_id" {
  description = "DB security group ID."
  value       = aws_security_group.db.id
}

output "connection_secret_arn" {
  description = "Secrets Manager ARN holding the JSON credentials bundle. Pass to ECS as a secret env."
  value       = aws_secretsmanager_secret.db.arn
}

output "connection_secret_name" {
  description = "Secrets Manager secret name."
  value       = aws_secretsmanager_secret.db.name
}
