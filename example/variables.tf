variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name prefix."
  type        = string
  default     = "reference"
}

variable "environment" {
  description = "Environment name (dev / staging / prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "azs" {
  description = "AZs to deploy into (must be 3)."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for the ALB HTTPS listener."
  type        = string
}

variable "container_image" {
  description = "Container image URI (ECR or public). Must serve /healthz on the target port."
  type        = string
  default     = "nginxdemos/hello:0.4-plain-text"
}

variable "container_port" {
  description = "Container port."
  type        = number
  default     = 8080
}

variable "github_repositories" {
  description = "GitHub repos allowed to deploy via OIDC."
  type        = list(string)
  default     = []
}

variable "alarm_email" {
  description = "Email to subscribe to CloudWatch alarms (optional)."
  type        = string
  default     = null
}
