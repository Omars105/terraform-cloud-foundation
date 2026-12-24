variable "aws_region" {
  description = "AWS region for the dev environment."
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project name prefix."
  type        = string
  default     = "terraform-cloud-foundation"
}

variable "environment" {
  description = "Deployment environment name."
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the dev VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability Zones in eu-north-1."
  type        = list(string)
  default     = ["eu-north-1a", "eu-north-1b"]
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateway (false keeps Free Tier cost at $0)."
  type        = bool
  default     = false
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH into EC2 (set to [\"<YOUR_IP>/32\"] in terraform.tfvars)."
  type        = list(string)
  default     = []
}

variable "instance_type" {
  description = "EC2 instance type (t3.micro is Free Tier eligible in eu-north-1)."
  type        = string
  default     = "t3.micro"
}

variable "ssh_public_key_path" {
  description = "Local path to your SSH public key (.pub). Leave empty to disable SSH key creation."
  type        = string
  default     = ""
}
