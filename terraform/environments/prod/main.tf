terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 6.10"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

module "aws_network" {
  source = "../../modules/aws-vpc-baseline"

  name_prefix             = "platform-prod"
  environment             = "prod"
  vpc_cidr                = "10.40.0.0/16"
  availability_zones      = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]
  public_subnet_cidrs     = ["10.40.1.0/24", "10.40.2.0/24", "10.40.3.0/24"]
  private_subnet_cidrs    = ["10.40.11.0/24", "10.40.12.0/24", "10.40.13.0/24"]
  single_nat_gateway      = false
  flow_log_retention_days = 365
  kms_key_arn             = var.flow_logs_kms_key_arn
  tags                    = var.common_tags
}

module "gcp_gke_platform" {
  source = "../../modules/gcp-vpc-gke-baseline"

  project_id              = var.gcp_project_id
  region                  = var.gcp_region
  name_prefix             = "platform-prod"
  environment             = "prod"
  subnet_cidr             = "10.50.0.0/20"
  pods_cidr               = "10.52.0.0/14"
  services_cidr           = "10.56.0.0/20"
  master_ipv4_cidr_block  = "172.16.1.0/28"
  deletion_protection     = true
  authorized_master_cidrs = var.authorized_master_cidrs
  labels                  = var.gcp_labels
}
