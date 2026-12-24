variable "name_prefix" {
  description = "Prefix used for naming IAM resources."
  type        = string
}

variable "enable_s3_access" {
  description = "Attach a least-privilege S3 access policy for storage_bucket_arn (known at plan time)."
  type        = bool
  default     = false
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
