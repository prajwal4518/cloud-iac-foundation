variable "aws_region" {
  description = "AWS region for the dev network baseline."
  type        = string
  default     = "ap-south-1"
}

variable "gcp_project_id" {
  description = "Target GCP project ID for dev GKE."
  type        = string
}

variable "gcp_region" {
  description = "GCP region for dev GKE."
  type        = string
  default     = "asia-south1"
}

variable "authorized_master_cidrs" {
  description = "Corporate VPN / bastion CIDRs allowed to reach the GKE control plane."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "common_tags" {
  description = "Standard tags applied to AWS resources."
  type        = map(string)
  default = {
    Owner      = "platform-engineering"
    CostCenter = "dev-sandbox"
  }
}

variable "gcp_labels" {
  description = "Standard labels applied to GCP resources."
  type        = map(string)
  default = {
    owner       = "platform-engineering"
    cost_center = "dev-sandbox"
  }
}
