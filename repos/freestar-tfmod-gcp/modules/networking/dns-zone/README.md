# dns-zone

## Overview

Creates one or more **Cloud DNS managed zones** (private or public). Record management is handled by the dedicated [dns-record](../dns-record) submodule. Manages the following resource:

- `google_dns_managed_zone`

---

## Usage

### Single private zone

```hcl
module "dns_zone" {
  source = "./modules/networking/dns-zone"

  host_project_id = "my-host-project"

  zones = {
    internal = {
      dns_name                   = "internal."
      description                = "Private zone for internal services"
      private_network_self_links = [module.vpc.network_self_link]
    }
  }
}
```

### Multiple zones

```hcl
module "dns_zone" {
  source = "./modules/networking/dns-zone"

  host_project_id = "my-host-project"

  zones = {
    internal = {
      dns_name                   = "svc.internal."
      private_network_self_links = [module.vpc.network_self_link]
    }
    public = {
      dns_name    = "example.com."
      visibility  = "public"
      description = "Public zone for example.com"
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
| [google_dns_managed_zone.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_managed_zone) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where DNS managed zones will be created. | `string` | — | yes |
| `zones` | Map of DNS managed zone configurations keyed by zone name. The map key is used as the zone resource name. | `map(object({...}))` | `{}` | no |

### `zones` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `dns_name` | DNS name of the zone, must end with a period (e.g., `"internal."`). | `string` | required |
| `description` | Human-readable zone description. | `string` | `""` |
| `visibility` | Zone visibility: `"private"` or `"public"`. | `string` | `"private"` |
| `private_network_self_links` | VPC network self_links that can resolve this zone. Required when `visibility = "private"`. | `list(string)` | `[]` |

---

## Outputs

| Name | Description |
|------|-------------|
| `zone_names` | Map of zone key to zone name. Pass to `dns-record` module via `zone_name`. |
| `zone_ids` | Map of zone key to zone ID. |
| `name_servers` | Map of zone key to authoritative name server list. Relevant for public zones needing NS delegation. |
