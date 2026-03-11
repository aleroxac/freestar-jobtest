# service-networking

## Overview

Establishes a **VPC peering connection with Google-managed services** (`servicenetworking.googleapis.com`), enabling private IP access to Cloud SQL, Memorystore, and other Google-managed services. Requires IP range names reserved by the [global-address](../global-address) submodule with `purpose = "VPC_PEERING"`. Manages the following resource:

- `google_service_networking_connection`

> **Prerequisite:** The `servicenetworking.googleapis.com` API must be enabled on the host project before applying this module.

---

## Usage

### Connect using ranges from global-address module

```hcl
module "service_networking" {
  source = "./modules/networking/service-networking"

  network_self_link       = module.vpc.network_self_link
  reserved_peering_ranges = values(module.global_address.names)
}
```

### Connect using hardcoded range names

```hcl
module "service_networking" {
  source = "./modules/networking/service-networking"

  network_self_link       = module.vpc.network_self_link
  reserved_peering_ranges = ["google-managed-services", "psa-cloudsql"]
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
| [google_service_networking_connection.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_networking_connection) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `network_self_link` | Self-link of the VPC network to establish the private service connection on. | `string` | — | yes |
| `reserved_peering_ranges` | List of reserved IP range names to allocate for the VPC peering. Use `values(module.global_address.names)`. | `list(string)` | — | yes |

---

## Outputs

| Name | Description |
|------|-------------|
| `peering_name` | The name of the VPC peering connection established with Google services. |
