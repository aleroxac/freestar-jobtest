# nat

## Overview

Creates one or more **Cloud NAT** configurations attached to existing Cloud Routers. Router name and region are passed directly, keeping this module decoupled from the [router](../router) submodule. Manages the following resource:

- `google_compute_router_nat`

---

## Usage

### Single NAT

```hcl
module "nat" {
  source = "./modules/networking/nat"

  host_project_id = "my-host-project"

  nats = {
    nat-us-central1 = {
      name          = "nat-us-central1"
      router_name   = module.router.router_names["us-central1"]
      router_region = "us-central1"
    }
  }
}
```

### Multiple NATs across regions

```hcl
module "nat" {
  source = "./modules/networking/nat"

  host_project_id = "my-host-project"

  nats = {
    nat-us-central1 = {
      name                               = "nat-us-central1"
      router_name                        = module.router.router_names["us-central1"]
      router_region                      = "us-central1"
      nat_ip_allocate_option             = "AUTO_ONLY"
      source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
      log_config_enable                  = true
      log_config_filter                  = "ERRORS_ONLY"
    }
    nat-us-east1 = {
      name          = "nat-us-east1"
      router_name   = module.router.router_names["us-east1"]
      router_region = "us-east1"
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
| [google_compute_router_nat.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_router_nat) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where Cloud NATs will be created. | `string` | — | yes |
| `nats` | Map of Cloud NAT configurations keyed by an arbitrary identifier. | `map(object({...}))` | `{}` | no |

### `nats` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `name` | Cloud NAT resource name. | `string` | required |
| `router_name` | Name of the Cloud Router to attach this NAT to. | `string` | required |
| `router_region` | Region of the Cloud Router. | `string` | required |
| `nat_ip_allocate_option` | NAT IP allocation mode. | `string` | `"AUTO_ONLY"` |
| `source_subnetwork_ip_ranges_to_nat` | Subnetwork IP ranges to NAT. | `string` | `"ALL_SUBNETWORKS_ALL_IP_RANGES"` |
| `log_config_enable` | Enable NAT logging. | `bool` | `true` |
| `log_config_filter` | NAT log filter (`ERRORS_ONLY`, `TRANSLATIONS_ONLY`, `ALL`). | `string` | `"ERRORS_ONLY"` |

---

## Outputs

| Name | Description |
|------|-------------|
| `nat_names` | Map of NAT key to Cloud NAT name. |
