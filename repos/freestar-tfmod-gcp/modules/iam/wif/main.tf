# ------------------------------------------------------------------------------------------------
# PROJECT DATA
# ------------------------------------------------------------------------------------------------
data "google_project" "this" {
  project_id = var.project_id
}

# ------------------------------------------------------------------------------------------------
# WORKLOAD IDENTITY POOL
# ------------------------------------------------------------------------------------------------
resource "google_iam_workload_identity_pool" "this" {
  project                   = var.project_id
  workload_identity_pool_id = var.pool_id
  display_name              = var.pool_display_name
  description               = var.pool_description
}

# ------------------------------------------------------------------------------------------------
# GITHUB ACTIONS OIDC PROVIDER
# ------------------------------------------------------------------------------------------------
resource "google_iam_workload_identity_pool_provider" "this" {
  project                            = var.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.this.workload_identity_pool_id
  workload_identity_pool_provider_id = var.provider_id
  display_name                       = var.provider_display_name

  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.actor"            = "assertion.actor"
    "attribute.repository"       = "assertion.repository"
    "attribute.repository_owner" = "assertion.repository_owner"
  }

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }
}

# ------------------------------------------------------------------------------------------------
# SERVICE ACCOUNT IMPERSONATION BINDINGS
# Grants each GitHub repository the ability to impersonate each service account.
# ------------------------------------------------------------------------------------------------
resource "google_service_account_iam_member" "this" {
  for_each = local.sa_repo_bindings

  service_account_id = "projects/${var.project_id}/serviceAccounts/${each.value.service_account_email}"
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.this.name}/attribute.repository/${each.value.repository}"
}
