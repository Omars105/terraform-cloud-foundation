variable "aws_region" {
  description = "AWS region where the state backend resources are created."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project prefix used for naming and tagging."
  type        = string
  default     = "terraform-cloud-foundation"
}

variable "state_bucket_name" {
  description = "Optional explicit S3 bucket name for Terraform state. Leave empty to auto-generate."
  type        = string
  default     = ""
}

variable "lock_table_name" {
  description = "DynamoDB table name used for Terraform state locking."
  type        = string
  default     = "terraform-cloud-foundation-locks"
}
