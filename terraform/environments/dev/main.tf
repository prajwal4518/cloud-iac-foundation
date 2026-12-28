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

  name_prefix             = "platform-dev"
  environment             = "dev"
  vpc_cidr                = "10.20.0.0/16"
  availability_zones      = ["${var.aws_region}a", "${var.aws_region}b"]
  public_subnet_cidrs     = ["10.20.1.0/24", "10.20.2.0/24"]
  private_subnet_cidrs    = ["10.20.11.0/24", "10.20.12.0/24"]
  single_nat_gateway      = true
  flow_log_retention_days = 14
  tags                    = var.common_tags
}

module "gcp_gke_platform" {
  source = "../../modules/gcp-vpc-gke-baseline"

  project_id              = var.gcp_project_id
  region                  = var.gcp_region
  name_prefix             = "platform-dev"
  environment             = "dev"
  deletion_protection     = false
  authorized_master_cidrs = var.authorized_master_cidrs
  labels                  = var.gcp_labels
}
