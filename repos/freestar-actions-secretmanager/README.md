# freestar-actions-secretmanager

## Overview
- Utility repo intended to help Freestar tech teams manage secrets in **GCP Secret Manager** through **GitHub Actions** workflows.
- Automates create/update of secrets so app teams can keep infra and CI/CD pipelines in sync without manual console steps.
- Designed to improve security (auditability, least-privilege service accounts) while simplifying day-to-day secret operations.

## What it does
- Provides reusable workflows that:
  - Create a secret if it does not exist, or update/add new versions when it does.
  - Tag secrets with environment and application metadata for easier discovery.
  - Run in CI with protected branches to enforce approvals and history.
- Intended to pair with app repos that deploy to Cloud Run or other GCP services needing Secret Manager values.

## Prerequisites
- A GCP project with Secret Manager enabled.
- A service account scoped to the minimal roles required (e.g., `roles/secretmanager.admin` or `roles/secretmanager.secretVersionManager` depending on your policy).
- Authentication for GitHub Actions:
  - Recommended: Workload Identity Federation/OIDC with a dedicated service account and trust configuration.
  - Alternative: JSON key stored as a GitHub Actions secret (less preferred; rotate frequently).
- GitHub repository secrets/variables for project id, region (if applicable), and the service account credentials method above.

## Security and governance
- Keep permissions narrow: grant the workflow service account only the Secret Manager roles it needs.
- Prefer OIDC-based auth to avoid long‑lived keys.
- Use branch protections and required reviews for workflows that change secrets.
- Enable audit logging in GCP to track secret version writes.
