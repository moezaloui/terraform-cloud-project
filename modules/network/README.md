# Module `network`

Crée le VPC, les sous-réseaux publics, privés applicatifs et privés base de données, l'Internet Gateway, la NAT Gateway (unique ou une par zone) et le routage.

## Utilisation

```hcl
module "network" {
  source = "../../modules/network"

  project_name             = var.project_name
  environment              = var.environment
  vpc_cidr                 = var.vpc_cidr
  azs                      = local.azs
  public_subnet_cidrs      = local.public_subnet_cidrs
  private_app_subnet_cidrs = local.private_app_subnet_cidrs
  private_db_subnet_cidrs  = local.private_db_subnet_cidrs
  enable_nat_gateway       = true
  single_nat_gateway       = true
}
```

## Entrées

| Nom | Type | Défaut | Description |
|---|---|---|---|
| `project_name` | `string` | obligatoire | Préfixe de nommage du projet |
| `environment` | `string` | obligatoire | Environnement : dev, test ou prod |
| `vpc_cidr` | `string` | obligatoire | Bloc CIDR du VPC |
| `azs` | `list(string)` | obligatoire | Zones de disponibilité utilisées (au moins 2) |
| `public_subnet_cidrs` | `list(string)` | obligatoire | CIDR des sous-réseaux publics (un par zone) |
| `private_app_subnet_cidrs` | `list(string)` | obligatoire | CIDR des sous-réseaux privés applicatifs (un par zone) |
| `private_db_subnet_cidrs` | `list(string)` | obligatoire | CIDR des sous-réseaux privés de base de données (un par zone) |
| `enable_nat_gateway` | `bool` | `true` | Crée une NAT Gateway pour la sortie des sous-réseaux privés |
| `single_nat_gateway` | `bool` | `true` | Une seule NAT partagée (économique) au lieu d'une par zone (haute disponibilité) |

## Sorties

| Nom | Description |
|---|---|
| `vpc_id` | ID du VPC |
| `vpc_cidr` | CIDR du VPC |
| `public_subnet_ids` | IDs des sous-réseaux publics |
| `private_app_subnet_ids` | IDs des sous-réseaux privés applicatifs |
| `private_db_subnet_ids` | IDs des sous-réseaux privés de base de données |

## Fichiers

`main.tf` (ressources), `variables.tf` (entrées typées et documentées), `outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).

_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._
