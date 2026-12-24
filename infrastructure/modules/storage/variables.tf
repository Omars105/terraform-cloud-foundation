variable "name_prefix" {
  description = "Prefix used for naming storage resources."
  type        = string
}

variable "bucket_name" {
  description = "Optional custom S3 bucket name. Defaults to '<name_prefix>-storage-<account_id>'."
  type        = string
  default     = ""
}

variable "force_destroy" {
  description = "Allow Terraform to destroy the bucket even if it contains objects (useful for dev)."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to storage resources."
  type        = map(string)
  default     = {}
}
