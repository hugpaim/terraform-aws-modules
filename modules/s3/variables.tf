cat > modules/s3/variables.tf << 'EOF'
variable "bucket_name" {
  description = "Name of the S3 bucket (must be globally unique)"
  type        = string
}

variable "versioning" {
  description = "Enable S3 versioning"
  type        = bool
  default     = false
}

variable "lifecycle_days" {
  description = "Days before transitioning to STANDARD_IA (0 = disabled)"
  type        = number
  default     = 0
}

variable "force_destroy" {
  description = "Allow bucket deletion even if non-empty"
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF
