variable "role_name" {
  description = "Name of the IAM workload role."
  type        = string
}

variable "environment" {
  description = "Deployment environment name (dev, staging, or prod)."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "oidc_provider_arn" {
  description = "ARN of the EKS IAM OIDC identity provider."
  type        = string
}

variable "oidc_provider_url" {
  description = "OIDC issuer URL without the https:// scheme (e.g., oidc.eks.us-east-1.amazonaws.com/id/EXAMPLE)."
  type        = string
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace permitted to assume this IAM role via IRSA."
  type        = string
}

variable "kubernetes_service_account" {
  description = "Kubernetes ServiceAccount name permitted to assume this IAM role."
  type        = string
}

variable "allowed_s3_bucket_arns" {
  description = "Scoped list of S3 bucket ARNs this workload can read/write."
  type        = list(string)
  default     = []
}

variable "permissions_boundary_arn" {
  description = "Optional IAM permissions boundary ARN enforced on the role."
  type        = string
  default     = null
}

variable "max_session_duration" {
  description = "Maximum STS session duration in seconds."
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Additional tags merged onto the IAM role."
  type        = map(string)
  default     = {}
}
