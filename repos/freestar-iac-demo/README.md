# freestar-iac-demo

## Overview
- Terraform example that shows the minimal infrastructure needed to run an application on **Google Cloud Run**.
- Uses opinionated modules shared across the Freestar ecosystem; wiring and defaults are set for a dev environment but can be re-used for other stages.
- Reads shared networking outputs (e.g., VPC connector) from the `freestar-iac-shared` remote state and focuses solely on the app-facing stack.

## Resources
- **Artifact Registry**: Creates a Docker repository for the app image and outputs the base registry URL.
- **Custom IAM Role + Service Account**: Defines least-privilege permissions (Artifact Registry pull + Secret Manager access) and a dedicated runtime identity for the Cloud Run service.
- **Secret Manager**: Stores app configuration (`APP_ENV_CONFIG`) with targeted IAM binding granting access only to the runtime service account.
- **Cloud Run Service**: Public HTTPS service that pulls the image from Artifact Registry, runs with the custom service account, mounts the secret as an env var, and (when available) attaches to the shared VPC connector for private egress.
- **Outputs**: Exposes useful endpoints and identifiers such as the Cloud Run URL, service name, service account email, registry URL, secret ID, and custom role ID for follow-up automation or smoke tests.
