variable "name_prefix" {
  description = "Prefix used for naming compute resources."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the EC2 instance will be launched."
  type        = string
}

variable "security_group_id" {
  description = "Security group ID attached to the EC2 instance."
  type        = string
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile name attached to the EC2 instance."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is Free Tier eligible in eu-north-1."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB (<= 30 GB stays within AWS Free Tier)."
  type        = number
  default     = 20
}

variable "associate_public_ip" {
  description = "Whether to assign a public IPv4 address (true for public subnet without NAT)."
  type        = bool
  default     = true
}

variable "ssh_public_key" {
  description = "Optional SSH public key string for EC2 access. Leave empty to use SSM only."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to compute resources."
  type        = map(string)
  default     = {}
}
