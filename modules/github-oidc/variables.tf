variable "role_name" {
  description = "Name of the IAM role GitHub Actions will assume."
  type        = string
  default     = "github-actions-deploy"
}

variable "github_repositories" {
  description = "Repos allowed to assume the role, as 'org/repo' strings."
  type        = list(string)
}

variable "allowed_refs" {
  description = "Git refs (branches/tags/environments) allowed to assume. e.g. ['refs/heads/main', 'refs/tags/v*', 'environment:prod']"
  type        = list(string)
  default     = ["refs/heads/main"]
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if one already exists in the account (AWS allows only one per issuer)."
  type        = bool
  default     = true
}

variable "managed_policy_arns" {
  description = "AWS-managed policies to attach to the role."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy JSON (full policy document) for custom deploy permissions."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Max session duration in seconds (900 – 43200)."
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default     = {}
}
