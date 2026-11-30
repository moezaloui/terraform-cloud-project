data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }

  azs                      = slice(data.aws_availability_zones.available.names, 0, 2)
  public_subnet_cidrs      = [for i in [1, 2] : cidrsubnet(var.vpc_cidr, 8, i)]
  private_app_subnet_cidrs = [for i in [11, 12] : cidrsubnet(var.vpc_cidr, 8, i)]
  private_db_subnet_cidrs  = [for i in [21, 22] : cidrsubnet(var.vpc_cidr, 8, i)]
}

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

module "security" {
  source = "../../modules/security"

  project_name                   = var.project_name
  environment                    = var.environment
  vpc_id                         = module.network.vpc_id
  create_instance_profile        = var.create_instance_profile
  existing_instance_profile_name = var.existing_instance_profile_name
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.network.vpc_id
  public_subnet_ids = module.network.public_subnet_ids
  alb_sg_id         = module.security.alb_sg_id
}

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

  # Les instances installent nginx via la NAT : le réseau doit être complet avant leur lancement
  depends_on = [module.network]
}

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