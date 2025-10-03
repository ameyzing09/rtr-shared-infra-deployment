# SQL Module Variables

variable "enabled" {
  description = "Whether to create the Cloud SQL instance (disabled for ppe/prod initially)"
  type        = bool
  default     = true
}

variable "environment" {
  description = "Environment name (dev, ppe, prod)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where the Cloud SQL instance will be deployed"
  type        = string
}

variable "region" {
  description = "GCP region for the Cloud SQL instance"
  type        = string
  default     = "us-central1"
}

variable "mysql_version" {
  description = "MySQL version"
  type        = string
  default     = "MYSQL_8_0"
}

variable "instance_tier" {
  description = "Cloud SQL instance tier"
  type        = string
  default     = "db-f1-micro"
}

variable "availability_type" {
  description = "Availability type (ZONAL or REGIONAL)"
  type        = string
  default     = "ZONAL"
}

variable "disk_type" {
  description = "Disk type (PD_SSD or PD_STANDARD)"
  type        = string
  default     = "PD_SSD"
}

variable "disk_size" {
  description = "Initial disk size in GB"
  type        = number
  default     = 20
}

variable "disk_autoresize_limit" {
  description = "Maximum disk size for autoresize in GB"
  type        = number
  default     = 100
}

variable "deletion_protection" {
  description = "Enable deletion protection"
  type        = bool
  default     = false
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
  default     = "128"
}

variable "max_connections" {
  description = "Maximum number of connections"
  type        = string
  default     = "100"
}
