data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  bucket_name = "${local.name_prefix}-artifacts-${data.aws_caller_identity.current.account_id}"
}

module "networking" {
  source = "../../modules/networking"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
}

module "security" {
  source = "../../modules/security"

  name_prefix        = local.name_prefix
  vpc_id             = module.networking.vpc_id
  http_ingress_cidrs = var.http_ingress_cidrs
  ssh_ingress_cidrs  = var.ssh_ingress_cidrs
}

module "storage" {
  source = "../../modules/storage"

  bucket_name   = local.bucket_name
  force_destroy = true
}

module "iam" {
  source = "../../modules/iam"

  name_prefix          = local.name_prefix
  artifacts_bucket_arn = module.storage.bucket_arn
}

module "compute" {
  source = "../../modules/compute"

  name_prefix           = local.name_prefix
  instance_type         = var.instance_type
  subnet_id             = module.networking.public_subnet_ids[0]
  security_group_ids    = [module.security.web_security_group_id]
  instance_profile_name = module.iam.instance_profile_name
  key_name              = var.key_name
}
