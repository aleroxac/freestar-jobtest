# freestar-demo

## Overview
- TypeScript demo app that serves as a starter model for new Freestar services.
- Pairs with the `freestar-iac-demo` Terraform stack to deploy on Google Cloud Run.
- Designed for copy-and-ship: clone, tweak code/config, and push to ship via CI/CD.

## Features
- **TypeScript app scaffold**: sensible defaults (lint, format, scripts) to jump-start development.
- **GitHub Actions CI/CD**: build, test, containerize, and deploy to Cloud Run with minimal edits.
- **12-factor friendly**: configuration via env vars/Secret Manager; ready for continuous delivery.

## Getting Started
1) Clone: `git clone <this-repo> && cd freestar-demo`.
2) Install deps: `npm install` (or `pnpm install` if preferred).
3) Local run: `npm run dev` then hit `http://localhost:8080`.
4) Update app code and env vars to fit your service.
5) Set required GitHub secrets for CI/CD (see below) and push to trigger the pipeline.

## CI/CD (GitHub Actions)
- Workflow builds the container image, pushes to Artifact Registry, and deploys to Cloud Run.
- Required secrets (repository settings → Secrets and variables → Actions):
  - `GCP_PROJECT_ID`: target project id.
  - `GCP_REGION`: Cloud Run region (e.g., `us-central1`).
  - `GCP_SA_KEY`: JSON key for the deployer service account (least privilege).
  - `IMAGE_REPO`: Artifact Registry repo path (e.g., `us-central1-docker.pkg.dev/<project>/<repo>/<app>`).
- Optional vars: `APP_ENV_CONFIG` or other env-specific values consumed by the app.

## Directory Structure (typical)
- `src/` — TypeScript source.
- `package.json` — scripts and tooling.
- `.github/workflows/` — CI/CD pipeline definitions.
- `Dockerfile` — container build for Cloud Run.

## Deploy Flow
- Push to main → GitHub Actions builds/tests → pushes image → deploys to Cloud Run using provided vars/secrets.
- Outputs from the `freestar-iac-demo` stack (registry URL, service name, secret ids) map directly into the workflow inputs, keeping app and infra aligned.
