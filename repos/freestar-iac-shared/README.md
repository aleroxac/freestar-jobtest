# freestar-iac-shared

Terraform configurations for shared GCP infrastructure resources at Freestar.

This repository provisions the foundational networking layer consumed by all application workloads. It is intentionally kept separate from application-level infrastructure to enforce a clear separation of concerns and allow the platform team to manage networking independently.

Reusable modules are sourced from [freestar-tfmod-gcp](../freestar-tfmod-gcp).

---

## Repository structure

```
.
└── resources/
    ├── dev/        # Development environment infrastructure
    │   ├── terraform.tf       # Terraform + provider + backend config
    │   ├── variables.tf       # Input variable declarations
    │   ├── main.tf            # Module calls
    │   ├── outputs.tf         # Exported values
    │   └── terraform.tfvars   # Variable values (non-sensitive)
    └── prd/        # Production environment infrastructure
        ├── terraform.tf
        ├── variables.tf
        ├── main.tf
        ├── outputs.tf
        └── terraform.tfvars
```

---

## Resources provisioned

Each environment (`dev` / `prd`) provisions the following resources:

| Resource | Module | Description |
|---|---|---|
| VPC Network | `networking/vpc` | The VPC that hosts all subnets for the environment |
| Shared VPC Host | `networking/shared-vpc` | Enables the project as a GCP Shared VPC host, allowing service projects to consume its subnets |
| Private Subnet 1 | `networking/subnet` | Private subnet in the primary region, Private Google Access enabled |
| Private Subnet 2 | `networking/subnet` | Private subnet in the secondary region, Private Google Access enabled |
| Public Subnet 1 | `networking/subnet` | Public subnet in the primary region |
| Public Subnet 2 | `networking/subnet` | Public subnet in the secondary region |
| Cloud Router (x2) | `networking/router` | One router per region, required by Cloud NAT |
| Cloud NAT (x2) | `networking/nat` | One NAT gateway per region for private-subnet outbound traffic |
| Reserved IP Range | `networking/global-address` | Internal IP range reserved for VPC peering with Google services |
| Service Networking | `networking/service-networking` | Private services connection used by Cloud Run, Cloud SQL, Memorystore |
| VPC Connector | `networking/vpc-connector` | Serverless VPC Access Connector that lets Cloud Run reach VPC resources |
| Workload Identity Federation | `iam/wif` | Keyless authentication for GitHub Actions workflows |
| DNS Zone | `networking/dns-zone` | `dev.freestar.io` (dev) / `freestar.io` (prd) |

### CIDR allocation

| Subnet | Dev | Prd |
|---|---|---|
| Private subnet 1 (primary region) | `10.10.0.0/24` | `10.20.0.0/24` |
| Private subnet 2 (secondary region) | `10.10.1.0/24` | `10.20.1.0/24` |
| Public subnet 1 (primary region) | `10.10.2.0/24` | `10.20.2.0/24` |
| Public subnet 2 (secondary region) | `10.10.3.0/24` | `10.20.3.0/24` |
| VPC Connector | `10.10.4.0/28` | `10.20.4.0/28` |
| Private service peering | `10.10.16.0/20` | `10.20.16.0/20` |

---

## Prerequisites

- Terraform >= 1.5.0
- A GCS bucket for remote state (update `bucket` in `terraform.tf` for each environment)
- A GCP project per environment with billing enabled
- The following APIs enabled on each host project:
  - `compute.googleapis.com`
  - `servicenetworking.googleapis.com`
  - `vpcaccess.googleapis.com`
  - `dns.googleapis.com`
  - `iam.googleapis.com`
  - `iamcredentials.googleapis.com`
- A GCP service account (or user) with at least the following roles on the host project:
  - `roles/compute.networkAdmin`
  - `roles/compute.securityAdmin`
  - `roles/dns.admin`
  - `roles/iam.workloadIdentityPoolAdmin`
  - `roles/servicenetworking.networksAdmin`
  - `roles/vpcaccess.admin`

---

## Usage

### 1. Configure variable values

Edit `resources/<env>/terraform.tfvars` and fill in the required values:

```hcl
project_id = "your-gcp-project-id"

# Attach GCP service projects that will use the Shared VPC
service_projects = {
  app = { project_id = "your-service-project-id" }
}

# GitHub repos and service accounts for Workload Identity Federation
github_repositories    = ["your-org/your-repo"]
wif_service_account_emails = ["deployer@your-gcp-project-id.iam.gserviceaccount.com"]
```

### 2. Initialize

```bash
cd resources/dev   # or resources/prd
terraform init
```

### 3. Plan

```bash
terraform plan
```

### 4. Apply

```bash
terraform apply
```

### 5. Configure DNS delegation (prd only)

After applying the `prd` environment, retrieve the authoritative name servers for `freestar.io`:

```bash
terraform output dns_name_servers
```

Update your domain registrar to delegate `freestar.io` to those name servers.

---

## Workload Identity Federation — GitHub Actions

After applying, configure your GitHub Actions workflows to authenticate without service account keys:

```yaml
- uses: google-github-actions/auth@v2
  with:
    workload_identity_provider: ${{ secrets.WIF_PROVIDER }}   # from output: wif_provider_name
    service_account: ${{ secrets.GCP_SERVICE_ACCOUNT }}
```

Set `WIF_PROVIDER` to the value of the `wif_provider_name` Terraform output.

---

## State management

Remote state is stored in GCS:

| Environment | State path |
|---|---|
| dev | `gs://<bucket>/freestar-iac-shared/dev/` |
| prd | `gs://<bucket>/freestar-iac-shared/prd/` |

State files are environment-isolated. Changes to `dev` never affect `prd` state.
