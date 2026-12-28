output "aws_vpc_id" {
  description = "Dev AWS VPC ID."
  value       = module.aws_network.vpc_id
}

output "aws_private_subnets" {
  description = "Dev AWS private subnet IDs."
  value       = module.aws_network.private_subnet_ids
}

output "gcp_gke_cluster_name" {
  description = "Dev GCP GKE cluster name."
  value       = module.gcp_gke_platform.cluster_name
}
