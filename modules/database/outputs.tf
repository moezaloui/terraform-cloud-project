output "db_endpoint" {
  description = "Adresse de connexion à la base de données"
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port de la base de données"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Nom de la base"
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "ARN du secret Secrets Manager contenant le mot de passe (null si géré manuellement)"
  value       = try(aws_db_instance.this.master_user_secret[0].secret_arn, null)
}