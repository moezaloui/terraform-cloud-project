# Module `security`

Crée les trois Security Groups en chaîne (Load Balancer, application, base de données) avec leurs règles, et, si `create_instance_profile = true`, un rôle IAM limité à SSM. Sinon, un instance profile existant est utilisé (cas du Learner Lab).

## Utilisation

```hcl
module "security" {
  source = "../../modules/security"

  project_name                   = var.project_name
  environment                    = var.environment
  vpc_id                         = module.network.vpc_id
  create_instance_profile        = var.create_instance_profile
  existing_instance_profile_name = var.existing_instance_profile_name
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | `string` | obligatoire | Préfixe de nommage du projet |
| `environment` | `string` | obligatoire | Environnement : dev, test ou prod |
| `vpc_id` | `string` | obligatoire | ID du VPC |
| `alb_ingress_cidrs` | `list(string)` | `["0.0.0.0/0"]` | CIDR autorisés à joindre le Load Balancer en HTTP/HTTPS |
| `app_port` | `number` | `80` | Port d'écoute de l'application |
| `db_port` | `number` | `3306` | Port de la base de données (3306 MySQL, 5432 PostgreSQL) |
| `create_instance_profile` | `bool` | `true` | Crée le rôle IAM et l'instance profile. Mettre false si IAM est restreint (Learner Lab) |
| `existing_instance_profile_name` | `string` | `null` | Instance profile existant à utiliser quand create_instance_profile = false |

## Sorties

| Nom | Description |
|---|---|
| `alb_sg_id` | ID du Security Group du Load Balancer |
| `app_sg_id` | ID du Security Group applicatif |
| `db_sg_id` | ID du Security Group de la base de donnees |
| `instance_profile_name` | Instance profile attaché aux instances applicatives |

## Fichiers

`main.tf` (ressources), `variables.tf` (entrées typées et documentées), `outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).

_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._
