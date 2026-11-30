variable "project_name" {
  type        = string
  description = "Préfixe de nommage du projet"
}

variable "environment" {
  type        = string
  description = "Environnement : dev, test ou prod"
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment doit valoir dev, test ou prod."
  }
}

variable "vpc_id" {
  type        = string
  description = "ID du VPC"
}

variable "alb_ingress_cidrs" {
  type        = list(string)
  description = "CIDR autorisés à joindre le Load Balancer en HTTP/HTTPS"
  default     = ["0.0.0.0/0"]
}

variable "app_port" {
  type        = number
  description = "Port d'écoute de l'application"
  default     = 80
  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port doit être un port valide."
  }
}

variable "db_port" {
  type        = number
  description = "Port de la base de données (3306 MySQL, 5432 PostgreSQL)"
  default     = 3306
  validation {
    condition     = contains([3306, 5432], var.db_port)
    error_message = "db_port doit valoir 3306 (MySQL) ou 5432 (PostgreSQL)."
  }
}

variable "create_instance_profile" {
  type        = bool
  description = "Crée le rôle IAM et l'instance profile. Mettre false si IAM est restreint (Learner Lab)"
  default     = true
}

variable "existing_instance_profile_name" {
  type        = string
  description = "Instance profile existant à utiliser quand create_instance_profile = false"
  default     = null
}