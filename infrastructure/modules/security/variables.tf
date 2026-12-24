variable "name_prefix" {
  description = "Prefix used for naming security group resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the security group will be created."
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "List of CIDR blocks allowed to SSH (port 22). Restrict to your IP (/32)."
  type        = list(string)
  default     = []
}

variable "app_port" {
  description = "HTTP port exposed by the demo application."
  type        = number
  default     = 80
}

variable "enable_https" {
  description = "Allow inbound HTTPS (port 443) traffic."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to security resources."
  type        = map(string)
  default     = {}
}
