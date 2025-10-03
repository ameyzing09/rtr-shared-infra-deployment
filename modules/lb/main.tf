# Load Balancer Module - HTTPS LB, Static IP, Managed Certs, URL Map
# This module creates a global HTTPS load balancer with SSL certificates

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

# Reserve a static IP address for the load balancer
resource "google_compute_global_address" "lb_ip" {
  name         = "${var.lb_name}-ip"
  description  = "Static IP for ${var.environment} load balancer"
  address_type = "EXTERNAL"
}

# Create managed SSL certificate
resource "google_compute_managed_ssl_certificate" "default" {
  name = "${var.lb_name}-cert"

  managed {
    domains = var.ssl_domains
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Create a placeholder backend bucket for initial setup
resource "google_compute_backend_bucket" "placeholder" {
  name        = "${var.lb_name}-placeholder"
  bucket_name = google_storage_bucket.placeholder.name
  enable_cdn  = false
}

# Create a simple HTML page for the placeholder bucket
resource "google_storage_bucket" "placeholder" {
  name          = "${var.project_id}-${var.environment}-placeholder"
  location      = "US"
  force_destroy = true

  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }
}

resource "google_storage_bucket_object" "placeholder_index" {
  name         = "index.html"
  bucket       = google_storage_bucket.placeholder.name
  content_type = "text/html"
  content      = <<-EOF
    <!DOCTYPE html>
    <html>
    <head>
        <title>Recrutr - ${var.environment}</title>
    </head>
    <body>
        <h1>Recrutr ${var.environment} Environment</h1>
        <p>Load balancer is configured and ready for service deployment.</p>
    </body>
    </html>
  EOF
}

# URL map with path-based routing
resource "google_compute_url_map" "default" {
  name            = "${var.lb_name}-url-map"
  description     = "URL map for ${var.environment} load balancer"
  default_service = google_compute_backend_bucket.placeholder.id

  # Route /auth/* to auth service (placeholder for now)
  host_rule {
    hosts        = var.ssl_domains
    path_matcher = "auth"
  }

  path_matcher {
    name            = "auth"
    default_service = google_compute_backend_bucket.placeholder.id

    path_rule {
      paths   = ["/auth/*"]
      service = google_compute_backend_bucket.placeholder.id
    }
  }

  # Route /pipeline/* to pipeline service (placeholder for now)
  host_rule {
    hosts        = var.ssl_domains
    path_matcher = "pipeline"
  }

  path_matcher {
    name            = "pipeline"
    default_service = google_compute_backend_bucket.placeholder.id

    path_rule {
      paths   = ["/pipeline/*"]
      service = google_compute_backend_bucket.placeholder.id
    }
  }

  # Route /job/* to job service (placeholder for now)
  host_rule {
    hosts        = var.ssl_domains
    path_matcher = "job"
  }

  path_matcher {
    name            = "job"
    default_service = google_compute_backend_bucket.placeholder.id

    path_rule {
      paths   = ["/job/*"]
      service = google_compute_backend_bucket.placeholder.id
    }
  }

  # Route /applications/* to applications service (placeholder for now)
  host_rule {
    hosts        = var.ssl_domains
    path_matcher = "applications"
  }

  path_matcher {
    name            = "applications"
    default_service = google_compute_backend_bucket.placeholder.id

    path_rule {
      paths   = ["/applications/*"]
      service = google_compute_backend_bucket.placeholder.id
    }
  }
}

# HTTP to HTTPS redirect
resource "google_compute_url_map" "http_redirect" {
  name = "${var.lb_name}-http-redirect"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}

# Target HTTPS proxy
resource "google_compute_target_https_proxy" "default" {
  name             = "${var.lb_name}-https-proxy"
  url_map          = google_compute_url_map.default.id
  ssl_certificates = [google_compute_managed_ssl_certificate.default.id]

  depends_on = [google_compute_managed_ssl_certificate.default]
}

# Target HTTP proxy (for redirect)
resource "google_compute_target_http_proxy" "http_redirect" {
  name    = "${var.lb_name}-http-redirect-proxy"
  url_map = google_compute_url_map.http_redirect.id
}

# Global forwarding rule for HTTPS
resource "google_compute_global_forwarding_rule" "https" {
  name       = "${var.lb_name}-https-forwarding-rule"
  target     = google_compute_target_https_proxy.default.id
  port_range = "443"
  ip_address = google_compute_global_address.lb_ip.address
}

# Global forwarding rule for HTTP (redirect)
resource "google_compute_global_forwarding_rule" "http" {
  name       = "${var.lb_name}-http-forwarding-rule"
  target     = google_compute_target_http_proxy.http_redirect.id
  port_range = "80"
  ip_address = google_compute_global_address.lb_ip.address
}
