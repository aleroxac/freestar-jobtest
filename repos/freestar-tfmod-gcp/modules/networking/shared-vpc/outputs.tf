output "host_project_id" {
  description = "The project ID of the Shared VPC host project."
  value       = google_compute_shared_vpc_host_project.this.project
}

output "service_project_ids" {
  description = "Map of key to service project ID attached to the Shared VPC."
  value       = { for k, sp in google_compute_shared_vpc_service_project.this : k => sp.service_project }
}
