# Module `database`

Crée l'instance RDS MySQL dans les sous-réseaux privés, son subnet group et son groupe de paramètres. Par défaut, le mot de passe administrateur est géré par AWS Secrets Manager.

## Utilisation

```hcl
module "database" {
  source = "../../modules/database"

  project_name                = var.project_name
  environment                 = var.environment
  private_db_subnet_ids       = module.network.private_db_subnet_ids
  db_sg_id                    = module.security.db_sg_id
  db_instance_class           = var.db_instance_class
  manage_master_user_password = var.db_manage_master_user_password
  db_password                 = var.db_password
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | `string` | obligatoire | Préfixe de nommage du projet |
| `environment` | `string` | obligatoire | Environnement : dev, test ou prod |
| `private_db_subnet_ids` | `list(string)` | obligatoire | Sous-réseaux privés de base de données (au moins 2 zones) |
| `db_sg_id` | `string` | obligatoire | Security Group de la base de données |
| `db_instance_class` | `string` | `db.t3.micro` | Classe de l'instance RDS |
| `engine_version` | `string` | `8.0` | Version majeure de MySQL |
| `allocated_storage` | `number` | `20` | Stockage alloué en Go |
| `db_name` | `string` | `appdb` | Nom de la base créée à l'initialisation |
| `db_username` | `string` | `dbadmin` | Nom de l'utilisateur administrateur |
| `manage_master_user_password` | `bool` | `true` | true : RDS génère et stocke le mot de passe dans Secrets Manager. false : utilise db_password |
| `db_password` | `string` | `null` | Mot de passe administrateur (seulement si manage_master_user_password = false). À fournir via TF_VAR_db_password, jamais dans Git (sensible) |
| `multi_az` | `bool` | `false` | Déploiement Multi-AZ (haute disponibilité, coût doublé) |
| `backup_retention_period` | `number` | `1` | Durée de rétention des sauvegardes en jours |
| `skip_final_snapshot` | `bool` | `true` | Ne pas créer de snapshot final à la suppression (true pour dev et test) |

## Sorties

| Nom | Description |
|---|---|
| `db_endpoint` | Adresse de connexion à la base de données |
| `db_port` | Port de la base de données |
| `db_name` | Nom de la base |
| `master_user_secret_arn` | ARN du secret Secrets Manager contenant le mot de passe (null si géré manuellement) |

## Fichiers

`main.tf` (ressources), `variables.tf` (entrées typées et documentées), `outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).

_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._
