# cloud-run

## Overview

Creates one or more **Cloud Run services** (v2) with optional public access, Secret Manager-backed environment variables, VPC connector attachment, and a custom service account. Manages the following resources:

- `google_cloud_run_v2_service`
- `google_cloud_run_v2_service_iam_member`

---

## Usage

### Single public service

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  project_id = "my-project"

  services = {
    frontend = {
      region              = "us-central1"
      image               = "us-central1-docker.pkg.dev/my-project/my-repo/frontend:latest"
      allow_public_access = true
    }
  }
}
```

### Multiple services — public frontend and private backend

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  project_id = "my-project"

  services = {
    frontend = {
      region              = "us-central1"
      image               = "us-central1-docker.pkg.dev/my-project/my-repo/frontend:latest"
      allow_public_access = true
      min_instance_count  = 1
      max_instance_count  = 10
      env_vars = {
        APP_ENV   = "production"
        LOG_LEVEL = "info"
      }
      labels = { team = "frontend", environment = "production" }
    }

    backend = {
      region = "us-central1"
      image  = "us-central1-docker.pkg.dev/my-project/my-repo/backend:v2.3.0"
      cpu    = "2"
      memory = "1Gi"

      secret_env_vars = [
        { env_var_name = "DB_PASSWORD", secret_name = "backend-db-password", version = "latest" },
        { env_var_name = "API_KEY",     secret_name = "backend-api-key",     version = "3" },
      ]

      vpc_connector_name    = "my-vpc-connector"
      vpc_connector_egress  = "PRIVATE_RANGES_ONLY"
      service_account_email = "backend-sa@my-project.iam.gserviceaccount.com"
      labels = { team = "backend", environment = "production" }
    }
  }
}
```

### Using the URI output

```hcl
output "service_uris" {
  value = module.cloud_run.service_uris
}

# Access a specific service URL
output "frontend_url" {
  value = module.cloud_run.service_uris["frontend"]
}
```

### Using an Artifact Registry image from the artifact-registry module

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  project_id = "my-project"

  services = {
    app = {
      region = "us-central1"
      image  = "${module.artifact_registry.registry_urls["app"]}/my-image:latest"
    }
  }
}
```

---

## Providers

| Name | Version |
|------|---------|
| [google](https://registry.terraform.io/providers/hashicorp/google/latest/docs) | >= 5.0 |

---

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5 |

---

## Resources

| Name | Type |
|------|------|
| [google_cloud_run_v2_service.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_v2_service) | resource |
| [google_cloud_run_v2_service_iam_member.public_invoker](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_v2_service_iam_member) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | GCP project ID where Cloud Run services will be created. | `string` | — | yes |
| `services` | Map of Cloud Run service configurations keyed by service name. | `map(object({...}))` | `{}` | no |

### `services` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `region` | GCP region where the service will be deployed (e.g., `"us-central1"`). | `string` | required |
| `image` | Artifact Registry container image URL (e.g., `REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG`). | `string` | required |
| `allow_public_access` | Whether to allow unauthenticated (public) access. Adds an `allUsers` IAM binding when `true`. | `bool` | `false` |
| `min_instance_count` | Minimum number of container instances. | `number` | `0` |
| `max_instance_count` | Maximum number of container instances. | `number` | `10` |
| `cpu` | CPU limit per container instance (e.g., `"1"`, `"2"`). | `string` | `"1"` |
| `memory` | Memory limit per container instance (e.g., `"512Mi"`, `"1Gi"`). | `string` | `"512Mi"` |
| `container_port` | Port the container listens on. | `number` | `8080` |
| `env_vars` | Map of plain-text environment variables to inject into the container. | `map(string)` | `{}` |
| `secret_env_vars` | List of Secret Manager secrets to expose as environment variables. See sub-attributes below. | `list(object)` | `[]` |
| `vpc_connector_name` | Name of an existing Serverless VPC Access connector. Leave empty to skip VPC attachment. | `string` | `""` |
| `vpc_connector_egress` | Egress setting for the VPC connector: `ALL_TRAFFIC` or `PRIVATE_RANGES_ONLY`. | `string` | `"PRIVATE_RANGES_ONLY"` |
| `service_account_email` | Email of an existing service account to attach. Leave empty to use the default Compute service account. | `string` | `""` |
| `labels` | Labels to apply to the Cloud Run service. | `map(string)` | `{}` |

### `secret_env_vars` object attributes

| Attribute | Description | Type |
|-----------|-------------|------|
| `env_var_name` | Name of the environment variable inside the container. | `string` |
| `secret_name` | Name of the Secret Manager secret (not the full resource path). | `string` |
| `version` | Secret version to use (e.g., `"latest"` or a numeric version like `"3"`). | `string` |

> **Note:** The service account attached to the Cloud Run service must have the `roles/secretmanager.secretAccessor` role on every secret referenced in `secret_env_vars`.

---

## Outputs

| Name | Description |
|------|-------------|
| `service_names` | Map of service key to Cloud Run service name. |
| `service_uris` | Map of service key to the HTTPS URL of each Cloud Run service. |
| `service_ids` | Map of service key to the fully-qualified resource ID of each Cloud Run service. |
| `latest_ready_revisions` | Map of service key to the name of the latest ready revision. |
