output "alb_sg_id" {
  description = "ID du Security Group du Load Balancer"
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "ID du Security Group applicatif"
  value       = aws_security_group.app.id
}

output "db_sg_id" {
  description = "ID du Security Group de la base de donnees"
  value       = aws_security_group.db.id
}

output "instance_profile_name" {
  description = "Instance profile attaché aux instances applicatives"
  value       = var.create_instance_profile ? aws_iam_instance_profile.app[0].name : var.existing_instance_profile_name
}