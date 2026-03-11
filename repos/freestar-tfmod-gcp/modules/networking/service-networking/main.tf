# ------------------------------------------------------------------------------------------------
# PRIVATE SERVICE CONNECT (PSC) — CONSUMER ENDPOINT
# ------------------------------------------------------------------------------------------------
# Creates one internal IP address and one forwarding rule per entry in var.endpoints.
# Each forwarding rule targets a PSC service attachment published by a Google-managed service
# (e.g., Cloud SQL, Memorystore). No VPC peering or pre-allocated IP ranges are required.
# ------------------------------------------------------------------------------------------------

resource "google_compute_address" "this" {
  for_each = var.endpoints

  project      = var.project_id
  name         = "${each.value.name}-addr"
  region       = each.value.region
  subnetwork   = each.value.subnetwork
  address_type = "INTERNAL"
}

resource "google_compute_forwarding_rule" "this" {
  for_each = var.endpoints

  project                 = var.project_id
  name                    = each.value.name
  region                  = each.value.region
  network                 = each.value.network
  ip_address              = google_compute_address.this[each.key].self_link
  target                  = each.value.service_attachment_uri
  load_balancing_scheme   = ""
  allow_psc_global_access = coalesce(each.value.allow_global_access, false)
}
