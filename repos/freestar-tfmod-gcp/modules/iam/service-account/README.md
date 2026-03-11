# service-account

## Overview

Creates one or more **service accounts** and grants them **project-level IAM roles**. Designed as the runtime identity for Cloud Run services — the created service account is what Cloud Run runs as when accessing Secret Manager, Cloud SQL, GCS, and other Google-managed services. Manages the following resources:

- `google_service_account`
- `google_project_iam_member`

---

## Usage

### Single service account with roles

```hcl
module "service_account" {
  source = "./modules/iam/service-account"

  project_id = "my-project"

  service_accounts = {
    app-sa = {
      display_name = "App Service Account"
      description  = "Runtime identity for the app Cloud Run service"
      roles = [
        "roles/secretmanager.secretAccessor",
        "roles/cloudsql.client",
        "roles/storage.objectViewer",
      ]
    }
  }
}
```

### Multiple service accounts

```hcl
module "service_account" {
  source = "./modules/iam/service-account"

  project_id = "my-project"

  service_accounts = {
    app-sa = {
      display_name = "App Service Account"
      roles = [
        "roles/secretmanager.secretAccessor",
        "roles/cloudsql.client",
      ]
    }
    worker-sa = {
      display_name = "Worker Service Account"
      roles = [
        "roles/storage.objectAdmin",
        "roles/pubsub.subscriber",
      ]
    }
  }
}
```

### Using the output to configure Cloud Run

```hcl
module "cloud_run" {
  source = "./modules/cloud-run"

  service_account_email = module.service_account.emails["app-sa"]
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
| [google_service_account.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account) | resource |
| [google_project_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_project_iam_member) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID where service accounts will be created and IAM bindings applied. | `string` | — | yes |
| `service_accounts` | Map of service account configurations keyed by `account_id`. The map key is used as the `account_id`. | `map(object({...}))` | `{}` | no |

### `service_accounts` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `display_name` | Human-readable name shown in the GCP console. | `string` | `""` |
| `description` | Description of the service account's purpose. | `string` | `""` |
| `roles` | List of IAM roles to grant at the project level (e.g., `"roles/secretmanager.secretAccessor"`). | `list(string)` | `[]` |

---

## Outputs

| Name | Description |
|------|-------------|
| `emails` | Map of service account key to email address. Pass to Cloud Run's `service_account_email`. |
| `names` | Map of service account key to fully-qualified name. |
| `members` | Map of service account key to IAM member string (`serviceAccount:{email}`). Ready to use in any IAM binding. |
