output "emails" {
  description = "Map of service account key to email address."
  value       = { for k, sa in google_service_account.this : k => sa.email }
}

output "names" {
  description = "Map of service account key to fully-qualified name (projects/{project}/serviceAccounts/{email})."
  value       = { for k, sa in google_service_account.this : k => sa.name }
}

output "members" {
  description = "Map of service account key to IAM member string (serviceAccount:{email}). Ready to pass into any IAM binding."
  value       = { for k, sa in google_service_account.this : k => "serviceAccount:${sa.email}" }
}

output "custom_role_ids" {
  description = "Map of custom role key to fully-qualified role ID (projects/{project}/roles/{role_id})."
  value       = { for k, r in google_project_iam_custom_role.this : k => r.id }
}
