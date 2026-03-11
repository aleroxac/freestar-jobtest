output "artifact_registry_url" {
  description = "Base URL for the Docker repository. Append /<image>:<tag> to build a full image reference."
  value       = module.artifact_registry.registry_urls[local.repo_key]
}

output "service_account_email" {
  description = "Email of the Cloud Run runtime service account."
  value       = module.service_account.emails[local.sa_key]
}

output "secret_id" {
  description = "Secret Manager secret ID holding the app environment config."
  value       = module.secret.secret_ids[local.secret_key]
}

output "cloud_run_url" {
  description = "Public HTTPS URL of the Cloud Run service."
  value       = module.cloud_run.service_uris["${var.env}-${var.app_name}"]
}

output "cloud_run_service_name" {
  description = "Name of the deployed Cloud Run service."
  value       = module.cloud_run.service_names["${var.env}-${var.app_name}"]
}

output "custom_role_id" {
  description = "Full ID of the custom IAM role assigned to the service account."
  value       = google_project_iam_custom_role.app_role.id
}
