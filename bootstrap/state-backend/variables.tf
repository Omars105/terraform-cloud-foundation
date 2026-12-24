variable "aws_region" {
  description = "AWS region where the Terraform state backend resources will be created."
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Project prefix used for naming and tagging backend resources."
  type        = string
  default     = "terraform-cloud-foundation"
}

variable "state_bucket_name" {
  description = "Optional custom S3 bucket name for Terraform state. Defaults to '<project_name>-tfstate-<account_id>'."
  type        = string
  default     = ""
}

variable "lock_table_name" {
  description = "DynamoDB table name used for Terraform state locking."
  type        = string
  default     = "terraform-cloud-foundation-locks"
}
