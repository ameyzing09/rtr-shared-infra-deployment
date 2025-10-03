# Routing Module - Serverless NEGs and URL Map Updates
# This module creates serverless network endpoint groups for Cloud Run services
# and provides functions to update the load balancer URL map

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

# Serverless NEG for Auth service
resource "google_compute_region_network_endpoint_group" "auth_neg" {
  count                 = var.auth_service_url != null ? 1 : 0
  name                  = "${var.environment}-auth-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = var.auth_service_name
  }
}

# Backend service for Auth
resource "google_compute_backend_service" "auth" {
  count       = var.auth_service_url != null ? 1 : 0
  name        = "${var.environment}-auth-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30

  backend {
    group = google_compute_region_network_endpoint_group.auth_neg[0].id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  health_checks = [google_compute_health_check.auth[0].id]
}

# Health check for Auth service
resource "google_compute_health_check" "auth" {
  count   = var.auth_service_url != null ? 1 : 0
  name    = "${var.environment}-auth-health-check"
  timeout_sec = 5
  check_interval_sec = 10

  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}

# Serverless NEG for Pipeline service
resource "google_compute_region_network_endpoint_group" "pipeline_neg" {
  count                 = var.pipeline_service_url != null ? 1 : 0
  name                  = "${var.environment}-pipeline-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = var.pipeline_service_name
  }
}

# Backend service for Pipeline
resource "google_compute_backend_service" "pipeline" {
  count       = var.pipeline_service_url != null ? 1 : 0
  name        = "${var.environment}-pipeline-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30

  backend {
    group = google_compute_region_network_endpoint_group.pipeline_neg[0].id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  health_checks = [google_compute_health_check.pipeline[0].id]
}

# Health check for Pipeline service
resource "google_compute_health_check" "pipeline" {
  count   = var.pipeline_service_url != null ? 1 : 0
  name    = "${var.environment}-pipeline-health-check"
  timeout_sec = 5
  check_interval_sec = 10

  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}

# Serverless NEG for Job service
resource "google_compute_region_network_endpoint_group" "job_neg" {
  count                 = var.job_service_url != null ? 1 : 0
  name                  = "${var.environment}-job-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = var.job_service_name
  }
}

# Backend service for Job
resource "google_compute_backend_service" "job" {
  count       = var.job_service_url != null ? 1 : 0
  name        = "${var.environment}-job-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30

  backend {
    group = google_compute_region_network_endpoint_group.job_neg[0].id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  health_checks = [google_compute_health_check.job[0].id]
}

# Health check for Job service
resource "google_compute_health_check" "job" {
  count   = var.job_service_url != null ? 1 : 0
  name    = "${var.environment}-job-health-check"
  timeout_sec = 5
  check_interval_sec = 10

  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}

# Serverless NEG for Applications service
resource "google_compute_region_network_endpoint_group" "applications_neg" {
  count                 = var.applications_service_url != null ? 1 : 0
  name                  = "${var.environment}-applications-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = var.applications_service_name
  }
}

# Backend service for Applications
resource "google_compute_backend_service" "applications" {
  count       = var.applications_service_url != null ? 1 : 0
  name        = "${var.environment}-applications-backend"
  protocol    = "HTTP"
  port_name   = "http"
  timeout_sec = 30

  backend {
    group = google_compute_region_network_endpoint_group.applications_neg[0].id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  health_checks = [google_compute_health_check.applications[0].id]
}

# Health check for Applications service
resource "google_compute_health_check" "applications" {
  count   = var.applications_service_url != null ? 1 : 0
  name    = "${var.environment}-applications-health-check"
  timeout_sec = 5
  check_interval_sec = 10

  http_health_check {
    port         = 8080
    request_path = "/health"
  }
}
