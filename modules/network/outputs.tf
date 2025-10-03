# Network Module Outputs
# These outputs are used by other modules and environments

output "vpc_id" {
  description = "ID of the created VPC"
  value       = google_compute_network.main.id
}

output "vpc_name" {
  description = "Name of the created VPC"
  value       = google_compute_network.main.name
}

output "subnet_id" {
  description = "ID of the created subnet"
  value       = google_compute_subnetwork.main.id
}

output "subnet_name" {
  description = "Name of the created subnet"
  value       = google_compute_subnetwork.main.name
}

output "subnet_cidr" {
  description = "CIDR block of the subnet"
  value       = google_compute_subnetwork.main.ip_cidr_range
}

output "connector_id" {
  description = "ID of the VPC connector"
  value       = google_vpc_access_connector.connector.id
}

output "connector_name" {
  description = "Name of the VPC connector"
  value       = google_vpc_access_connector.connector.name
}

output "router_id" {
  description = "ID of the Cloud Router"
  value       = google_compute_router.router.id
}

output "router_name" {
  description = "Name of the Cloud Router"
  value       = google_compute_router.router.name
}

output "nat_gateway_ip" {
  description = "External IP of the NAT Gateway (if enabled)"
  value       = var.egress_nat_enabled ? google_compute_router_nat.nat[0].nat_ips : null
}
