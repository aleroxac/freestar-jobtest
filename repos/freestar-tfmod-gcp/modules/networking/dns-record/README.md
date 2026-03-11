# dns-record

## Overview

Creates one or more **DNS record sets** inside an existing managed zone. The zone can be created by the [dns-zone](../dns-zone) submodule or exist independently. Manages the following resource:

- `google_dns_record_set`

---

## Usage

### Single record

```hcl
module "dns_record" {
  source = "./modules/networking/dns-record"

  host_project_id = "my-host-project"
  zone_name       = module.dns_zone.zone_names["internal"]

  records = {
    db = {
      name    = "db.internal."
      type    = "A"
      rrdatas = ["10.100.0.3"]
    }
  }
}
```

### Multiple records of different types

```hcl
module "dns_record" {
  source = "./modules/networking/dns-record"

  host_project_id = "my-host-project"
  zone_name       = "my-existing-zone"

  records = {
    db = {
      name    = "db.svc.internal."
      type    = "A"
      ttl     = 300
      rrdatas = ["10.100.0.3"]
    }
    cache = {
      name    = "cache.svc.internal."
      type    = "A"
      rrdatas = ["10.101.0.4"]
    }
    mail = {
      name    = "example.com."
      type    = "MX"
      ttl     = 3600
      rrdatas = ["10 mail.example.com."]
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
| [google_dns_record_set.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The GCP project ID where DNS records will be created. | `string` | — | yes |
| `zone_name` | Name of the existing DNS managed zone to create records in. | `string` | — | yes |
| `records` | Map of DNS record set configurations keyed by an arbitrary identifier. | `map(object({...}))` | `{}` | no |

### `records` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `name` | Fully-qualified record name, must end with a period (e.g., `"db.internal."`). | `string` | required |
| `type` | DNS record type (`A`, `CNAME`, `MX`, `TXT`, etc.). | `string` | required |
| `ttl` | Time-to-live in seconds. | `number` | `300` |
| `rrdatas` | List of record data strings. | `list(string)` | required |

---

## Outputs

| Name | Description |
|------|-------------|
| `record_ids` | Map of record key to DNS record set ID. |
