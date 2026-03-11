output "service_names" {
  description = "Map of service key to Cloud Run service name."
  value       = { for k, v in google_cloud_run_v2_service.this : k => v.name }
}

output "service_uris" {
  description = "Map of service key to the HTTPS URL of the Cloud Run service."
  value       = { for k, v in google_cloud_run_v2_service.this : k => v.uri }
}

output "service_ids" {
  description = "Map of service key to the fully-qualified resource ID of the Cloud Run service."
  value       = { for k, v in google_cloud_run_v2_service.this : k => v.id }
}

output "latest_ready_revisions" {
  description = "Map of service key to the name of the latest ready revision."
  value       = { for k, v in google_cloud_run_v2_service.this : k => v.latest_ready_revision }
}
