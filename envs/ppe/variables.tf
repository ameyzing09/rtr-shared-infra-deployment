# PPE Environment Variables
# All configuration values for the pre-production environment

# Environment Configuration
variable "environment" {
  description = "Environment name"
  type        = string
  default     = "ppe"
}

variable "project_id" {
  description = "GCP project ID for ppe environment"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

# Network Configuration
variable "subnet_cidr" {
  description = "CIDR block for the main subnet"
  type        = string
  default     = "10.10.0.0/24"
}

variable "pods_cidr" {
  description = "CIDR block for GKE pods (secondary range)"
  type        = string
  default     = "10.11.0.0/16"
}

variable "services_cidr" {
  description = "CIDR block for GKE services (secondary range)"
  type        = string
  default     = "10.12.0.0/20"
}

variable "connector_cidr" {
  description = "CIDR block for the VPC connector"
  type        = string
  default     = "10.18.0.0/28"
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

# Load Balancer Configuration
variable "ssl_domains" {
  description = "List of domains for SSL certificate"
  type        = list(string)
  default     = ["ppe.recrutr.in", "*.ppe.recrutr.in"]
}

# Service Configuration (placeholders for now)
variable "auth_service_name" {
  description = "Name of the auth Cloud Run service"
  type        = string
  default     = null
}

variable "auth_service_url" {
  description = "URL of the auth Cloud Run service"
  type        = string
  default     = null
}

variable "pipeline_service_name" {
  description = "Name of the pipeline Cloud Run service"
  type        = string
  default     = null
}

variable "pipeline_service_url" {
  description = "URL of the pipeline Cloud Run service"
  type        = string
  default     = null
}

variable "job_service_name" {
  description = "Name of the job Cloud Run service"
  type        = string
  default     = null
}

variable "job_service_url" {
  description = "URL of the job Cloud Run service"
  type        = string
  default     = null
}

variable "applications_service_name" {
  description = "Name of the applications Cloud Run service"
  type        = string
  default     = null
}

variable "applications_service_url" {
  description = "URL of the applications Cloud Run service"
  type        = string
  default     = null
}

# SQL Configuration
variable "sql_enabled" {
  description = "Enable Cloud SQL instance (disabled for ppe initially)"
  type        = bool
  default     = false
}

variable "mysql_version" {
  description = "MySQL version"
  type        = string
  default     = "MYSQL_8_0"
}

variable "sql_instance_tier" {
  description = "Cloud SQL instance tier"
  type        = string
  default     = "db-n1-standard-1"
}

variable "sql_availability_type" {
  description = "Availability type (ZONAL or REGIONAL)"
  type        = string
  default     = "REGIONAL"
}

variable "sql_disk_type" {
  description = "Disk type (PD_SSD or PD_STANDARD)"
  type        = string
  default     = "PD_SSD"
}

variable "sql_disk_size" {
  description = "Initial disk size in GB"
  type        = number
  default     = 50
}

variable "sql_disk_autoresize_limit" {
  description = "Maximum disk size for autoresize in GB"
  type        = number
  default     = 200
}

variable "sql_deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = true
}

variable "database_name" {
  description = "Name of the database to create"
  type        = string
  default     = "recrutr"
}

variable "database_user" {
  description = "Name of the database user to create"
  type        = string
  default     = "recrutr_user"
}

variable "innodb_buffer_pool_size" {
  description = "InnoDB buffer pool size in MB"
  type        = string
  default     = "256"
}

variable "max_connections" {
  description = "Maximum number of connections"
  type        = string
  default     = "200"
}
