locals {
  name_prefix = "${var.project_name}-${var.environment}"

  public_subnets = {
    for i, cidr in var.public_subnet_cidrs : tostring(i) => { cidr = cidr, az = var.azs[i] }
  }
  private_app_subnets = {
    for i, cidr in var.private_app_subnet_cidrs : tostring(i) => { cidr = cidr, az = var.azs[i] }
  }
  private_db_subnets = {
    for i, cidr in var.private_db_subnet_cidrs : tostring(i) => { cidr = cidr, az = var.azs[i] }
  }

  nat_keys = var.enable_nat_gateway ? (var.single_nat_gateway ? ["0"] : keys(local.public_subnets)) : []
}

# --- VPC et Internet Gateway ---
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${local.name_prefix}-vpc" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-igw" }
}

# --- Sous-réseaux ---
resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = { Name = "${local.name_prefix}-public-${each.value.az}", Tier = "public" }
}

resource "aws_subnet" "private_app" {
  for_each = local.private_app_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = { Name = "${local.name_prefix}-app-${each.value.az}", Tier = "private-app" }
}

resource "aws_subnet" "private_db" {
  for_each = local.private_db_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = { Name = "${local.name_prefix}-db-${each.value.az}", Tier = "private-db" }
}

# --- Routage public ---
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = { Name = "${local.name_prefix}-public-rt" }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# --- NAT Gateway (sortie contrôlée) ---
resource "aws_eip" "nat" {
  for_each = toset(local.nat_keys)

  domain = "vpc"

  tags = { Name = "${local.name_prefix}-nat-eip-${each.key}" }
}

resource "aws_nat_gateway" "this" {
  for_each = toset(local.nat_keys)

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags       = { Name = "${local.name_prefix}-nat-${each.key}" }
  depends_on = [aws_internet_gateway.this]
}

# --- Routage privé applicatif ---
resource "aws_route_table" "private_app" {
  for_each = aws_subnet.private_app

  vpc_id = aws_vpc.this.id

  dynamic "route" {
    for_each = var.enable_nat_gateway ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.this[var.single_nat_gateway ? "0" : each.key].id
    }
  }

  tags = { Name = "${local.name_prefix}-app-rt-${each.key}" }
}

resource "aws_route_table_association" "private_app" {
  for_each = aws_subnet.private_app

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_app[each.key].id
}

# --- Routage base de données (aucune route vers Internet) ---
resource "aws_route_table" "private_db" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${local.name_prefix}-db-rt" }
}

resource "aws_route_table_association" "private_db" {
  for_each = aws_subnet.private_db

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_db.id
}