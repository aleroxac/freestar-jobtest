# subnet

## Overview

Creates one or more **subnets** within an existing VPC network and optionally grants service accounts **`roles/compute.networkUser`** on those subnets. Designed for Shared VPC setups where service project service accounts need access to host project subnets. Manages the following resources:

- `google_compute_subnetwork`
- `google_compute_subnetwork_iam_member`

---

## Usage

### Single subnet

```hcl
module "subnet" {
  source = "./modules/networking/subnet"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  subnets = {
    app = {
      region = "us-central1"
      cidr   = "10.0.0.0/24"
    }
  }
}
```

### Multiple subnets with advanced options and IAM bindings

```hcl
module "subnet" {
  source = "./modules/networking/subnet"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  subnets = {
    app-us-central1 = {
      region                = "us-central1"
      cidr                  = "10.0.0.0/24"
      private_google_access = true
      flow_logs             = true
      secondary_ranges = [
        { name = "pods",     cidr = "10.1.0.0/16" },
        { name = "services", cidr = "10.2.0.0/20" }
      ]
    }
    data-us-central1 = {
      region      = "us-central1"
      cidr        = "10.10.0.0/24"
      description = "Data processing subnet"
    }
    app-us-east1 = {
      region = "us-east1"
      cidr   = "10.20.0.0/24"
    }
  }

  iam_bindings = {
    app-sa-app-subnet = {
      service_account = "app-sa@my-app-project.iam.gserviceaccount.com"
      subnet_name     = "app-us-central1"
    }
    data-sa-data-subnet = {
      service_account = "data-sa@my-data-project.iam.gserviceaccount.com"
      subnet_name     = "data-us-central1"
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
| [google_compute_subnetwork.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork) | resource |
| [google_compute_subnetwork_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_subnetwork_iam_member) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where the subnets reside (the Shared VPC host project). | `string` | — | yes |
| `network_self_link` | Self-link of the VPC network to create the subnets in. | `string` | — | yes |
| `subnets` | Map of subnet configurations keyed by subnet name. The map key is used as the subnet name. | `map(object({...}))` | `{}` | no |
| `iam_bindings` | Map of IAM bindings keyed by an arbitrary identifier. `subnet_name` must match a key in `subnets`. | `map(object({...}))` | `{}` | no |

### `subnets` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `region` | GCP region for the subnet. | `string` | required |
| `cidr` | Primary IP CIDR range. | `string` | required |
| `private_google_access` | Enable Private Google Access. | `bool` | `true` |
| `description` | Subnet description. | `string` | `""` |
| `flow_logs` | Enable VPC flow logs. | `bool` | `false` |
| `secondary_ranges` | List of secondary IP ranges (`name`, `cidr`). | `list(object)` | `[]` |

### `iam_bindings` object attributes

| Attribute | Description | Type |
|-----------|-------------|------|
| `service_account` | Full email of the service account (without `serviceAccount:` prefix). | `string` |
| `subnet_name` | Key of the subnet in `subnets` to grant access to. | `string` |

---

## Outputs

| Name | Description |
|------|-------------|
| `subnets` | Map of subnet name to attributes (`id`, `self_link`, `name`, `region`, `cidr`). |
| `subnet_self_links` | Map of subnet name to self_link. Useful for Cloud Run VPC connector config. |
| `iam_binding_ids` | Map of binding key to IAM member resource ID. |
