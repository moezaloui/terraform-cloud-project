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

variable "private_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux privés applicatifs (au moins 2 zones)"
  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux privés."
  }
}

variable "app_sg_id" {
  type        = string
  description = "Security Group des instances applicatives"
}

variable "instance_profile_name" {
  type        = string
  description = "Instance profile attaché aux instances"
}

variable "target_group_arn" {
  type        = string
  description = "ARN du Target Group de l'ALB"
}

variable "instance_type" {
  type        = string
  description = "Type d'instance EC2"
  default     = "t3.micro"
}

variable "root_volume_size" {
  type        = number
  description = "Taille du disque racine en Go"
  default     = 8
}

variable "min_size" {
  type        = number
  description = "Nombre minimal d'instances"
  default     = 2
  validation {
    condition     = var.min_size >= 2
    error_message = "min_size doit valoir au moins 2 (haute disponibilité)."
  }
}

variable "max_size" {
  type        = number
  description = "Nombre maximal d'instances"
  default     = 4
  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size doit être supérieur ou égal à min_size."
  }
}

variable "desired_capacity" {
  type        = number
  description = "Capacité initiale souhaitée (par défaut : min_size)"
  default     = null
}

variable "health_check_grace_period" {
  type        = number
  description = "Délai (secondes) avant de contrôler la santé d'une nouvelle instance"
  default     = 180
}

variable "cpu_target_percent" {
  type        = number
  description = "CPU moyen visé par la politique de scaling"
  default     = 60
}

variable "tags" {
  type        = map(string)
  description = "Tags appliqués aux instances et volumes lancés par l'ASG"
  default     = {}
}