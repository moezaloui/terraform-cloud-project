#!/usr/bin/env python3
"""Génère modules/*/README.md : présentation, exemple, tables Entrées et Sorties lues dans le code."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

MODULES = {
    "network": (
        "Crée le VPC, les sous-réseaux publics, privés applicatifs et privés base de données, "
        "l'Internet Gateway, la NAT Gateway (unique ou une par zone) et le routage.",
        'module "network" {\n'
        '  source = "../../modules/network"\n\n'
        '  project_name             = var.project_name\n'
        '  environment              = var.environment\n'
        '  vpc_cidr                 = var.vpc_cidr\n'
        '  azs                      = local.azs\n'
        '  public_subnet_cidrs      = local.public_subnet_cidrs\n'
        '  private_app_subnet_cidrs = local.private_app_subnet_cidrs\n'
        '  private_db_subnet_cidrs  = local.private_db_subnet_cidrs\n'
        '  enable_nat_gateway       = true\n'
        '  single_nat_gateway       = true\n'
        '}',
    ),
    "security": (
        "Crée les trois Security Groups en chaîne (Load Balancer, application, base de données) "
        "avec leurs règles, et, si `create_instance_profile = true`, un rôle IAM limité à SSM. "
        "Sinon, un instance profile existant est utilisé (cas du Learner Lab).",
        'module "security" {\n'
        '  source = "../../modules/security"\n\n'
        '  project_name                   = var.project_name\n'
        '  environment                    = var.environment\n'
        '  vpc_id                         = module.network.vpc_id\n'
        '  create_instance_profile        = var.create_instance_profile\n'
        '  existing_instance_profile_name = var.existing_instance_profile_name\n'
        '}',
    ),
    "load-balancer": (
        "Crée l'Application Load Balancer dans les sous-réseaux publics, le Target Group avec son "
        "health check et le listener HTTP (HTTPS si un certificat est fourni).",
        'module "load_balancer" {\n'
        '  source = "../../modules/load-balancer"\n\n'
        '  project_name      = var.project_name\n'
        '  environment       = var.environment\n'
        '  vpc_id            = module.network.vpc_id\n'
        '  public_subnet_ids = module.network.public_subnet_ids\n'
        '  alb_sg_id         = module.security.alb_sg_id\n'
        '}',
    ),
    "compute": (
        "Crée le Launch Template (nginx installé par `user_data.sh`), l'Auto Scaling Group dans les "
        "sous-réseaux privés, rattaché au Target Group, et la politique de scaling sur le CPU.",
        'module "compute" {\n'
        '  source = "../../modules/compute"\n\n'
        '  project_name          = var.project_name\n'
        '  environment           = var.environment\n'
        '  private_subnet_ids    = module.network.private_app_subnet_ids\n'
        '  app_sg_id             = module.security.app_sg_id\n'
        '  instance_profile_name = module.security.instance_profile_name\n'
        '  target_group_arn      = module.load_balancer.target_group_arn\n'
        '  instance_type         = var.instance_type\n'
        '  min_size              = var.min_size\n'
        '  max_size              = var.max_size\n'
        '  tags                  = local.common_tags\n\n'
        '  depends_on = [module.network]\n'
        '}',
    ),
    "database": (
        "Crée l'instance RDS MySQL dans les sous-réseaux privés, son subnet group et son groupe de "
        "paramètres. Par défaut, le mot de passe administrateur est géré par AWS Secrets Manager.",
        'module "database" {\n'
        '  source = "../../modules/database"\n\n'
        '  project_name                = var.project_name\n'
        '  environment                 = var.environment\n'
        '  private_db_subnet_ids       = module.network.private_db_subnet_ids\n'
        '  db_sg_id                    = module.security.db_sg_id\n'
        '  db_instance_class           = var.db_instance_class\n'
        '  manage_master_user_password = var.db_manage_master_user_password\n'
        '  db_password                 = var.db_password\n'
        '}',
    ),
}


def first_attr(body, key):
    m = re.search(r"^  " + key + r"\s*=\s*(.*)$", body, re.M)
    return m.group(1).strip() if m else None


def clean(v):
    if v is None:
        return ""
    if v.endswith(("{", "[", "(")):
        return "voir `variables.tf`"
    if len(v) >= 2 and v[0] == '"' and v[-1] == '"':
        v = v[1:-1]
    return v.replace("|", "\\|")


def inputs_table(path):
    text = path.read_text(encoding="utf-8")
    rows = ["| Nom | Type | Défaut | Description |", "|---|---|---|---|"]
    for name, body in re.findall(r'^variable "([^"]+)" \{(.*?)^\}', text, re.M | re.S):
        typ = first_attr(body, "type")
        default = first_attr(body, "default")
        desc = clean(first_attr(body, "description"))
        if re.search(r"^  sensitive\s*=\s*true", body, re.M):
            desc += " (sensible)"
        d = "obligatoire" if default is None else "`" + clean(default) + "`"
        rows.append("| `%s` | `%s` | %s | %s |" % (name, clean(typ), d, desc))
    return "\n".join(rows)


def outputs_table(path):
    text = path.read_text(encoding="utf-8")
    rows = ["| Nom | Description |", "|---|---|"]
    for name, body in re.findall(r'^output "([^"]+)" \{(.*?)^\}', text, re.M | re.S):
        rows.append("| `%s` | %s |" % (name, clean(first_attr(body, "description"))))
    return "\n".join(rows)


for name, (desc, example) in MODULES.items():
    d = ROOT / "modules" / name
    readme = (
        "# Module `" + name + "`\n\n" + desc + "\n\n"
        "## Utilisation\n\n```hcl\n" + example + "\n```\n\n"
        "## Entrées\n\n" + inputs_table(d / "variables.tf") + "\n\n"
        "## Sorties\n\n" + outputs_table(d / "outputs.tf") + "\n\n"
        "## Fichiers\n\n"
        "`main.tf` (ressources), `variables.tf` (entrées typées et documentées), "
        "`outputs.tf` (sorties), `versions.tf` (Terraform >= 1.10, provider AWS ~> 5.0).\n\n"
        "_Les tables Entrées et Sorties sont générées par `scripts/gen-module-readmes.py`._\n"
    )
    (d / "README.md").write_text(readme, encoding="utf-8")
    print("OK", d / "README.md")
