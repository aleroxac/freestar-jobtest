# ------------------------------------------------------------------------------------------------
# SHARED VPC - HOST PROJECT
# ------------------------------------------------------------------------------------------------
resource "google_compute_shared_vpc_host_project" "this" {
  project = var.host_project_id
}

# ------------------------------------------------------------------------------------------------
# SHARED VPC - SERVICE PROJECTS
# ------------------------------------------------------------------------------------------------
resource "google_compute_shared_vpc_service_project" "this" {
  for_each = var.service_projects

  host_project    = google_compute_shared_vpc_host_project.this.project
  service_project = each.value.project_id
}
