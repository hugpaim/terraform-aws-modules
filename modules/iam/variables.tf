cat > modules/iam/variables.tf << 'EOF'
variable "role_name" {
  description = "Name of the IAM role"
  type        = string
}

variable "s3_buckets" {
  description = "List of S3 bucket ARNs to grant read/write access"
  type        = list(string)
  default     = []
}

variable "managed_policy_arns" {
  description = "List of AWS managed policy ARNs to attach"
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
EOF
