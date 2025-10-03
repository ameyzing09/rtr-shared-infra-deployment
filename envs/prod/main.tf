# Production Environment Configuration
# This file orchestrates all modules for the production environment

terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }

  # Backend configuration for state storage
  backend "gcs" {
    bucket = "recrutr-terraform-state"
    prefix = "shared-infra/prod"
  }
}

# Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

# Network Module - Creates VPC, subnets, firewall rules, VPC connector
module "network" {
  source = "../../modules/network"

  environment                = var.environment
  vpc_name                  = "${var.environment}-vpc"
  region                    = var.region
  subnet_cidr               = var.subnet_cidr
  pods_cidr                 = var.pods_cidr
  services_cidr             = var.services_cidr
  connector_cidr            = var.connector_cidr
  connector_min_instances   = var.connector_min_instances
  connector_max_instances   = var.connector_max_instances
  egress_nat_enabled        = var.egress_nat_enabled
}

# Load Balancer Module - Creates HTTPS LB, static IP, SSL certs, URL map
module "load_balancer" {
  source = "../../modules/lb"

  environment = var.environment
  lb_name     = "${var.environment}-lb"
  project_id  = var.project_id
  ssl_domains = var.ssl_domains
  region      = var.region
}

# Routing Module - Creates Serverless NEGs for Cloud Run services
module "routing" {
  source = "../../modules/routing"

  environment = var.environment
  region      = var.region

  # Auth service configuration (placeholder for now)
  auth_service_name = var.auth_service_name
  auth_service_url  = var.auth_service_url

  # Pipeline service configuration (placeholder for now)
  pipeline_service_name = var.pipeline_service_name
  pipeline_service_url  = var.pipeline_service_url

  # Job service configuration (placeholder for now)
  job_service_name = var.job_service_name
  job_service_url  = var.job_service_url

  # Applications service configuration (placeholder for now)
  applications_service_name = var.applications_service_name
  applications_service_url  = var.applications_service_url
}

# SQL Module - Creates Cloud SQL MySQL instance (disabled for prod initially)
module "sql" {
  source = "../../modules/sql"

  enabled     = var.sql_enabled
  environment = var.environment
  vpc_id      = module.network.vpc_id
  region      = var.region

  mysql_version           = var.mysql_version
  instance_tier           = var.sql_instance_tier
  availability_type       = var.sql_availability_type
  disk_type              = var.sql_disk_type
  disk_size              = var.sql_disk_size
  disk_autoresize_limit  = var.sql_disk_autoresize_limit
  deletion_protection    = var.sql_deletion_protection
  database_name          = var.database_name
  database_user          = var.database_user
  innodb_buffer_pool_size = var.innodb_buffer_pool_size
  max_connections        = var.max_connections
}
