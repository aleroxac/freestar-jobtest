# shared-vpc

## Overview

Enables a GCP project as a **Shared VPC host** and optionally attaches one or more **service projects** to it. Manages the following resources:

- `google_compute_shared_vpc_host_project`
- `google_compute_shared_vpc_service_project`

---

## Usage

### Single service project

```hcl
module "shared_vpc" {
  source = "./modules/networking/shared-vpc"

  host_project_id = "my-host-project"

  service_projects = {
    app = { project_id = "my-app-project" }
  }
}
```

### Multiple service projects

```hcl
module "shared_vpc" {
  source = "./modules/networking/shared-vpc"

  host_project_id = "my-host-project"

  service_projects = {
    app     = { project_id = "my-app-project" }
    data    = { project_id = "my-data-project" }
    tooling = { project_id = "my-tooling-project" }
  }
}
```

### Host project only (no service projects)

```hcl
module "shared_vpc" {
  source = "./modules/networking/shared-vpc"

  host_project_id  = "my-host-project"
  service_projects = {}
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
| [google_compute_shared_vpc_host_project.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_shared_vpc_host_project) | resource |
| [google_compute_shared_vpc_service_project.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_shared_vpc_service_project) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID to enable as the Shared VPC host project. | `string` | — | yes |
| `service_projects` | Map of service project configurations to attach to the Shared VPC host. Key is an arbitrary identifier. | `map(object({ project_id = string }))` | `{}` | no |

---

## Outputs

| Name | Description |
|------|-------------|
| `host_project_id` | The project ID of the Shared VPC host project. |
| `service_project_ids` | Map of key to service project ID attached to the Shared VPC. |
