# router

## Overview

Creates one or more **Cloud Routers** attached to a VPC network. NAT configuration is handled by the dedicated [nat](../nat) submodule. Manages the following resource:

- `google_compute_router`

---

## Usage

### Single router

```hcl
module "router" {
  source = "./modules/networking/router"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  cloud_routers = {
    us-central1 = {
      name   = "router-us-central1"
      region = "us-central1"
    }
  }
}
```

### Multiple routers across regions

```hcl
module "router" {
  source = "./modules/networking/router"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  cloud_routers = {
    us-central1 = {
      name   = "router-us-central1"
      region = "us-central1"
      asn    = 64514
    }
    us-east1 = {
      name   = "router-us-east1"
      region = "us-east1"
      asn    = 64515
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
| [google_compute_router.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where Cloud Routers will be created. | `string` | — | yes |
| `network_self_link` | Self-link of the VPC network to attach the Cloud Routers to. | `string` | — | yes |
| `cloud_routers` | Map of Cloud Router configurations keyed by an arbitrary identifier. | `map(object({...}))` | `{}` | no |

### `cloud_routers` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `name` | Cloud Router resource name. | `string` | required |
| `region` | GCP region. | `string` | required |
| `asn` | BGP autonomous system number. | `number` | `64514` |

---

## Outputs

| Name | Description |
|------|-------------|
| `router_names` | Map of router key to Cloud Router name. |
| `router_self_links` | Map of router key to Cloud Router self_link. |
