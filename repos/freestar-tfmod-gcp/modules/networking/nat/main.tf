# ------------------------------------------------------------------------------------------------
# CLOUD NAT
# ------------------------------------------------------------------------------------------------
resource "google_compute_router_nat" "this" {
  for_each = var.nats

  project                            = var.host_project_id
  name                               = each.value.name
  router                             = each.value.router_name
  region                             = each.value.router_region
  nat_ip_allocate_option             = each.value.nat_ip_allocate_option
  source_subnetwork_ip_ranges_to_nat = each.value.source_subnetwork_ip_ranges_to_nat

  log_config {
    enable = each.value.log_config_enable
    filter = each.value.log_config_filter
  }
}
