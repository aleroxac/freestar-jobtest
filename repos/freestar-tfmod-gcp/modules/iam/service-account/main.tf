# ------------------------------------------------------------------------------------------------
# SERVICE ACCOUNTS
# ------------------------------------------------------------------------------------------------
resource "google_service_account" "this" {
  for_each = var.service_accounts

  project      = var.project_id
  account_id   = each.key
  display_name = each.value.display_name
  description  = each.value.description
}

# ------------------------------------------------------------------------------------------------
# CUSTOM IAM ROLES
# ------------------------------------------------------------------------------------------------
resource "google_project_iam_custom_role" "this" {
  for_each = var.custom_roles

  project     = var.project_id
  role_id     = each.key
  title       = each.value.title
  description = each.value.description
  permissions = each.value.permissions
}

# ------------------------------------------------------------------------------------------------
# PROJECT IAM BINDINGS — predefined roles
# ------------------------------------------------------------------------------------------------
resource "google_project_iam_member" "this" {
  for_each = local.role_bindings

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.this[each.value.sa_key].email}"
}

# ------------------------------------------------------------------------------------------------
# PROJECT IAM BINDINGS — custom roles
# ------------------------------------------------------------------------------------------------
resource "google_project_iam_member" "custom_role" {
  for_each = local.custom_role_bindings

  project = var.project_id
  role    = google_project_iam_custom_role.this[each.value.role_key].id
  member  = "serviceAccount:${google_service_account.this[each.value.sa_key].email}"
}
