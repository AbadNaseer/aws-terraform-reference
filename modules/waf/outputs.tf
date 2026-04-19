output "web_acl_arn" {
  description = "ARN of the WAFv2 Web ACL."
  value       = aws_wafv2_web_acl.this.arn
}

output "web_acl_id" {
  description = "ID of the WAFv2 Web ACL."
  value       = aws_wafv2_web_acl.this.id
}

output "log_group_name" {
  description = "Name of the WAF CloudWatch log group (if logging enabled)."
  value       = var.enable_logging ? aws_cloudwatch_log_group.waf[0].name : null
}
