variable "name_prefix" {
  description = "Prefix applied to compute resource names."
  type        = string
}

variable "ami_id" {
  description = "Optional AMI ID. Leave empty to use the latest Ubuntu 24.04 LTS AMI."
  type        = string
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID where the instance is launched."
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs attached to the instance."
  type        = list(string)
}

variable "instance_profile_name" {
  description = "IAM instance profile name."
  type        = string
}

variable "key_name" {
  description = "Optional EC2 key pair name for SSH access."
  type        = string
  default     = ""
}

variable "associate_public_ip" {
  description = "Whether to associate a public IP address with the instance."
  type        = bool
  default     = true
}

variable "root_volume_size" {
  description = "Size of the encrypted root EBS volume in GiB."
  type        = number
  default     = 20
}
