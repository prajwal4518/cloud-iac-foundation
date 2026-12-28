variable "project_id" {
  description = "GCP Project ID where VPC and GKE resources are provisioned."
  type        = string
}

variable "region" {
  description = "GCP region for subnet, Cloud NAT, and GKE cluster."
  type        = string
  default     = "asia-south1"
}

variable "name_prefix" {
  description = "Naming prefix applied to GCP network and cluster resources."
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

variable "subnet_cidr" {
  description = "Primary CIDR range for GKE nodes."
  type        = string
  default     = "10.30.0.0/20"
}

variable "pods_cidr" {
  description = "Secondary IPv4 CIDR range for Kubernetes Pods."
  type        = string
  default     = "10.32.0.0/14"
}

variable "services_cidr" {
  description = "Secondary IPv4 CIDR range for Kubernetes Services."
  type        = string
  default     = "10.36.0.0/20"
}

variable "master_ipv4_cidr_block" {
  description = "Private /28 CIDR block reserved for the GKE control plane."
  type        = string
  default     = "172.16.0.0/28"
}

variable "authorized_master_cidrs" {
  description = "List of CIDR blocks allowed to access the GKE control plane."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

variable "deletion_protection" {
  description = "Prevent accidental cluster deletion (recommended true for prod)."
  type        = bool
  default     = true
}

variable "gke_rbac_security_group" {
  description = "Google Group email (gke-security-groups@domain) used for GKE RBAC federation."
  type        = string
  default     = "gke-security-groups@example.com"
}

variable "labels" {
  description = "Labels merged onto the GKE cluster."
  type        = map(string)
  default     = {}
}
