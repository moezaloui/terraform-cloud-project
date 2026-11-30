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

variable "vpc_cidr" {
  type        = string
  description = "Bloc CIDR du VPC"
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr doit être un CIDR valide."
  }
}

variable "azs" {
  type        = list(string)
  description = "Zones de disponibilité utilisées (au moins 2)"
  validation {
    condition     = length(var.azs) >= 2
    error_message = "Il faut au moins deux zones de disponibilité."
  }
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux publics (un par zone)"
}

variable "private_app_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés applicatifs (un par zone)"
}

variable "private_db_subnet_cidrs" {
  type        = list(string)
  description = "CIDR des sous-réseaux privés de base de données (un par zone)"
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Crée une NAT Gateway pour la sortie des sous-réseaux privés"
  default     = true
}

variable "single_nat_gateway" {
  type        = bool
  description = "Une seule NAT partagée (économique) au lieu d'une par zone (haute disponibilité)"
  default     = true
}