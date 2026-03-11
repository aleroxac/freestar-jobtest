# artifact-registry

## Overview

Creates one or more **Artifact Registry repositories** and optionally grants IAM access to them. Designed primarily for **Docker** repositories that store container images for Cloud Run services. Manages the following resources:

- `google_artifact_registry_repository`
- `google_artifact_registry_repository_iam_member`

---

## Usage

### Single Docker repository

```hcl
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id = "my-project"

  repositories = {
    app = {
      location    = "us-central1"
      description = "Container images for the app service"
    }
  }
}
```

### Multiple repositories with IAM access for Cloud Run

```hcl
module "artifact_registry" {
  source = "./modules/artifact-registry"

  project_id = "my-project"

  repositories = {
    app = {
      location    = "us-central1"
      description = "App service images"
      labels      = { env = "prod", team = "backend" }
      iam_members = [
        {
          role   = "roles/artifactregistry.reader"
          member = "serviceAccount:app-sa@my-project.iam.gserviceaccount.com"
        }
      ]
    }
    data = {
      location    = "us-central1"
      description = "Data pipeline images"
      iam_members = [
        {
          role   = "roles/artifactregistry.reader"
          member = "serviceAccount:data-sa@my-project.iam.gserviceaccount.com"
        },
        {
          role   = "roles/artifactregistry.writer"
          member = "serviceAccount:ci-sa@my-project.iam.gserviceaccount.com"
        }
      ]
    }
  }
}
```

### Using the registry URL in a Cloud Run deployment

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  image = "${module.artifact_registry.registry_urls["app"]}/my-image:latest"
}
```

---

## Providers

| Name | Version |
|------|---------|
| [google](https://registry.terraform.io/providers/hashicorp/google/latest/docs) | >= 4.0 |

---

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.3 |

---

## Resources

| Name | Type |
|------|------|
| [google_artifact_registry_repository.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/artifact_registry_repository) | resource |
| [google_artifact_registry_repository_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/artifact_registry_repository_iam_member) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID where repositories will be created. | `string` | — | yes |
| `repositories` | Map of repository configurations keyed by repository ID. The map key is used as the `repository_id`. | `map(object({...}))` | `{}` | no |

### `repositories` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `location` | GCP region for the repository (e.g., `"us-central1"`). | `string` | required |
| `format` | Repository format: `DOCKER`, `NPM`, `MAVEN`, `PYTHON`, etc. | `string` | `"DOCKER"` |
| `description` | Human-readable repository description. | `string` | `""` |
| `labels` | Labels to apply to the repository. | `map(string)` | `{}` |
| `mode` | Repository mode: `STANDARD_REPOSITORY`, `VIRTUAL_REPOSITORY`, or `REMOTE_REPOSITORY`. | `string` | `"STANDARD_REPOSITORY"` |
| `iam_members` | List of IAM bindings (`role`, `member`) to grant on this repository. | `list(object)` | `[]` |

---

## Outputs

| Name | Description |
|------|-------------|
| `repository_ids` | Map of repository key to repository ID. |
| `repository_names` | Map of repository key to fully-qualified repository name. |
| `registry_urls` | Map of repository key to Docker registry base URL (`{location}-docker.pkg.dev/{project}/{id}`). Use as the image prefix in Cloud Run. |
