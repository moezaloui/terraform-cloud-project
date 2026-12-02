# Module `compute`

Crée le Launch Template (nginx installé par `user_data.sh`), l'Auto Scaling Group dans les sous-réseaux privés, rattaché au Target Group, et la politique de scaling sur le CPU.

## Utilisation

```hcl
module "compute" {
  source = "../../modules/compute"

  project_name          = var.project_name
  environment           = var.environment
  private_subnet_ids    = module.network.private_app_subnet_ids
  app_sg_id             = module.security.app_sg_id
  instance_profile_name = module.security.instance_profile_name
  target_group_arn      = module.load_balancer.target_group_arn
  instance_type         = var.instance_type
  min_size              = var.min_size
  max_size              = var.max_size
  tags                  = local.common_tags

  depends_on = [module.network]
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | `string` | obligatoire | Préfixe de nommage du projet |
| `environment` | `string` | obligatoire | Environnement : dev, test ou prod |
| `private_subnet_ids` | `list(string)` | obligatoire | Sous-réseaux privés applicatifs (au moins 2 zones) |
| `app_sg_id` | `string` | obligatoire | Security Group des instances applicatives |
| `instance_profile_name` | `string` | obligatoire | Instance profile attaché aux instances |
| `target_group_arn` | `string` | obligatoire | ARN du Target Group de l'ALB |
| `instance_type` | `string` | `t3.micro` | Type d'instance EC2 |
| `root_volume_size` | `number` | `8` | Taille du disque racine en Go |
| `min_size` | `number` | `2` | Nombre minimal d'instances |
| `max_size` | `number` | `4` | Nombre maximal d'instances |
| `desired_capacity` | `number` | `null` | Capacité initiale souhaitée (par défaut : min_size) |
| `health_check_grace_period` | `number` | `180` | Délai (secondes) avant de contrôler la santé d'une nouvelle instance |
| `cpu_target_percent` | `number` | `60` | CPU moyen visé par la politique de scaling |
| `tags` | `map(string)` | `{}` | Tags appliqués aux instances et volumes lancés par l'ASG |

## Sorties

| Nom | Description |
|---|---|
| `asg_name` | Nom de l'Auto Scaling Group |
| `launch_template_id` | ID du Launch Template |

## Fichiers

`main.tf` (ressources), `variables.tf` (entrées typées et documentées), `outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).

_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._
