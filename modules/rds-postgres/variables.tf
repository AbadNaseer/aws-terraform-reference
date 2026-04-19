variable "name" {
  description = "Identifier prefix for RDS resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "db_subnet_group_name" {
  description = "DB subnet group name (from the vpc module)."
  type        = string
}

variable "allowed_security_group_ids" {
  description = "Security group IDs allowed to reach the DB on port 5432."
  type        = list(string)
}

variable "engine_version" {
  description = "Postgres major.minor version."
  type        = string
  default     = "16.3"
}

variable "instance_class" {
  description = "DB instance class."
  type        = string
  default     = "db.t4g.medium"
}

variable "allocated_storage" {
  description = "Initial storage in GB."
  type        = number
  default     = 50
}

variable "max_allocated_storage" {
  description = "Storage autoscaling ceiling in GB. 0 disables autoscaling."
  type        = number
  default     = 500
}

variable "storage_type" {
  description = "Storage type: gp3, gp2, io1, io2."
  type        = string
  default     = "gp3"
}

variable "multi_az" {
  description = "Run in Multi-AZ. Keep true for prod."
  type        = bool
  default     = true
}

variable "db_name" {
  description = "Initial database name to create."
  type        = string
  default     = "app"
}

variable "master_username" {
  description = "Master username."
  type        = string
  default     = "app_admin"
}

variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 14

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "backup_retention_period must be between 1 and 35."
  }
}

variable "backup_window" {
  description = "Daily backup window (UTC)."
  type        = string
  default     = "02:00-03:00"
}

variable "maintenance_window" {
  description = "Weekly maintenance window (UTC)."
  type        = string
  default     = "sun:03:30-sun:04:30"
}

variable "deletion_protection" {
  description = "Deletion protection. Keep true for prod."
  type        = bool
  default     = true
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy. DO NOT set true in prod."
  type        = bool
  default     = false
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights."
  type        = bool
  default     = true
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds (0 disables, supported: 0,1,5,10,15,30,60)."
  type        = number
  default     = 60
}

variable "parameters" {
  description = "Parameter overrides for the DB parameter group."
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = []
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
