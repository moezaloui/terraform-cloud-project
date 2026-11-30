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

variable "private_db_subnet_ids" {
  type        = list(string)
  description = "Sous-réseaux privés de base de données (au moins 2 zones)"
  validation {
    condition     = length(var.private_db_subnet_ids) >= 2
    error_message = "Il faut au moins deux sous-réseaux de base de données."
  }
}

variable "db_sg_id" {
  type        = string
  description = "Security Group de la base de données"
}

variable "db_instance_class" {
  type        = string
  description = "Classe de l'instance RDS"
  default     = "db.t3.micro"
}

variable "engine_version" {
  type        = string
  description = "Version majeure de MySQL"
  default     = "8.0"
}

variable "allocated_storage" {
  type        = number
  description = "Stockage alloué en Go"
  default     = 20
  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage doit valoir au moins 20 Go."
  }
}

variable "db_name" {
  type        = string
  description = "Nom de la base créée à l'initialisation"
  default     = "appdb"
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,63}$", var.db_name))
    error_message = "db_name : lettres, chiffres ou underscore, commençant par une lettre."
  }
}

variable "db_username" {
  type        = string
  description = "Nom de l'utilisateur administrateur"
  default     = "dbadmin"
}

variable "manage_master_user_password" {
  type        = bool
  description = "true : RDS génère et stocke le mot de passe dans Secrets Manager. false : utilise db_password"
  default     = true
}

variable "db_password" {
  type        = string
  description = "Mot de passe administrateur (seulement si manage_master_user_password = false). À fournir via TF_VAR_db_password, jamais dans Git"
  default     = null
  sensitive   = true
}

variable "multi_az" {
  type        = bool
  description = "Déploiement Multi-AZ (haute disponibilité, coût doublé)"
  default     = false
}

variable "backup_retention_period" {
  type        = number
  description = "Durée de rétention des sauvegardes en jours"
  default     = 1
}

variable "skip_final_snapshot" {
  type        = bool
  description = "Ne pas créer de snapshot final à la suppression (true pour dev et test)"
  default     = true
}