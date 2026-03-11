# ------------------------------------------------------------------------------------------------
# GLOBAL ADDRESS
# ------------------------------------------------------------------------------------------------
resource "google_compute_global_address" "this" {
  for_each = var.addresses

  project       = var.project_id
  name          = each.value.name
  address_type  = each.value.address_type
  purpose       = each.value.purpose
  prefix_length = each.value.prefix_length
  network       = each.value.network
  address       = each.value.address
}
