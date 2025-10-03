# Load Balancer Module Variables

variable "environment" {
  description = "Environment name (dev, ppe, prod)"
  type        = string
}

variable "lb_name" {
  description = "Name of the load balancer"
  type        = string
}

variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "ssl_domains" {
  description = "List of domains for SSL certificate"
  type        = list(string)
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}
