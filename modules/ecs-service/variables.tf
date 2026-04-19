variable "name" {
  description = "Name of the ECS service (and derived resources)."
  type        = string
}

variable "cluster_name" {
  description = "Name of an existing ECS cluster. Leave null to create one."
  type        = string
  default     = null
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs where the tasks run."
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group ID of the ALB — allowed ingress to tasks."
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group ARN to register tasks with."
  type        = string
}

variable "container_image" {
  description = "Container image (e.g. ECR URI + tag)."
  type        = string
}

variable "container_port" {
  description = "Port the container listens on (and the ALB forwards to)."
  type        = number
  default     = 8080
}

variable "cpu" {
  description = "Task CPU units (256, 512, 1024, 2048, 4096...)."
  type        = number
  default     = 512
}

variable "memory" {
  description = "Task memory in MiB."
  type        = number
  default     = 1024
}

variable "desired_count" {
  description = "Starting desired task count."
  type        = number
  default     = 2
}

variable "min_capacity" {
  description = "Minimum tasks for auto-scaling."
  type        = number
  default     = 2
}

variable "max_capacity" {
  description = "Maximum tasks for auto-scaling."
  type        = number
  default     = 10
}

variable "target_cpu_utilization" {
  description = "CPU % threshold that triggers scale-out."
  type        = number
  default     = 60
}

variable "environment" {
  description = "Plain-text environment variables passed to the container."
  type        = map(string)
  default     = {}
}

variable "secrets" {
  description = "Map of env var name → Secrets Manager / SSM ARN for sensitive config."
  type        = map(string)
  default     = {}
}

variable "log_retention_days" {
  description = "CloudWatch log retention."
  type        = number
  default     = 30
}

variable "enable_execute_command" {
  description = "Allow `aws ecs execute-command` (debug shell into a task)."
  type        = bool
  default     = true
}

variable "deployment_minimum_healthy_percent" {
  description = "During deploys, minimum healthy percent."
  type        = number
  default     = 100
}

variable "deployment_maximum_percent" {
  description = "During deploys, max percent (surge capacity)."
  type        = number
  default     = 200
}

variable "health_check_grace_period_seconds" {
  description = "Grace period after task start before health checks start counting."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
