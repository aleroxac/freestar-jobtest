# ------------------------------------------------------------------------------------------------
# ARTIFACT REGISTRY REPOSITORIES
# ------------------------------------------------------------------------------------------------
resource "google_artifact_registry_repository" "this" {
  for_each = var.repositories

  project       = var.project_id
  repository_id = each.key
  location      = each.value.location
  format        = each.value.format
  description   = each.value.description
  labels        = each.value.labels
  mode          = each.value.mode
}

# ------------------------------------------------------------------------------------------------
# IAM - GRANT ACCESS TO REPOSITORIES
# ------------------------------------------------------------------------------------------------
resource "google_artifact_registry_repository_iam_member" "this" {
  for_each = local.iam_bindings

  project    = var.project_id
  location   = google_artifact_registry_repository.this[each.value.repo_key].location
  repository = google_artifact_registry_repository.this[each.value.repo_key].repository_id
  role       = each.value.role
  member     = each.value.member
}
