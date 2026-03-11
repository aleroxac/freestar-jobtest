output "pool_name" {
  description = "The full resource name of the Workload Identity Pool. Use as the workload_identity_provider in google-github-actions/auth."
  value       = google_iam_workload_identity_pool.this.name
}

output "pool_id" {
  description = "The Workload Identity Pool ID."
  value       = google_iam_workload_identity_pool.this.workload_identity_pool_id
}

output "provider_name" {
  description = "The full resource name of the Workload Identity Pool Provider. Pass this as workload_identity_provider in the GitHub Actions auth step."
  value       = google_iam_workload_identity_pool_provider.this.name
}

output "provider_id" {
  description = "The Workload Identity Pool Provider ID."
  value       = google_iam_workload_identity_pool_provider.this.workload_identity_pool_provider_id
}
