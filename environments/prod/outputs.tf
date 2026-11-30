output "alb_url" {
  description = "URL du Load Balancer"
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "vpc_id" {
  description = "ID du VPC"
  value       = module.network.vpc_id
}

output "asg_name" {
  description = "Nom de l'Auto Scaling Group"
  value       = module.compute.asg_name
}

output "db_endpoint" {
  description = "Adresse de la base de données (privée)"
  value       = module.database.db_endpoint
}