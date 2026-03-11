# vpc

## Overview

Creates a single **VPC network** in a GCP project. Subnet management is handled by the dedicated [subnet](../subnet) submodule. Manages the following resource:

- `google_compute_network`

---

## Usage

### Basic VPC

```hcl
module "vpc" {
  source = "./modules/networking/vpc"

  host_project_id = "my-host-project"

  network = {
    name = "my-vpc"
  }
}
```

### VPC with all options

```hcl
module "vpc" {
  source = "./modules/networking/vpc"

  host_project_id = "my-host-project"

  network = {
    name         = "my-vpc"
    routing_mode = "GLOBAL"
    description  = "Production VPC"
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
| [google_compute_network.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_network) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID that hosts the VPC network. | `string` | — | yes |
| `network` | VPC network configuration. | `object({ name = string, routing_mode = optional(string, "REGIONAL"), description = optional(string, "") })` | — | yes |

---

## Outputs

| Name | Description |
|------|-------------|
| `network_id` | The ID of the VPC network. |
| `network_name` | The name of the VPC network. |
| `network_self_link` | The self_link of the VPC network. |
