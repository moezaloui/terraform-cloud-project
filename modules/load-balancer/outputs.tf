output "alb_dns_name" {
  description = "URL du Load Balancer"
  value       = aws_lb.this.dns_name
}

output "alb_arn_suffix" {
  description = "Suffixe de l'ARN de l'ALB (pour les politiques d'Auto Scaling)"
  value       = aws_lb.this.arn_suffix
}

output "target_group_arn" {
  description = "ARN du Target Group (à rattacher à l'Auto Scaling Group)"
  value       = aws_lb_target_group.app.arn
}

output "target_group_arn_suffix" {
  description = "Suffixe de l'ARN du Target Group (pour les politiques d'Auto Scaling)"
  value       = aws_lb_target_group.app.arn_suffix
}