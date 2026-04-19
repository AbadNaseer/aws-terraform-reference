output "role_arn" {
  description = "ARN of the IAM role GitHub Actions assumes. Pass to `aws-actions/configure-aws-credentials`."
  value       = aws_iam_role.deploy.arn
}

output "role_name" {
  description = "Name of the deploy role."
  value       = aws_iam_role.deploy.name
}

output "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider."
  value       = local.oidc_arn
}

output "trust_subjects" {
  description = "The sub claims this role trusts — useful for debugging failed AssumeRoleWithWebIdentity calls."
  value       = local.subjects
}
