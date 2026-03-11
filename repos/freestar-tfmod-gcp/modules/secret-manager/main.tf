# ------------------------------------------------------------------------------------------------
# SECRET MANAGER SECRETS
# ------------------------------------------------------------------------------------------------
resource "google_secret_manager_secret" "this" {
  for_each = var.secrets

  project   = var.project_id
  secret_id = each.key
  labels    = each.value.labels

  replication {
    dynamic "auto" {
      for_each = each.value.replication == "automatic" ? [1] : []
      content {}
    }

    dynamic "user_managed" {
      for_each = each.value.replication == "user_managed" ? [1] : []
      content {
        dynamic "replicas" {
          for_each = each.value.replication_locations
          content {
            location = replicas.value
          }
        }
      }
    }
  }
}

# ------------------------------------------------------------------------------------------------
# SECRET IAM MEMBERS
# ------------------------------------------------------------------------------------------------
locals {
  secret_iam_members = {
    for pair in flatten([
      for secret_key, secret in var.secrets : [
        for binding in secret.iam_members : {
          key        = "${secret_key}/${binding.role}/${binding.member}"
          secret_key = secret_key
          role       = binding.role
          member     = binding.member
        }
      ]
    ]) : pair.key => pair
  }
}

resource "google_secret_manager_secret_iam_member" "this" {
  for_each = local.secret_iam_members

  project   = var.project_id
  secret_id = google_secret_manager_secret.this[each.value.secret_key].secret_id
  role      = each.value.role
  member    = each.value.member
}

# ------------------------------------------------------------------------------------------------
# INITIAL SECRET VERSION
# Created once at secret creation time. Subsequent changes to secret_data are ignored
# so that Terraform does not rotate or recreate the version on future applies.
# ------------------------------------------------------------------------------------------------
resource "google_secret_manager_secret_version" "initial" {
  for_each = var.secrets

  secret      = google_secret_manager_secret.this[each.key].id
  secret_data = each.value.secret_data

  lifecycle {
    ignore_changes = [secret_data]
  }
}
