# Network Module Variables
# All configuration is externalized to variables for reusability across environments

variable "environment" {
  description = "Environment name (dev, ppe, prod)"
  type        = string
}

variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}

variable "region" {
  description = "GCP region for the network resources"
  type        = string
  default     = "us-central1"
}

variable "subnet_cidr" {
  description = "CIDR block for the main subnet"
  type        = string
  default     = "10.0.0.0/24"
}

variable "pods_cidr" {
  description = "CIDR block for GKE pods (secondary range)"
  type        = string
  default     = "10.1.0.0/16"
}

variable "services_cidr" {
  description = "CIDR block for GKE services (secondary range)"
  type        = string
  default     = "10.2.0.0/20"
}

variable "connector_cidr" {
  description = "CIDR block for the VPC connector"
  type        = string
  default     = "10.8.0.0/28"
}

variable "connector_min_instances" {
  description = "Minimum number of VPC connector instances"
  type        = number
  default     = 2
}

variable "connector_max_instances" {
  description = "Maximum number of VPC connector instances"
  type        = number
  default     = 10
}

variable "egress_nat_enabled" {
  description = "Enable Cloud NAT for egress traffic"
  type        = bool
  default     = false
}
