# ------------------------------------------------------------------------------------------------
# VPC NETWORK
# ------------------------------------------------------------------------------------------------
resource "google_compute_network" "this" {
  project                 = var.host_project_id
  name                    = var.network.name
  auto_create_subnetworks = false
  routing_mode            = var.network.routing_mode
  description             = var.network.description

  lifecycle {
    precondition {
      condition     = contains(["REGIONAL", "GLOBAL"], var.network.routing_mode)
      error_message = "network.routing_mode must be either REGIONAL or GLOBAL."
    }
  }
}
