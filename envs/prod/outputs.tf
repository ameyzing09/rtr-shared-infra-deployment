# Production Environment Outputs
# These outputs provide important information about the deployed infrastructure

# Network Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = module.network.vpc_id
}

output "vpc_name" {
  description = "Name of the VPC"
  value       = module.network.vpc_name
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = module.network.subnet_id
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = module.network.subnet_name
}

output "connector_id" {
  description = "ID of the VPC connector"
  value       = module.network.connector_id
}

output "connector_name" {
  description = "Name of the VPC connector"
  value       = module.network.connector_name
}

# Load Balancer Outputs
output "load_balancer_ip" {
  description = "Static IP address of the load balancer"
  value       = module.load_balancer.lb_ip
}

output "load_balancer_ip_name" {
  description = "Name of the static IP resource"
  value       = module.load_balancer.lb_ip_name
}

output "url_map_id" {
  description = "ID of the URL map"
  value       = module.load_balancer.url_map_id
}

output "url_map_name" {
  description = "Name of the URL map"
  value       = module.load_balancer.url_map_name
}

output "ssl_certificate_id" {
  description = "ID of the managed SSL certificate"
  value       = module.load_balancer.ssl_certificate_id
}

output "ssl_certificate_name" {
  description = "Name of the managed SSL certificate"
  value       = module.load_balancer.ssl_certificate_name
}

# Routing Outputs
output "auth_backend_service_id" {
  description = "ID of the auth backend service"
  value       = module.routing.auth_backend_service_id
}

output "pipeline_backend_service_id" {
  description = "ID of the pipeline backend service"
  value       = module.routing.pipeline_backend_service_id
}

output "job_backend_service_id" {
  description = "ID of the job backend service"
  value       = module.routing.job_backend_service_id
}

output "applications_backend_service_id" {
  description = "ID of the applications backend service"
  value       = module.routing.applications_backend_service_id
}

# SQL Outputs (only if enabled)
output "sql_instance_id" {
  description = "ID of the Cloud SQL instance"
  value       = var.sql_enabled ? module.sql.instance_id : null
}

output "sql_instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = var.sql_enabled ? module.sql.instance_name : null
}

output "sql_private_ip" {
  description = "Private IP address of the Cloud SQL instance"
  value       = var.sql_enabled ? module.sql.private_ip_address : null
}

output "sql_connection_name" {
  description = "Connection name of the Cloud SQL instance"
  value       = var.sql_enabled ? module.sql.instance_connection_name : null
}

output "sql_password_secret_id" {
  description = "Secret Manager secret ID for the database password"
  value       = var.sql_enabled ? module.sql.password_secret_id : null
}

output "sql_connection_string_secret_id" {
  description = "Secret Manager secret ID for the database connection string"
  value       = var.sql_enabled ? module.sql.connection_string_secret_id : null
}

output "sql_host_secret_id" {
  description = "Secret Manager secret ID for the database host"
  value       = var.sql_enabled ? module.sql.host_secret_id : null
}

# Environment Summary
output "environment_summary" {
  description = "Summary of the deployed environment"
  value = {
    environment     = var.environment
    project_id      = var.project_id
    region          = var.region
    load_balancer_ip = module.load_balancer.lb_ip
    ssl_domains     = var.ssl_domains
    sql_enabled     = var.sql_enabled
    vpc_connector   = module.network.connector_name
  }
}
