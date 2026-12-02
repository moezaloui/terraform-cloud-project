# Module `load-balancer`

Crée l'Application Load Balancer dans les sous-réseaux publics, le Target Group avec son health check et le listener HTTP (HTTPS si un certificat est fourni).

## Utilisation

```hcl
module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | `string` | obligatoire | Préfixe de nommage du projet |
| `environment` | `string` | obligatoire | Environnement : dev, test ou prod |
| `vpc_id` | `string` | obligatoire | ID du VPC |
| `public_subnet_ids` | `list(string)` | obligatoire | Sous-réseaux publics du Load Balancer (au moins 2 zones) |
| `alb_sg_id` | `string` | obligatoire | Security Group du Load Balancer |
| `app_port` | `number` | `80` | Port d'écoute des instances applicatives |
| `health_check_path` | `string` | `/` | Chemin interrogé par le health check |
| `certificate_arn` | `string` | `null` | ARN du certificat ACM. Si défini, active le listener HTTPS (443) et redirige HTTP vers HTTPS |

## Sorties

| Nom | Description |
|---|---|
| `alb_dns_name` | URL du Load Balancer |
| `alb_arn_suffix` | Suffixe de l'ARN de l'ALB (pour les politiques d'Auto Scaling) |
| `target_group_arn` | ARN du Target Group (à rattacher à l'Auto Scaling Group) |
| `target_group_arn_suffix` | Suffixe de l'ARN du Target Group (pour les politiques d'Auto Scaling) |

## Fichiers

`main.tf` (ressources), `variables.tf` (entrées typées et documentées), `outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).

_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._
