variable "name" {
  description = "Name prefix for ALB resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC to place the ALB in."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the ALB (min 2)."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "ALB requires at least 2 public subnets in different AZs."
  }
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener."
  type        = string
}

variable "target_port" {
  description = "Port the ALB forwards to on targets."
  type        = number
  default     = 8080
}

variable "target_protocol" {
  description = "Protocol the ALB uses to targets (HTTP or HTTPS)."
  type        = string
  default     = "HTTP"

  validation {
    condition     = contains(["HTTP", "HTTPS"], var.target_protocol)
    error_message = "target_protocol must be HTTP or HTTPS."
  }
}

variable "health_check_path" {
  description = "Path for target group health checks."
  type        = string
  default     = "/healthz"
}

variable "health_check_matcher" {
  description = "HTTP status codes that indicate a healthy target."
  type        = string
  default     = "200-299"
}

variable "deregistration_delay" {
  description = "Seconds to wait before deregistering a target. Lower = faster deploys."
  type        = number
  default     = 30
}

variable "idle_timeout" {
  description = "ALB idle timeout in seconds."
  type        = number
  default     = 60
}

variable "enable_deletion_protection" {
  description = "Enable deletion protection on the ALB. Keep true in prod."
  type        = bool
  default     = true
}

variable "access_logs_bucket" {
  description = "S3 bucket for ALB access logs. Null = disabled."
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "ALB SSL policy. See AWS docs for supported policies."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "allowed_cidrs" {
  description = "CIDRs allowed to reach the ALB on 80/443."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
