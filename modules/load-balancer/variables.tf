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

variable "public_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux publics du Load Balancer (au moins 2 zones)"
  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux publics."
  }
}

variable "alb_sg_id" {
  type        = string
  description = "Security Group du Load Balancer"
}

variable "app_port" {
  type        = number
  description = "Port d'écoute des instances applicatives"
  default     = 80
}

variable "health_check_path" {
  type        = string
  description = "Chemin interrogé par le health check"
  default     = "/"
}

variable "certificate_arn" {
  type        = string
  description = "ARN du certificat ACM. Si défini, active le listener HTTPS (443) et redirige HTTP vers HTTPS"
  default     = null
}