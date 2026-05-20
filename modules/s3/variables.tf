variable "bucket_name" {
  description = "Globally-unique S3 bucket name"
  type        = string
}

variable "environment" {
  description = "Environment tag (dev / stage / prod)"
  type        = string
}

variable "versioning_enabled" {
  description = "Whether to enable bucket versioning (recommended: true for stage+prod, false for dev)"
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow `terraform destroy` to wipe non-empty bucket. DANGEROUS in prod — keep false there."
  type        = bool
  default     = false
}
