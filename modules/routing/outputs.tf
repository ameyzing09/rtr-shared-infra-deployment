# Routing Module Outputs

output "auth_backend_service_id" {
  description = "ID of the auth backend service"
  value       = var.auth_service_url != null ? google_compute_backend_service.auth[0].id : null
}

output "auth_backend_service_name" {
  description = "Name of the auth backend service"
  value       = var.auth_service_url != null ? google_compute_backend_service.auth[0].name : null
}

output "pipeline_backend_service_id" {
  description = "ID of the pipeline backend service"
  value       = var.pipeline_service_url != null ? google_compute_backend_service.pipeline[0].id : null
}

output "pipeline_backend_service_name" {
  description = "Name of the pipeline backend service"
  value       = var.pipeline_service_url != null ? google_compute_backend_service.pipeline[0].name : null
}

output "job_backend_service_id" {
  description = "ID of the job backend service"
  value       = var.job_service_url != null ? google_compute_backend_service.job[0].id : null
}

output "job_backend_service_name" {
  description = "Name of the job backend service"
  value       = var.job_service_url != null ? google_compute_backend_service.job[0].name : null
}

output "applications_backend_service_id" {
  description = "ID of the applications backend service"
  value       = var.applications_service_url != null ? google_compute_backend_service.applications[0].id : null
}

output "applications_backend_service_name" {
  description = "Name of the applications backend service"
  value       = var.applications_service_url != null ? google_compute_backend_service.applications[0].name : null
}

output "auth_neg_id" {
  description = "ID of the auth network endpoint group"
  value       = var.auth_service_url != null ? google_compute_region_network_endpoint_group.auth_neg[0].id : null
}

output "pipeline_neg_id" {
  description = "ID of the pipeline network endpoint group"
  value       = var.pipeline_service_url != null ? google_compute_region_network_endpoint_group.pipeline_neg[0].id : null
}

output "job_neg_id" {
  description = "ID of the job network endpoint group"
  value       = var.job_service_url != null ? google_compute_region_network_endpoint_group.job_neg[0].id : null
}

output "applications_neg_id" {
  description = "ID of the applications network endpoint group"
  value       = var.applications_service_url != null ? google_compute_region_network_endpoint_group.applications_neg[0].id : null
}
