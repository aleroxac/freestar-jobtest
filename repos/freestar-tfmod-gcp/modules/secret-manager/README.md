# secret-manager

## Overview

Creates one or more **Secret Manager secrets** and seeds each with an **initial secret version**. The initial version is written once at creation time — subsequent Terraform applies will not create new versions or rotate existing ones, even if `secret_data` changes in the configuration. Manages the following resources:

- `google_secret_manager_secret`
- `google_secret_manager_secret_version`

> **Version lifecycle:** `secret_data` is written on the first apply only. To rotate a secret, create a new version manually via the GCP console, `gcloud`, or a separate automation. Terraform will not interfere with versions it did not create.

> **Security:** The `secrets` variable is marked `sensitive = true`. Avoid hardcoding `secret_data` values in `.tfvars` files committed to source control. Prefer passing values from environment variables (`TF_VAR_secrets`), a secrets backend, or a data source.

---

## Usage

### Single secret with automatic replication

```hcl
module "secret_manager" {
  source = "./modules/secret-manager"

  project_id = "my-project"

  secrets = {
    db-password = {
      secret_data = "s3cr3t-p@ssw0rd"
    }
  }
}
```

### Multiple secrets with labels

```hcl
module "secret_manager" {
  source = "./modules/secret-manager"

  project_id = "my-project"

  secrets = {
    db-password = {
      secret_data = var.db_password
      labels      = { env = "prod", team = "backend" }
    }
    api-key = {
      secret_data = var.api_key
      labels      = { env = "prod", team = "backend" }
    }
  }
}
```

### User-managed replication (specific regions)

```hcl
module "secret_manager" {
  source = "./modules/secret-manager"

  project_id = "my-project"

  secrets = {
    db-password = {
      secret_data           = var.db_password
      replication           = "user_managed"
      replication_locations = ["us-central1", "us-east1"]
    }
  }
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
| [google_secret_manager_secret.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret) | resource |
| [google_secret_manager_secret_version.initial](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_version) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID where secrets will be created. | `string` | — | yes |
| `secrets` | Map of secret configurations keyed by secret ID. The map key is used as the `secret_id`. Marked `sensitive`. | `map(object({...}))` | `{}` | no |

### `secrets` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `secret_data` | The secret value to store in the initial version. Written once; ignored on subsequent applies. | `string` | required |
| `labels` | Labels to apply to the secret resource. | `map(string)` | `{}` |
| `replication` | Replication policy: `"automatic"` (GCP-managed) or `"user_managed"` (explicit regions). | `string` | `"automatic"` |
| `replication_locations` | List of GCP regions for replication. Required when `replication = "user_managed"`. | `list(string)` | `[]` |

---

## Outputs

| Name | Description |
|------|-------------|
| `secret_ids` | Map of secret key to Secret Manager `secret_id`. |
| `secret_names` | Map of secret key to fully-qualified secret name (`projects/{project}/secrets/{secret_id}`). |
| `version_names` | Map of secret key to initial version fully-qualified name. Marked `sensitive`. |
