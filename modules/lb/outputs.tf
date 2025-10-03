# Load Balancer Module Outputs

output "lb_ip" {
  description = "Static IP address of the load balancer"
  value       = google_compute_global_address.lb_ip.address
}

output "lb_ip_name" {
  description = "Name of the static IP resource"
  value       = google_compute_global_address.lb_ip.name
}

output "url_map_id" {
  description = "ID of the URL map"
  value       = google_compute_url_map.default.id
}

output "url_map_name" {
  description = "Name of the URL map"
  value       = google_compute_url_map.default.name
}

output "ssl_certificate_id" {
  description = "ID of the managed SSL certificate"
  value       = google_compute_managed_ssl_certificate.default.id
}

output "ssl_certificate_name" {
  description = "Name of the managed SSL certificate"
  value       = google_compute_managed_ssl_certificate.default.name
}

output "placeholder_backend_bucket_id" {
  description = "ID of the placeholder backend bucket"
  value       = google_compute_backend_bucket.placeholder.id
}

output "placeholder_backend_bucket_name" {
  description = "Name of the placeholder backend bucket"
  value       = google_compute_backend_bucket.placeholder.name
}
