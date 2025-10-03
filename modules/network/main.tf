# Network Module - VPC, Subnets, Firewall, SVPC Connector, NAT
# This module creates the foundational networking infrastructure for each environment

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

# Create VPC for the environment
resource "google_compute_network" "main" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
  description             = "VPC for ${var.environment} environment"
}

# Create subnet for the VPC
resource "google_compute_subnetwork" "main" {
  name          = "${var.vpc_name}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.main.id

  # Enable private Google access for Cloud SQL and other services
  private_ip_google_access = true

  # Secondary IP ranges for GKE pods and services (if needed later)
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = var.pods_cidr
  }

  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = var.services_cidr
  }
}

# Firewall rule to allow internal traffic
resource "google_compute_firewall" "allow_internal" {
  name    = "${var.vpc_name}-allow-internal"
  network = google_compute_network.main.name

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "udp"
    ports    = ["0-65535"]
  }

  allow {
    protocol = "icmp"
  }

  source_ranges = [var.subnet_cidr]
  target_tags   = ["internal"]
}

# Firewall rule to allow HTTPS traffic from load balancer
resource "google_compute_firewall" "allow_https" {
  name    = "${var.vpc_name}-allow-https"
  network = google_compute_network.main.name

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["https-server"]
}

# Firewall rule to allow HTTP traffic (for health checks)
resource "google_compute_firewall" "allow_http" {
  name    = "${var.vpc_name}-allow-http"
  network = google_compute_network.main.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"] # GCP health check ranges
  target_tags   = ["http-server"]
}

# Serverless VPC Connector for Cloud Run
resource "google_vpc_access_connector" "connector" {
  name          = "${var.vpc_name}-connector"
  ip_cidr_range = var.connector_cidr
  network       = google_compute_network.main.name
  region        = var.region

  # Use minimal instances for cost optimization
  min_instances = var.connector_min_instances
  max_instances = var.connector_max_instances
}

# Cloud Router for NAT Gateway
resource "google_compute_router" "router" {
  name    = "${var.vpc_name}-router"
  region  = var.region
  network = google_compute_network.main.id
}

# Cloud NAT Gateway (optional, only if egress_nat_enabled is true)
resource "google_compute_router_nat" "nat" {
  count                              = var.egress_nat_enabled ? 1 : 0
  name                               = "${var.vpc_name}-nat"
  router                             = google_compute_router.router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}
