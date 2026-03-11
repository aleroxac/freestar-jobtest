output "repository_ids" {
  description = "Map of repository key to repository ID."
  value       = { for k, r in google_artifact_registry_repository.this : k => r.repository_id }
}

output "repository_names" {
  description = "Map of repository key to fully-qualified repository name (projects/{project}/locations/{location}/repositories/{id})."
  value       = { for k, r in google_artifact_registry_repository.this : k => r.name }
}

output "registry_urls" {
  description = "Map of repository key to registry base URL. For DOCKER repositories use this as the image prefix: {location}-docker.pkg.dev/{project}/{repository_id}."
  value = {
    for k, r in google_artifact_registry_repository.this : k =>
    "${r.location}-docker.pkg.dev/${var.project_id}/${r.repository_id}"
  }
}
