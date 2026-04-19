variable "name" {
  description = "Name prefix for WAF resources."
  type        = string
}

variable "alb_arn" {
  description = "ARN of the ALB to associate the WebACL with."
  type        = string
}

variable "rate_limit_per_5min" {
  description = "Per-IP request cap over a 5-minute window. Requests above this get blocked."
  type        = number
  default     = 2000
}

variable "enable_logging" {
  description = "Ship WAF logs to a dedicated CloudWatch log group."
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Retention for WAF log group."
  type        = number
  default     = 30
}

variable "blocked_country_codes" {
  description = "ISO 3166-1 alpha-2 country codes to block. Empty = no geo-block."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
