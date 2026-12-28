output "network_id" {
  description = "ID of the GCP VPC network."
  value       = google_compute_network.this.id
}

output "subnet_id" {
  description = "ID of the GKE subnetwork."
  value       = google_compute_subnetwork.gke.id
}

output "cluster_name" {
  description = "Name of the provisioned GKE cluster."
  value       = google_container_cluster.this.name
}

output "cluster_endpoint" {
  description = "Control plane endpoint for the GKE cluster."
  value       = google_container_cluster.this.endpoint
  sensitive   = true
}
