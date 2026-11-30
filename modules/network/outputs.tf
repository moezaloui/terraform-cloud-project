output "vpc_id" {
  description = "ID du VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "CIDR du VPC"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "IDs des sous-réseaux publics"
  value       = [for k in sort(keys(aws_subnet.public)) : aws_subnet.public[k].id]
}

output "private_app_subnet_ids" {
  description = "IDs des sous-réseaux privés applicatifs"
  value       = [for k in sort(keys(aws_subnet.private_app)) : aws_subnet.private_app[k].id]
}

output "private_db_subnet_ids" {
  description = "IDs des sous-réseaux privés de base de données"
  value       = [for k in sort(keys(aws_subnet.private_db)) : aws_subnet.private_db[k].id]
}