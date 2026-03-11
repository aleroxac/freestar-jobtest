# ------------------------------------------------------------------------------------------------
# DNS RECORD SETS
# ------------------------------------------------------------------------------------------------
resource "google_dns_record_set" "this" {
  for_each = var.records

  project      = var.host_project_id
  managed_zone = var.zone_name
  name         = each.value.name
  type         = each.value.type
  ttl          = each.value.ttl
  rrdatas      = each.value.rrdatas
}
