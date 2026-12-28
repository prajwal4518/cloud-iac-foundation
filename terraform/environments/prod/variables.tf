variable "aws_region" {
  description = "AWS region for the production network baseline."
  type        = string
  default     = "ap-south-1"
}

variable "gcp_project_id" {
  description = "Target GCP project ID for production GKE."
  type        = string
}

variable "gcp_region" {
  description = "GCP region for production GKE."
  type        = string
  default     = "asia-south1"
}

variable "flow_logs_kms_key_arn" {
  description = "Customer-managed KMS key ARN used to encrypt production VPC Flow Logs."
  type        = string
  default     = null
}

variable "authorized_master_cidrs" {
  description = "Corporate VPN / bastion CIDRs allowed to reach the production GKE control plane."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
}

variable "common_tags" {
  description = "Standard tags applied to production AWS resources."
  type        = map(string)
  default = {
    Owner      = "platform-engineering"
    CostCenter = "production-core"
    Compliance = "regulated"
  }
}

variable "gcp_labels" {
  description = "Standard labels applied to production GCP resources."
  type        = map(string)
  default = {
    owner       = "platform-engineering"
    cost_center = "production-core"
    compliance  = "regulated"
  }
}
