variable "name" {
  description = "Name prefix for observability resources."
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB (from aws_lb.arn_suffix) — used for CloudWatch metric dimension."
  type        = string
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of the target group — used for CloudWatch metric dimension."
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS cluster name."
  type        = string
}

variable "ecs_service_name" {
  description = "ECS service name."
  type        = string
}

variable "rds_instance_id" {
  description = "RDS instance identifier."
  type        = string
}

variable "alarm_email" {
  description = "Email to subscribe to the alarm SNS topic. Null = no subscription."
  type        = string
  default     = null
}

variable "alb_5xx_threshold" {
  description = "5xx/min from the ALB target that triggers the alarm."
  type        = number
  default     = 10
}

variable "ecs_cpu_threshold" {
  description = "ECS service CPU utilization % that triggers the alarm."
  type        = number
  default     = 80
}

variable "ecs_memory_threshold" {
  description = "ECS service memory % that triggers the alarm."
  type        = number
  default     = 80
}

variable "rds_cpu_threshold" {
  description = "RDS CPU % that triggers the alarm."
  type        = number
  default     = 80
}

variable "rds_connections_threshold" {
  description = "RDS DB connections count that triggers the alarm."
  type        = number
  default     = 80
}

variable "rds_free_storage_threshold_bytes" {
  description = "RDS FreeStorageSpace (bytes) below which the alarm triggers. Default 10 GiB."
  type        = number
  default     = 10737418240
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
