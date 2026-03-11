# ------------------------------------------------------------------------------------------------
# DNS MANAGED ZONES
# ------------------------------------------------------------------------------------------------
resource "google_dns_managed_zone" "this" {
  for_each = var.zones

  project     = var.host_project_id
  name        = each.key
  dns_name    = each.value.dns_name
  description = each.value.description
  visibility  = each.value.visibility

  dynamic "private_visibility_config" {
    for_each = each.value.visibility == "private" ? [1] : []
    content {
      dynamic "networks" {
        for_each = each.value.private_network_self_links
        content {
          network_url = networks.value
        }
      }
    }
  }
}
