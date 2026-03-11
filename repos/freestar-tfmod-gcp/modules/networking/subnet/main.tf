# ------------------------------------------------------------------------------------------------
# SUBNETS
# ------------------------------------------------------------------------------------------------
resource "google_compute_subnetwork" "this" {
  for_each = var.subnets

  project                  = var.host_project_id
  network                  = var.network_self_link
  name                     = each.key
  region                   = each.value.region
  ip_cidr_range            = each.value.cidr
  private_ip_google_access = each.value.private_google_access
  description              = each.value.description

  dynamic "secondary_ip_range" {
    for_each = each.value.secondary_ranges
    content {
      range_name    = secondary_ip_range.value.name
      ip_cidr_range = secondary_ip_range.value.cidr
    }
  }

  dynamic "log_config" {
    for_each = each.value.flow_logs ? [1] : []
    content {
      aggregation_interval = "INTERVAL_5_SEC"
      flow_sampling        = 0.5
      metadata             = "INCLUDE_ALL_METADATA"
    }
  }
}

# ------------------------------------------------------------------------------------------------
# IAM - GRANT SERVICE ACCOUNTS networkUser ACCESS ON SUBNETS
# ------------------------------------------------------------------------------------------------
resource "google_compute_subnetwork_iam_member" "this" {
  for_each = var.iam_bindings

  project    = var.host_project_id
  region     = google_compute_subnetwork.this[each.value.subnet_name].region
  subnetwork = google_compute_subnetwork.this[each.value.subnet_name].name
  role       = "roles/compute.networkUser"
  member     = "serviceAccount:${each.value.service_account}"
}
