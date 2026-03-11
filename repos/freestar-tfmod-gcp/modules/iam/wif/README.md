# wif

## Overview

Creates a **Workload Identity Federation** pool and GitHub Actions OIDC provider, then grants specified GitHub repositories the ability to impersonate GCP service accounts — without storing any long-lived credentials. Manages the following resources:

- `google_iam_workload_identity_pool`
- `google_iam_workload_identity_pool_provider`
- `google_service_account_iam_member` (one per repository × service account)

---

## How it works

GitHub Actions generates a short-lived OIDC token per workflow run. GCP verifies this token against the pool provider and, if the repository matches an IAM binding, allows the workflow to impersonate the target service account via short-lived credentials. No JSON keys are stored anywhere.

---

## Usage

```hcl
module "wif" {
  source = "./modules/iam/wif"

  project_id = "my-project"

  pool_id           = "github-pool"
  pool_display_name = "GitHub Actions Pool"

  provider_id           = "github-provider"
  provider_display_name = "GitHub Actions OIDC"

  github_repositories = [
    "my-org/my-app",
    "my-org/my-infra",
  ]

  service_account_emails = [
    "deploy-sa@my-project.iam.gserviceaccount.com",
  ]
}
```

### GitHub Actions workflow step

```yaml
- name: Authenticate to GCP
  uses: google-github-actions/auth@v2
  with:
    workload_identity_provider: ${{ secrets.WIF_PROVIDER }}   # module.wif.provider_name
    service_account: ${{ secrets.GCP_SERVICE_ACCOUNT }}       # SA email
```

Store `module.wif.provider_name` and the service account email as GitHub Actions secrets.

### Combining with the service-account module

```hcl
module "service_account" {
  source = "./modules/iam/service-account"

  project_id = "my-project"

  service_accounts = {
    deploy-sa = {
      display_name = "Deploy Service Account"
      roles = [
        "roles/run.admin",
        "roles/storage.objectAdmin",
      ]
    }
  }
}

module "wif" {
  source = "./modules/iam/wif"

  project_id = "my-project"

  pool_id     = "github-pool"
  provider_id = "github-provider"

  github_repositories    = ["my-org/my-app"]
  service_account_emails = [module.service_account.emails["deploy-sa"]]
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
| [google_iam_workload_identity_pool.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/iam_workload_identity_pool) | resource |
| [google_iam_workload_identity_pool_provider.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/iam_workload_identity_pool_provider) | resource |
| [google_service_account_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/google_service_account_iam) | resource |
| [data.google_project.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/project) | data source |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID. | `string` | — | yes |
| `pool_id` | ID of the Workload Identity Pool. | `string` | — | yes |
| `pool_display_name` | Display name for the pool. | `string` | `""` | no |
| `pool_description` | Description for the pool. | `string` | `""` | no |
| `provider_id` | ID of the Workload Identity Pool Provider. | `string` | — | yes |
| `provider_display_name` | Display name for the provider. | `string` | `""` | no |
| `github_repositories` | GitHub repositories in `"org/repo"` format allowed to authenticate. | `list(string)` | — | yes |
| `service_account_emails` | Service account emails that workflows can impersonate. | `list(string)` | — | yes |

---

## Outputs

| Name | Description |
|------|-------------|
| `pool_name` | Full resource name of the pool. |
| `pool_id` | Workload Identity Pool ID. |
| `provider_name` | Full resource name of the provider. Use as `workload_identity_provider` in `google-github-actions/auth`. |
| `provider_id` | Workload Identity Pool Provider ID. |
