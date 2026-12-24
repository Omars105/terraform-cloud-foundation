locals {
  name_prefix    = "${var.project_name}-${var.environment}"
  ssh_public_key = var.ssh_public_key_path != "" ? file(pathexpand(var.ssh_public_key_path)) : ""
}

module "networking" {
  source = "../../modules/networking"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
}

module "security" {
  source = "../../modules/security"

  name_prefix       = local.name_prefix
  vpc_id            = module.networking.vpc_id
  allowed_ssh_cidrs = var.allowed_ssh_cidrs
}

module "storage" {
  source = "../../modules/storage"

  name_prefix   = local.name_prefix
  force_destroy = true
}

module "iam" {
  source = "../../modules/iam"

  name_prefix        = local.name_prefix
  enable_s3_access   = true
  storage_bucket_arn = module.storage.bucket_arn
}

module "compute" {
  source = "../../modules/compute"

  name_prefix               = local.name_prefix
  subnet_id                 = module.networking.public_subnet_ids[0]
  security_group_id         = module.security.app_security_group_id
  iam_instance_profile_name = module.iam.instance_profile_name
  instance_type             = var.instance_type
  ssh_public_key            = local.ssh_public_key
}
