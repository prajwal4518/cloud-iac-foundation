output "vpc_id" {
  description = "ID of the provisioned AWS VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "IPv4 CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "List of public subnet IDs."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of private workload subnet IDs."
  value       = aws_subnet.private[*].id
}

output "nat_gateway_public_ips" {
  description = "Public Elastic IPs allocated to NAT Gateways."
  value       = aws_eip.nat[*].public_ip
}
