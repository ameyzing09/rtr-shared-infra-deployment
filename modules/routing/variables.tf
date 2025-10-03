# Routing Module Variables

variable "environment" {
  description = "Environment name (dev, ppe, prod)"
  type        = string
}

variable "region" {
  description = "GCP region"
  type        = string
  default     = "us-central1"
}

# Auth service configuration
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

# Pipeline service configuration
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

# Job service configuration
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

# Applications service configuration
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
