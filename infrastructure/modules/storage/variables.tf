variable "bucket_name" {
  description = "Globally unique name for the S3 artifacts bucket."
  type        = string
}

variable "force_destroy" {
  description = "Allow destroying the bucket even when it contains objects (use true only for non-prod)."
  type        = bool
  default     = false
}
