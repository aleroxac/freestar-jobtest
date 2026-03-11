# ------------------------------------------------------------------------------------------------
# CLOUD ROUTER
# ------------------------------------------------------------------------------------------------
resource "google_compute_router" "this" {
  for_each = var.cloud_routers

  project = var.host_project_id
  network = var.network_self_link
  name    = each.value.name
  region  = each.value.region

  bgp {
    asn = each.value.asn
  }
}
