# SQL Module - Cloud SQL MySQL Instance and Secret Manager
# This module creates Cloud SQL instances with private IP and manages credentials

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# Generate a random password for the database
resource "random_password" "db_password" {
  count   = var.enabled ? 1 : 0
  length  = 16
  special = true
}

# Store database password in Secret Manager
resource "google_secret_manager_secret" "db_password" {
  count   = var.enabled ? 1 : 0
  secret_id = "${var.environment}-db-password"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "db_password" {
  count       = var.enabled ? 1 : 0
  secret      = google_secret_manager_secret.db_password[0].id
  secret_data = random_password.db_password[0].result
}

# Create a private service connection for Cloud SQL
resource "google_compute_global_address" "private_ip_address" {
  count         = var.enabled ? 1 : 0
  name          = "${var.environment}-db-private-ip"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.vpc_id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  count                 = var.enabled ? 1 : 0
  network               = var.vpc_id
  service               = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address[0].name]
}

# Cloud SQL MySQL instance
resource "google_sql_database_instance" "main" {
  count            = var.enabled ? 1 : 0
  name             = "${var.environment}-mysql-instance"
  database_version = var.mysql_version
  region           = var.region

  settings {
    tier                        = var.instance_tier
    availability_type           = var.availability_type
    disk_type                  = var.disk_type
    disk_size                  = var.disk_size
    disk_autoresize            = true
    disk_autoresize_limit      = var.disk_autoresize_limit
    deletion_protection_enabled = var.deletion_protection

    # Enable private IP
    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = var.vpc_id
      enable_private_path_for_google_cloud_services = true
    }

    # Backup configuration
    backup_configuration {
      enabled                        = true
      start_time                     = "03:00"
      location                       = var.region
      point_in_time_recovery_enabled = true
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }

    # Maintenance window
    maintenance_window {
      day          = 7  # Sunday
      hour         = 3
      update_track = "stable"
    }

    # Database flags for performance
    database_flags {
      name  = "innodb_buffer_pool_size"
      value = var.innodb_buffer_pool_size
    }

    database_flags {
      name  = "max_connections"
      value = var.max_connections
    }

    # Insights configuration
    insights_config {
      query_insights_enabled  = true
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = true
    }
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}

# Create the main database
resource "google_sql_database" "main" {
  count     = var.enabled ? 1 : 0
  name      = var.database_name
  instance  = google_sql_database_instance.main[0].name
  charset   = "utf8mb4"
  collation = "utf8mb4_unicode_ci"
}

# Create database user
resource "google_sql_user" "main" {
  count    = var.enabled ? 1 : 0
  name     = var.database_user
  instance = google_sql_database_instance.main[0].name
  password = random_password.db_password[0].result
  type     = "BUILT_IN"
}

# Store connection information in Secret Manager
resource "google_secret_manager_secret" "db_connection_string" {
  count     = var.enabled ? 1 : 0
  secret_id = "${var.environment}-db-connection-string"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "db_connection_string" {
  count       = var.enabled ? 1 : 0
  secret      = google_secret_manager_secret.db_connection_string[0].id
  secret_data = "mysql://${var.database_user}:${random_password.db_password[0].result}@${google_sql_database_instance.main[0].private_ip_address}:3306/${var.database_name}"
  
  depends_on = [google_sql_database_instance.main]
}

# Store database host in Secret Manager
resource "google_secret_manager_secret" "db_host" {
  count     = var.enabled ? 1 : 0
  secret_id = "${var.environment}-db-host"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "db_host" {
  count       = var.enabled ? 1 : 0
  secret      = google_secret_manager_secret.db_host[0].id
  secret_data = google_sql_database_instance.main[0].private_ip_address
  
  depends_on = [google_sql_database_instance.main]
}
