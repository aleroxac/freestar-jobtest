# freestar-tfmod-gcp

## Overview

This repository provides a collection of reusable Terraform modules for provisioning and managing Google Cloud Platform (GCP) resources. It is designed to be consumed as a module library, enabling teams to compose GCP infrastructure in a consistent, maintainable, and standardized way across projects and environments.

## Modules Available

| Module | Path | Description |
|--------|------|-------------|
| **artifact-registry** | `modules/artifact-registry` | Manages GCP Artifact Registry repositories for storing container images and other artifacts |
| **cloud-run** | `modules/cloud-run` | Deploys and configures Cloud Run services for running containerized applications |
| **iam** | `modules/iam` | Manages IAM roles and bindings for GCP service accounts and resources |
| **secret-manager** | `modules/secret-manager` | Creates and manages secrets in GCP Secret Manager |
| **networking/vpc** | `modules/networking/vpc` | Provisions Virtual Private Cloud (VPC) networks |
| **networking/subnet** | `modules/networking/subnet` | Creates and configures VPC subnets |
| **networking/firewall** | `modules/networking/firewall` | Manages VPC firewall rules |
| **networking/router** | `modules/networking/router` | Sets up Cloud Routers for dynamic routing |
| **networking/nat** | `modules/networking/nat` | Configures Cloud NAT for outbound internet access from private instances |
| **networking/dns-zone** | `modules/networking/dns-zone` | Creates Cloud DNS managed zones |
| **networking/dns-record** | `modules/networking/dns-record` | Manages DNS record sets within a managed zone |
| **networking/global-address** | `modules/networking/global-address` | Reserves global IP addresses for load balancers and services |
| **networking/service-networking** | `modules/networking/service-networking` | Configures VPC peering for private service access (e.g., Cloud SQL) |
| **networking/shared-vpc** | `modules/networking/shared-vpc` | Manages Shared VPC host and service project attachments |
| **networking/vpc-connector** | `modules/networking/vpc-connector` | Creates Serverless VPC Access connectors for Cloud Run and Cloud Functions |
