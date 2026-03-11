output "secret_ids" {
  description = "Map of secret key to Secret Manager secret ID."
  value       = { for k, s in google_secret_manager_secret.this : k => s.secret_id }
}

output "secret_names" {
  description = "Map of secret key to fully-qualified secret name (projects/{project}/secrets/{secret_id})."
  value       = { for k, s in google_secret_manager_secret.this : k => s.name }
}

output "version_names" {
  description = "Map of secret key to the initial secret version fully-qualified name."
  value       = { for k, v in google_secret_manager_secret_version.initial : k => v.name }
  sensitive   = true
}
