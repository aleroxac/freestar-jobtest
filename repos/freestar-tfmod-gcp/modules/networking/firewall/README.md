# firewall

## Overview

Creates one or more **VPC firewall rules** (allow or deny) for ingress or egress traffic. The map key is used directly as the firewall rule name. Manages the following resource:

- `google_compute_firewall`

---

## Usage

### Single allow rule

```hcl
module "firewall" {
  source = "./modules/networking/firewall"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  rules = {
    allow-internal = {
      direction     = "INGRESS"
      source_ranges = ["10.0.0.0/8"]
      allow = [
        { protocol = "tcp", ports = ["0-65535"] },
        { protocol = "udp", ports = ["0-65535"] },
        { protocol = "icmp" }
      ]
    }
  }
}
```

### Multiple rules (allow and deny)

```hcl
module "firewall" {
  source = "./modules/networking/firewall"

  host_project_id   = "my-host-project"
  network_self_link = module.vpc.network_self_link

  rules = {
    allow-ssh-from-iap = {
      description   = "Allow SSH from IAP range"
      direction     = "INGRESS"
      priority      = 1000
      source_ranges = ["35.235.240.0/20"]
      target_tags   = ["ssh-enabled"]
      allow = [{ protocol = "tcp", ports = ["22"] }]
    }

    allow-http-https = {
      description   = "Allow HTTP/HTTPS inbound"
      direction     = "INGRESS"
      source_ranges = ["0.0.0.0/0"]
      target_tags   = ["http-server"]
      allow = [
        { protocol = "tcp", ports = ["80", "443"] }
      ]
    }

    deny-all-egress = {
      description        = "Deny all outbound traffic"
      direction          = "EGRESS"
      priority           = 65534
      destination_ranges = ["0.0.0.0/0"]
      deny = [{ protocol = "all" }]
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
| [google_compute_firewall.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where firewall rules will be created. | `string` | — | yes |
| `network_self_link` | Self-link of the VPC network to apply the rules to. | `string` | — | yes |
| `rules` | Map of firewall rule configurations. The map key is used as the firewall rule name. | `map(object({...}))` | `{}` | no |

### `rules` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `description` | Human-readable rule description. | `string` | `""` |
| `direction` | Traffic direction: `INGRESS` or `EGRESS`. | `string` | `"INGRESS"` |
| `priority` | Rule priority (lower = higher priority). | `number` | `1000` |
| `source_ranges` | Source CIDR ranges (INGRESS only). | `list(string)` | `[]` |
| `destination_ranges` | Destination CIDR ranges (EGRESS only). | `list(string)` | `[]` |
| `source_tags` | Source network tags (INGRESS only). | `list(string)` | `[]` |
| `target_tags` | Target network tags. | `list(string)` | `[]` |
| `allow` | List of allow blocks (`protocol`, `ports`). | `list(object)` | `[]` |
| `deny` | List of deny blocks (`protocol`, `ports`). | `list(object)` | `[]` |

---

## Outputs

| Name | Description |
|------|-------------|
| `rule_ids` | Map of rule name to firewall rule ID. |
| `rule_self_links` | Map of rule name to firewall rule self_link. |
