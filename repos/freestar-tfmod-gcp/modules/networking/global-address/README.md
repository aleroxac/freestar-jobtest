# global-address

## Overview

Reserves one or more **global IP addresses or IP ranges**. The user decides how each address is configured — as a single external IP, a single internal IP, or an internal range for Private Service Access. Manages the following resource:

- `google_compute_global_address`

---

## Usage

### Single external IP

```hcl
module "global_address" {
  source = "./modules/networking/global-address"

  project_id = "my-project"

  addresses = {
    lb-ip = {
      name = "my-lb-ip"
    }
  }
}
```

### Internal IP range for Private Service Access (PSA)

```hcl
module "global_address" {
  source = "./modules/networking/global-address"

  project_id = "my-host-project"

  addresses = {
    cloudsql = {
      name          = "psa-cloudsql"
      address_type  = "INTERNAL"
      purpose       = "VPC_PEERING"
      prefix_length = 20
      network       = module.vpc.network_self_link
    }
  }
}
```

### Multiple addresses — mixed use

```hcl
module "global_address" {
  source = "./modules/networking/global-address"

  project_id = "my-project"

  addresses = {
    lb-ip = {
      name         = "lb-external-ip"
      address_type = "EXTERNAL"
    }
    cloudsql-range = {
      name          = "psa-cloudsql"
      address_type  = "INTERNAL"
      purpose       = "VPC_PEERING"
      prefix_length = 20
      network       = module.vpc.network_self_link
      address       = "10.100.0.0"
    }
    memorystore-range = {
      name          = "psa-memorystore"
      address_type  = "INTERNAL"
      purpose       = "VPC_PEERING"
      prefix_length = 24
      network       = module.vpc.network_self_link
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
| [google_compute_global_address.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_global_address) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID where global addresses will be created. | `string` | — | yes |
| `addresses` | Map of global address configurations keyed by an arbitrary identifier. | `map(object({...}))` | `{}` | no |

### `addresses` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `name` | Resource name for the global address. | `string` | required |
| `address_type` | `EXTERNAL` for public IPs, `INTERNAL` for private IPs and PSA ranges. | `string` | `"EXTERNAL"` |
| `purpose` | Address purpose: `VPC_PEERING` (PSA range), `SHARED_LOADBALANCER_VIP`, `IPSEC_INTERCONNECT`, or `null` (standard IP). | `string` | `null` |
| `prefix_length` | Prefix length for IP ranges (e.g., `20` for `/20`). Only used when allocating a range. | `number` | `null` |
| `network` | Self-link of the VPC network. Required when `address_type = "INTERNAL"` and `purpose` is set. | `string` | `null` |
| `address` | Explicit IP address or start of the range. If omitted, GCP assigns one automatically. | `string` | `null` |

---

## Outputs

| Name | Description |
|------|-------------|
| `names` | Map of address key to global address name. Pass to `service-networking` via `reserved_peering_ranges`. |
| `addresses` | Map of address key to the allocated IP address. |
| `self_links` | Map of address key to global address self_link. |
