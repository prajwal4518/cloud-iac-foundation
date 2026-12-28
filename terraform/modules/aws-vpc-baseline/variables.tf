variable "name_prefix" {
  description = "Naming prefix applied to all VPC resources (e.g., platform-dev)."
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

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "List of availability zones for multi-AZ subnet placement."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Specify at least two availability zones for high availability."
  }
}

variable "public_subnet_cidrs" {
  description = "List of CIDR blocks for public subnets (one per AZ)."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private workload subnets (one per AZ)."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Use a single shared NAT Gateway to reduce non-production cloud costs."
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "CloudWatch Logs retention period in days for VPC Flow Logs."
  type        = number
  default     = 30

  validation {
    condition     = var.flow_log_retention_days >= 14
    error_message = "VPC Flow Log retention must be at least 14 days for auditability."
  }
}

variable "kms_key_arn" {
  description = "Optional KMS key ARN for encrypting VPC Flow Logs in CloudWatch."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags merged onto every created resource."
  type        = map(string)
  default     = {}
}
