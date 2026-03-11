# vpc-connector

## Overview

Creates one or more **Serverless VPC Access Connectors**, enabling Cloud Run (and other serverless products) to send traffic to resources inside a VPC network. Supports both **subnet-based** connectors (recommended for Shared VPC) and **network + CIDR-based** connectors. Manages the following resource:

- `google_vpc_access_connector`

> **Shared VPC note:** In a Shared VPC setup the connector is created in the **service project** (where Cloud Run runs) but references a subnet in the **host project** via `subnet_project_id`. The subnet used for the connector must not overlap with any other subnets and must be `/28`.

---

## Usage

### Single connector — subnet-based (Shared VPC)

```hcl
module "vpc_connector" {
  source = "./modules/networking/vpc-connector"

  project_id = "my-service-project"

  connectors = {
    app = {
      name              = "connector-app"
      region            = "us-central1"
      subnet_name       = "connector-subnet"
      subnet_project_id = "my-host-project"
    }
  }
}
```

### Single connector — network + CIDR-based

```hcl
module "vpc_connector" {
  source = "./modules/networking/vpc-connector"

  project_id = "my-project"

  connectors = {
    app = {
      name          = "connector-app"
      region        = "us-central1"
      network_name  = "my-vpc"
      ip_cidr_range = "10.8.0.0/28"
    }
  }
}
```

### Multiple connectors across regions

```hcl
module "vpc_connector" {
  source = "./modules/networking/vpc-connector"

  project_id = "my-service-project"

  connectors = {
    app-us-central1 = {
      name              = "connector-app-usc1"
      region            = "us-central1"
      subnet_name       = "connector-subnet-usc1"
      subnet_project_id = "my-host-project"
      machine_type      = "e2-standard-4"
      min_instances     = 2
      max_instances     = 10
    }
    app-us-east1 = {
      name              = "connector-app-use1"
      region            = "us-east1"
      subnet_name       = "connector-subnet-use1"
      subnet_project_id = "my-host-project"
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
| [google_vpc_access_connector.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/vpc_access_connector) | resource |

---

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `project_id` | The GCP project ID where connectors will be created. For Shared VPC, use the service project. | `string` | — | yes |
| `connectors` | Map of VPC Access Connector configurations keyed by an arbitrary identifier. | `map(object({...}))` | `{}` | no |

### `connectors` object attributes

| Attribute | Description | Type | Default |
|-----------|-------------|------|---------|
| `name` | Connector resource name (max 25 chars). | `string` | required |
| `region` | GCP region. | `string` | required |
| `machine_type` | Machine type (`e2-micro`, `e2-standard-4`, `f1-micro`). | `string` | `"e2-micro"` |
| `min_instances` | Minimum number of connector instances. | `number` | `2` |
| `max_instances` | Maximum number of connector instances. | `number` | `3` |
| `subnet_name` | Name of the subnet to attach (Shared VPC mode). Set to `null` to use network+CIDR mode. | `string` | `null` |
| `subnet_project_id` | Project ID of the host project that owns the subnet. Defaults to `project_id`. | `string` | `null` |
| `network_name` | VPC network name (network+CIDR mode only). | `string` | `null` |
| `ip_cidr_range` | `/28` CIDR range for the connector (network+CIDR mode only). | `string` | `null` |

---

## Outputs

| Name | Description |
|------|-------------|
| `connector_ids` | Map of connector key to VPC Access Connector ID. |
| `connector_self_links` | Map of connector key to self_link. Pass to Cloud Run's `vpc_access.connector` field. |
| `connector_states` | Map of connector key to current connector state. |
