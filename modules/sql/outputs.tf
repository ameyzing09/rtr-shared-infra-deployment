# SQL Module Outputs

output "instance_id" {
  description = "ID of the Cloud SQL instance"
  value       = var.enabled ? google_sql_database_instance.main[0].id : null
}

output "instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = var.enabled ? google_sql_database_instance.main[0].name : null
}

output "instance_connection_name" {
  description = "Connection name of the Cloud SQL instance"
  value       = var.enabled ? google_sql_database_instance.main[0].connection_name : null
}

output "private_ip_address" {
  description = "Private IP address of the Cloud SQL instance"
  value       = var.enabled ? google_sql_database_instance.main[0].private_ip_address : null
}

output "database_name" {
  description = "Name of the created database"
  value       = var.enabled ? google_sql_database.main[0].name : null
}

output "database_user" {
  description = "Name of the database user"
  value       = var.enabled ? google_sql_user.main[0].name : null
}

output "password_secret_id" {
  description = "Secret Manager secret ID for the database password"
  value       = var.enabled ? google_secret_manager_secret.db_password[0].secret_id : null
}

output "connection_string_secret_id" {
  description = "Secret Manager secret ID for the database connection string"
  value       = var.enabled ? google_secret_manager_secret.db_connection_string[0].secret_id : null
}

output "host_secret_id" {
  description = "Secret Manager secret ID for the database host"
  value       = var.enabled ? google_secret_manager_secret.db_host[0].secret_id : null
}
