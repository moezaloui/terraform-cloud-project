variable "aws_region" {
  type        = string
  description = "Région de déploiement"
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Préfixe de nommage"
  default     = "cloud5"
}

variable "environment" {
  type        = string
  description = "Nom de l'environnement"
  default     = "prod"
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "owner" {
  type        = string
  description = "Propriétaire (tag Owner)"
  default     = "moez"
}

variable "vpc_cidr" {
  type        = string
  description = "Bloc réseau principal"
  default     = "10.40.0.0/16"
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr doit être un CIDR valide."
  }
}

variable "instance_type" {
  type        = string
  description = "Type d'instance EC2"
  default     = "t3.micro"
}

variable "min_size" {
  type        = number
  description = "Nombre minimal d'instances"
  default     = 2
}

variable "max_size" {
  type        = number
  description = "Nombre maximal d'instances"
  default     = 4
}

variable "db_instance_class" {
  type        = string
  description = "Classe de l'instance RDS"
  default     = "db.t3.micro"
}

variable "create_instance_profile" {
  type        = bool
  description = "Crée le rôle IAM des instances (false si IAM est restreint)"
  default     = true
}

variable "existing_instance_profile_name" {
  type        = string
  description = "Instance profile existant à utiliser si create_instance_profile = false"
  default     = null
}

variable "db_manage_master_user_password" {
  type        = bool
  description = "true : mot de passe RDS géré par Secrets Manager"
  default     = true
}

variable "db_password" {
  type        = string
  description = "Mot de passe RDS si non géré par Secrets Manager (via TF_VAR_db_password)"
  default     = null
  sensitive   = true
}