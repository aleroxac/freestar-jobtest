# freestar-jobtest
Freestar Tech Assessment.

## Table of Contents
1. [Overview](#overview)
2. [Diagrams](#diagrams)
3. [Assumptions & Tradeoffs](#assumptions-tradeoffs)
4. [Conclusion](#conclusion)

## Overview
This project has the goal to show an implementation of infrastructure and pipelines in order to provide a self-service experience for the developer to deploy apps to GCP Cloud Run.

## Diagrams
### New App flow
``` mermaid
sequenceDiagram
    participant Dev as Developer
    participant Ops as DevOps
    
    Note over Dev, Ops: Infrastructure Phase
    Dev->>Dev: Clone freestar-iac-demo as freestar-iac-amp
    Dev->>Ops: Open PR with all required resources
    Ops->>Ops: Review and approve PR
    Ops->>Ops: Create required infra resources
    
    Note over Dev, Ops: Secret Manager Setup
    Dev->>Dev: Run freestar-actions-secretmanager pipeline
    Dev->>Ops: Request TL approval (PRD deploys only)
    
    Note over Dev, Ops: Development and CI/CD Phase
    Dev->>Dev: Clone freestar-demo as freestar-amp
    Dev->>Dev: Open PR with new code
    Dev->>Ops: GitHub Actions CI workflow triggered
    Ops->>Ops: Review and approve PR
    Dev->>Dev: Merge PR into dev branch
    Dev->>Ops: GitHub Actions CI and CD workflows triggered
```

### Infrastructure
``` mermaid
mindmap
  root((Infrastructure))
    Networking
      shared-vpc
      public-vpc-dev-prd
      private-vpc-dev-prd
      nat-router-ip-nat
      service-networking
      vpc-connector
    SecretManager
      secret
    ArtifactRegistry
      repository
    IAM
      role
      service-account
      workload-identity-pool
      workload-identity-provider
    CloudRun
      cloud-run-service
```

### Pipelines
``` mermaid
graph TD
    %% Base Infrastructure Layer
    subgraph Infrastructure_Layer
        TFMod[freestar-tfmod-gcp]
        IACShared[freestar-iac-shared]
        IACDemo[freestar-iac-demo]
    end

    %% Security & Application Layer
    subgraph Security_Layer
        SM[freestar-actions-secretmanager]
    end

    subgraph Application_Layer
        Docker[freestar-dockerfiles]
        AppDemo[freestar-demo]
    end

    %% Dependencies
    TFMod -->|Used by| IACShared
    IACShared -->|Provisions for| IACDemo
    
    SM -->|Configures secrets for| IACDemo
    SM -->|Injects into| AppDemo
    
    Docker -->|Builds artifacts for| AppDemo
    IACDemo -->|Deploys| AppDemo

    %% Stylized representation
    classDef infra fill:#e1f5fe,stroke:#01579b,stroke-width:2px;
    classDef app fill:#fff3e0,stroke:#e65100,stroke-width:2px;
    classDef sec fill:#fce4ec,stroke:#880e4f,stroke-width:2px;
    
    class TFMod,IACShared,IACDemo infra;
    class AppDemo,Docker app;
    class SM sec;
```

## Assumptions & Trade-offs
- Scope: Intentionally excludes full validation suites and automated tests for scripts, IaC, and CI/CD; focus is on demonstrating workflow shape over production-hardening.
- Architecture: Example app is stateless and does not rely on external data-plane dependencies (DB, cache, queue, etc.), keeping infra minimal and Cloud Run-friendly.
- Secrets: Managed via Secret Manager and injected at runtime; no local secret files are tracked in git.
- Deployment Model: Assumes GCP Cloud Run with public HTTPS ingress and relies on Cloud Build/Actions for container builds; alternative runtimes (GKE, Functions) are out of scope.
- Networking & Scalability: The current public-facing model is chosen for MVP simplicity. The architecture is designed to be extensible:
  - Private Services: Can transition to an Internal HTTP(S) LB with Serverless NEGs for private ingress.
  - Public Security: Can integrate Cloud Armor/WAF via an External HTTP(S) LB for enhanced protection.
  - VPC Integration: If access to private resources (Cloud SQL/Memorystore) is required, a Serverless VPC Access Connector will be provisioned. Connectivity will be governed by Private Service Connect (PSC)—our preferred choice for granular control and avoiding IP conflicts—or Private Services Access (PSA) where applicable.
- API Traffic: Private Google Access is enabled by default. This ensures that even with public ingress, all communication with GCP-native services (Secret Manager, Pub/Sub) remains within the secure Google internal backbone.
- Branching & IaC: Branching model assumes dev as the integration branch; Terraform state is presumed to live in a remote backend with team access already configured.

## Conclusion
- The repo set forms a complete reference stack: shared networking and identity via `freestar-iac-shared`, reusable GCP modules in `freestar-tfmod-gcp`, an app-level stack in `freestar-iac-demo`, and the `freestar-demo` service that deploys to Cloud Run.
- Secret lifecycle is covered by `freestar-actions-secretmanager` (GitHub Actions automation) plus the Secret Manager module; both assume OIDC/least-privilege service accounts and avoid storing plaintext in repo.
- Cloud Run deployment path is opinionated: images built by CI, stored in Artifact Registry, and run behind public HTTPS with optional VPC connector for private egress.
- Networking is intentionally centralized (Shared VPC, NAT, routers, DNS, service networking) to separate platform ownership from app teams while keeping consistent CIDR planning across environments.
- Module catalog spans core infra primitives (networking, IAM, secrets, Cloud Run, Artifact Registry) enabling teams to compose new stacks without re-implementing resource definitions; gaps like the empty `freestar-dockerfiles-node` README should be filled before wider reuse.
