variable "name_prefix" {
  description = "Prefix applied to IAM roles and instance profiles."
  type        = string
}

variable "artifacts_bucket_arn" {
  description = "Optional S3 bucket ARN that the instance role can read from."
  type        = string
  default     = ""
}
