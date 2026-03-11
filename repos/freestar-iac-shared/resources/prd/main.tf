# -------------------------------------------------------------------
# VPC Network
# -------------------------------------------------------------------
module "vpc" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/vpc?ref=networking/vpc/v1"

  host_project_id = var.project_id
  network = {
    name         = "${var.env}-vpc"
    routing_mode = "REGIONAL"
    description  = "Shared VPC network for ${var.env} environment"
  }
}

# -------------------------------------------------------------------
# Shared VPC Host Project
# Enables the project as a Shared VPC host and optionally attaches
# service projects that will consume subnets from this VPC.
# -------------------------------------------------------------------
module "shared_vpc" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/shared-vpc?ref=networking/shared-vpc/v1"

  host_project_id  = var.project_id
  service_projects = var.service_projects
}

# -------------------------------------------------------------------
# Subnets — 2 private + 2 public for prd
# Private subnets have Private Google Access enabled.
# Public subnets are used for resources that need direct internet egress
# (e.g., load balancers, NAT gateway instances).
# -------------------------------------------------------------------
module "subnets" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/subnet?ref=networking/subnet/v1"

  host_project_id   = var.project_id
  network_self_link = module.vpc.network_self_link

  subnets = {
    "${var.env}-private-subnet-1" = {
      region                = var.regions.primary
      cidr                  = var.cidr_blocks.private_subnet_1
      private_google_access = true
      description           = "Private subnet 1 (${var.regions.primary}) for ${var.env}"
    }
    "${var.env}-private-subnet-2" = {
      region                = var.regions.secondary
      cidr                  = var.cidr_blocks.private_subnet_2
      private_google_access = true
      description           = "Private subnet 2 (${var.regions.secondary}) for ${var.env}"
    }
    "${var.env}-public-subnet-1" = {
      region                = var.regions.primary
      cidr                  = var.cidr_blocks.public_subnet_1
      private_google_access = false
      description           = "Public subnet 1 (${var.regions.primary}) for ${var.env}"
    }
    "${var.env}-public-subnet-2" = {
      region                = var.regions.secondary
      cidr                  = var.cidr_blocks.public_subnet_2
      private_google_access = false
      description           = "Public subnet 2 (${var.regions.secondary}) for ${var.env}"
    }
  }
}

# -------------------------------------------------------------------
# Cloud Router — single instance in the primary region, required by Cloud NAT
# -------------------------------------------------------------------
module "router" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/router?ref=networking/router/v1"

  host_project_id   = var.project_id
  network_self_link = module.vpc.network_self_link

  cloud_routers = {
    "${var.env}-router" = {
      name   = "${var.env}-router"
      region = var.regions.primary
    }
  }
}

# -------------------------------------------------------------------
# Cloud NAT — single instance in the primary region to provide
# outbound internet for private subnet workloads
# -------------------------------------------------------------------
module "nat" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/nat?ref=networking/nat/v1"

  host_project_id = var.project_id

  nats = {
    "${var.env}-nat" = {
      name          = "${var.env}-nat"
      router_name   = "${var.env}-router"
      router_region = var.regions.primary
    }
  }

  depends_on = [module.router]
}

# -------------------------------------------------------------------
# PSC Consumer Endpoints
# Creates one internal IP + forwarding rule per managed service
# (Cloud SQL, Memorystore, etc.). No VPC peering or pre-allocated
# IP ranges required — PSC avoids range conflicts entirely.
#
# The service_attachment_uri is provided by the managed service after
# it is created with PSC enabled.
# -------------------------------------------------------------------
# module "psc_endpoints" {
#   source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/service-networking?ref=networking/service-networking/v2"
#
#   project_id = var.project_id
#
#   endpoints = {
#     "${var.env}-cloudsql-psc" = {
#       name                   = "${var.env}-cloudsql-psc"
#       region                 = var.regions.primary
#       network                = module.vpc.network_self_link
#       subnetwork             = module.subnets.subnet_self_links["${var.env}-private-subnet-1"]
#       service_attachment_uri = "projects/SERVICE_PROJECT/regions/REGION/serviceAttachments/ATTACHMENT_NAME"
#     }
#   }
# }

# -------------------------------------------------------------------
# Cloud Run VPC Egress
# When Cloud Run services need to reach PSC endpoints (Cloud SQL,
# Memorystore, etc.), use Direct VPC Egress — the recommended approach
# that assigns VPC IPs directly to Cloud Run instances without needing
# a standalone connector resource.
#
# Configure directly on the Cloud Run service:
#   vpc_access {
#     network_interfaces {
#       network    = "<vpc-self-link>"
#       subnetwork = "<subnet-self-link>"
#     }
#     egress = "PRIVATE_RANGES_ONLY"
#   }
# -------------------------------------------------------------------

# -------------------------------------------------------------------
# Workload Identity Federation
# Allows GitHub Actions workflows to authenticate to GCP without
# storing long-lived service account keys.
# -------------------------------------------------------------------
module "wif" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/iam/wif?ref=iam/wif/v1"

  project_id             = var.project_id
  pool_id                = "${var.env}-github-pool"
  pool_display_name      = "GitHub Actions Pool (${var.env})"
  pool_description       = "Workload Identity Pool for GitHub Actions — ${var.env} environment"
  provider_id            = "${var.env}-github-provider"
  provider_display_name  = "GitHub Actions Provider (${var.env})"
  github_repositories    = var.github_repositories
  service_account_emails = var.wif_service_account_emails
}

# -------------------------------------------------------------------
# DNS Managed Zone
# Hosts the apex DNS zone for freestar.io (production).
# After applying, delegate the NS records to your domain registrar.
# -------------------------------------------------------------------
module "dns_zone" {
  source = "git::https://github.com/freestar/freestar-tfmod-gcp.git//modules/networking/dns-zone?ref=networking/dns-zone/v1"

  host_project_id = var.project_id

  zones = {
    "freestar-${var.env}" = {
      dns_name    = var.dns_zone_name
      description = "Public DNS zone for ${var.env} environment (apex domain)"
      visibility  = "public"
    }
  }
}
