variable "name_prefix" {
  description = "Prefix used for naming IAM resources."
  type        = string
}

variable "storage_bucket_arn" {
  description = "Optional S3 bucket ARN to grant least-privilege object access to EC2."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to IAM resources."
  type        = map(string)
  default     = {}
}
