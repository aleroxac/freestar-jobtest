# -------------------------------------------------------------------
# Remote state — read shared networking outputs from freestar-iac-shared
# -------------------------------------------------------------------
data "terraform_remote_state" "shared" {
  backend = "gcs"
  config = {
    bucket = var.shared_state_bucket
    prefix = "freestar-iac-shared/dev"
  }
}

locals {
  sa_key     = "${var.env}-${var.app_name}-sa"
  secret_key = "${var.env}-${var.app_name}-env-config"
  repo_key   = "${var.env}-${var.app_name}"
}

# -------------------------------------------------------------------
# Artifact Registry — Docker repository for the app's container images
# -------------------------------------------------------------------
module "artifact_registry" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/artifact-registry?ref=artifact-registry/v1"

  project_id = var.project_id

  repositories = {
    (local.repo_key) = {
      location    = var.region
      format      = "DOCKER"
      description = "Docker images for ${var.app_name} (${var.env})"
      labels = {
        env = var.env
        app = var.app_name
      }
    }
  }
}

# -------------------------------------------------------------------
# Service Account — custom runtime identity for the Cloud Run service.
# The custom role is created and bound via the module's custom_roles input.
# -------------------------------------------------------------------
module "service_account" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/iam/service-account?ref=iam/service-account/v1"

  project_id = var.project_id

  service_accounts = {
    (local.sa_key) = {
      display_name = "${var.env} ${var.app_name} service account"
      description  = "Runtime identity for the ${var.app_name} Cloud Run service (${var.env})."
    }
  }

  custom_roles = {
    "${replace(var.env, "-", "_")}_${replace(var.app_name, "-", "_")}_role" = {
      title       = "${var.env} ${var.app_name} role"
      description = "Runtime permissions for ${var.app_name} in the ${var.env} environment."
      permissions = [
        "artifactregistry.repositories.downloadArtifacts",
        "secretmanager.versions.access",
      ]
      service_account_keys = [local.sa_key]
    }
  }
}

# -------------------------------------------------------------------
# Secret Manager — stores the app's environment configuration.
# The service account is granted secretAccessor via the module's iam_members input.
# -------------------------------------------------------------------
module "secret" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/secret-manager?ref=secret-manager/v1"

  project_id = var.project_id

  secrets = {
    (local.secret_key) = {
      secret_data = var.app_env_config
      labels = {
        env = var.env
        app = var.app_name
      }
      iam_members = [
        {
          role   = "roles/secretmanager.secretAccessor"
          member = module.service_account.members[local.sa_key]
        }
      ]
    }
  }

  depends_on = [module.service_account]
}

# -------------------------------------------------------------------
# Cloud Run Service — publicly accessible, uses the custom SA,
# pulls images from Artifact Registry, and mounts the secret as
# a .env file at /app/.env inside the container.
# -------------------------------------------------------------------
module "cloud_run" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/cloud-run?ref=cloud-run/v1"

  project_id = var.project_id

  services = {
    "${var.env}-${var.app_name}" = {
      region              = var.region
      image               = "${module.artifact_registry.registry_urls[local.repo_key]}/${var.app_name}:${var.image_tag}"
      allow_public_access = true

      min_instance_count = 0
      max_instance_count = 10
      cpu                = "1"
      memory             = "512Mi"
      container_port     = 8080

      service_account_email = module.service_account.emails[local.sa_key]

      # Route only private traffic through the VPC connector; public egress
      # (e.g., external API calls) goes directly to the internet.
      # vpc_connector_name   = data.terraform_remote_state.shared.outputs.vpc_connector_ids != null ? "${var.env}-vpc-connector" : ""
      # vpc_connector_egress = "PRIVATE_RANGES_ONLY"

      secret_dotenv = {
        secret_name = local.secret_key
        mount_path  = "/app"
      }

      labels = {
        env = var.env
        app = var.app_name
      }
    }
  }

  depends_on = [
    module.service_account,
    module.artifact_registry,
    module.secret,
  ]
}
