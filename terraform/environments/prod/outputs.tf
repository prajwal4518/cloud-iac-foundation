output "aws_vpc_id" {
  description = "Production AWS VPC ID."
  value       = module.aws_network.vpc_id
}

output "aws_private_subnets" {
  description = "Production AWS private subnet IDs across 3 AZs."
  value       = module.aws_network.private_subnet_ids
}

output "gcp_gke_cluster_name" {
  description = "Production GCP GKE cluster name."
  value       = module.gcp_gke_platform.cluster_name
}
