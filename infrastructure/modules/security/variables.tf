variable "name_prefix" {
  description = "Prefix applied to security group names."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where security groups will be created."
  type        = string
}

variable "http_ingress_cidrs" {
  description = "CIDR blocks allowed to reach HTTP/HTTPS ports."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "ssh_ingress_cidrs" {
  description = "CIDR blocks allowed to SSH into instances. Empty disables SSH ingress."
  type        = list(string)
  default     = []
}
