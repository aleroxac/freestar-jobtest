locals {
  # Flatten public-access services for the IAM for_each
  public_services = {
    for k, v in var.services : k => v if v.allow_public_access
  }
}

resource "google_cloud_run_v2_service" "this" {
  for_each = var.services

  project  = var.project_id
  name     = each.key
  location = each.value.region
  labels   = each.value.labels
  ingress  = each.value.allow_public_access ? "INGRESS_TRAFFIC_ALL" : "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  template {
    service_account = each.value.service_account_email != "" ? each.value.service_account_email : null

    scaling {
      min_instance_count = each.value.min_instance_count
      max_instance_count = each.value.max_instance_count
    }

    dynamic "vpc_access" {
      for_each = each.value.vpc_connector_name != "" ? [1] : []
      content {
        connector = "projects/${var.project_id}/locations/${each.value.region}/connectors/${each.value.vpc_connector_name}"
        egress    = each.value.vpc_connector_egress
      }
    }

    dynamic "volumes" {
      for_each = each.value.secret_dotenv != null ? [each.value.secret_dotenv] : []
      content {
        name = "dotenv"
        secret {
          secret = "projects/${var.project_id}/secrets/${volumes.value.secret_name}"
          items {
            version = volumes.value.version
            path    = volumes.value.filename
          }
        }
      }
    }

    containers {
      image = each.value.image

      ports {
        container_port = each.value.container_port
      }

      resources {
        limits = {
          cpu    = each.value.cpu
          memory = each.value.memory
        }
      }

      # Mount secret as dotenv file
      dynamic "volume_mounts" {
        for_each = each.value.secret_dotenv != null ? [each.value.secret_dotenv] : []
        content {
          name       = "dotenv"
          mount_path = volume_mounts.value.mount_path
        }
      }
    }
  }
}

# IAM: allow unauthenticated invocations for public services
resource "google_cloud_run_v2_service_iam_member" "public_invoker" {
  for_each = local.public_services

  project  = var.project_id
  location = each.value.region
  name     = google_cloud_run_v2_service.this[each.key].name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
