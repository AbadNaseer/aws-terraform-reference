output "alb_arn" {
  description = "ARN of the Application Load Balancer."
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "Public DNS name of the ALB (A-alias target for Route53)."
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Canonical hosted zone ID of the ALB (for Route53 alias)."
  value       = aws_lb.this.zone_id
}

output "alb_security_group_id" {
  description = "Security group ID of the ALB — use as source in target security groups."
  value       = aws_security_group.alb.id
}

output "alb_arn_suffix" {
  description = "ALB ARN suffix (e.g. app/name/hash) — use in CloudWatch metric dimensions."
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn" {
  description = "Target group ARN — pass to ECS service / target registrations."
  value       = aws_lb_target_group.this.arn
}

output "target_group_arn_suffix" {
  description = "Target group ARN suffix — use in CloudWatch metric dimensions."
  value       = aws_lb_target_group.this.arn_suffix
}

output "https_listener_arn" {
  description = "ARN of the HTTPS listener."
  value       = aws_lb_listener.https.arn
}
