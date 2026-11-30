locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_db_subnet_group" "this" {
  name        = "${local.name_prefix}-db-subnet-group"
  description = "Sous-reseaux prives de la base de donnees"
  subnet_ids  = var.private_db_subnet_ids

  tags = { Name = "${local.name_prefix}-db-subnet-group" }
}

resource "aws_db_parameter_group" "this" {
  name_prefix = "${local.name_prefix}-mysql-"
  family      = "mysql8.0"
  description = "Parametres MySQL du projet"

  parameter {
    name  = "character_set_server"
    value = "utf8mb4"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_instance" "this" {
  identifier = "${local.name_prefix}-db"

  engine         = "mysql"
  engine_version = var.engine_version
  instance_class = var.db_instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username

  manage_master_user_password = var.manage_master_user_password ? true : null
  password                    = var.manage_master_user_password ? null : var.db_password

  db_subnet_group_name   = aws_db_subnet_group.this.name
  parameter_group_name   = aws_db_parameter_group.this.name
  vpc_security_group_ids = [var.db_sg_id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period    = var.backup_retention_period
  auto_minor_version_upgrade = true
  deletion_protection        = false
  skip_final_snapshot        = var.skip_final_snapshot
  final_snapshot_identifier  = var.skip_final_snapshot ? null : "${local.name_prefix}-db-final"
  apply_immediately          = true

  tags = { Name = "${local.name_prefix}-db" }

  lifecycle {
    precondition {
      condition     = var.manage_master_user_password || var.db_password != null
      error_message = "Fournissez db_password (TF_VAR_db_password) quand manage_master_user_password = false."
    }
  }
}