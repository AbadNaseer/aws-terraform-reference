variable "name" {
  description = "Name prefix for all VPC resources."
  type        = string
}

variable "cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.cidr_block))
    error_message = "cidr_block must be a valid IPv4 CIDR."
  }
}

variable "azs" {
  description = "Availability Zones to use. Must be exactly 3."
  type        = list(string)

  validation {
    condition     = length(var.azs) == 3
    error_message = "This module requires exactly 3 AZs."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the public (ingress) subnets — one per AZ."
  type        = list(string)
  default     = ["10.0.0.0/20", "10.0.16.0/20", "10.0.32.0/20"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the private (app) subnets — one per AZ."
  type        = list(string)
  default     = ["10.0.48.0/20", "10.0.64.0/20", "10.0.80.0/20"]
}

variable "database_subnet_cidrs" {
  description = "CIDRs for the database subnets — one per AZ."
  type        = list(string)
  default     = ["10.0.96.0/24", "10.0.97.0/24", "10.0.98.0/24"]
}

variable "single_nat_gateway" {
  description = "Use a single shared NAT Gateway (cost-optimized, not HA). Set false for prod."
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Emit VPC flow logs to CloudWatch."
  type        = bool
  default     = true
}

variable "flow_logs_retention_days" {
  description = "Retention period for VPC flow logs in CloudWatch."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
