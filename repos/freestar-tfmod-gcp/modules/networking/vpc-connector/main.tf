# ------------------------------------------------------------------------------------------------
# SERVERLESS VPC ACCESS CONNECTOR
# ------------------------------------------------------------------------------------------------
resource "google_vpc_access_connector" "this" {
  for_each = var.connectors

  project       = var.project_id
  name          = each.value.name
  region        = each.value.region
  machine_type  = each.value.machine_type
  min_instances = each.value.min_instances
  max_instances = each.value.max_instances

  # Subnet-based (recommended for Shared VPC)
  dynamic "subnet" {
    for_each = each.value.subnet_name != null ? [1] : []
    content {
      name       = each.value.subnet_name
      project_id = coalesce(each.value.subnet_project_id, var.project_id)
    }
  }

  # Network + CIDR-based (used when not on a Shared VPC subnet)
  network       = each.value.subnet_name == null ? each.value.network_name : null
  ip_cidr_range = each.value.subnet_name == null ? each.value.ip_cidr_range : null
}
