# AKS Platform Project

This project shows how to build a small but realistic application platform on Azure Kubernetes Service. It focuses on the operational problems teams face in real environments: exposing applications safely, separating internal and public services, protecting secrets, and making the platform easier to operate and troubleshoot.

## Business problems this project addresses

- how to expose an application to users without exposing every internal component
- how to separate public-facing and internal workloads on the same Kubernetes platform
- how to control which services are allowed to talk to each other
- how to let workloads use cloud secrets without storing credentials in code or YAML
- how to keep the platform reproducible so another engineer can rebuild and support it

## Why it matters

- reduces security risk by keeping backend services internal and moving secrets to Azure Key Vault
- makes changes easier to review because infrastructure and Kubernetes resources are versioned in code
- improves supportability with monitored infrastructure, controlled traffic flow, and clearer workload boundaries
- creates a platform foundation that can be reused for small business applications and internal services

## Current solution scope

- Azure infrastructure provisioned with Terraform
- AKS with Azure RBAC, Azure CNI Overlay, and Cilium-based network policy enforcement
- frontend and backend workload separation by namespace and node pool
- internal service discovery through Kubernetes DNS
- ingress through the AKS application routing add-on
- workload identity and Azure Key Vault integration
- Log Analytics integration for cluster monitoring and diagnostics

## Solution diagram

```mermaid
flowchart LR
    User[End User] --> Ingress[Public Ingress Endpoint]

    subgraph Azure[Azure Platform]
        Ingress --> Frontend

        subgraph AKS[AKS Cluster]
            subgraph SystemPool[System Node Pool]
                Routing[AKS Application Routing]
                Monitoring[Cluster Monitoring Components]
            end

            subgraph AppsPool[Apps Node Pool]
                subgraph FrontendNS[Frontend Namespace]
                    Frontend[Frontend Service and Pods]
                end

                subgraph BackendNS[Backend Namespace]
                    Backend[Backend Service and Pods]
                    WorkloadId[Workload Identity Service Account]
                end
            end
        end

        Frontend -->|/api| Backend
        WorkloadId --> KeyVault[Azure Key Vault]
        AKS --> LogAnalytics[Log Analytics Workspace]
    end
```

## What is implemented today

- Azure resource group, VNet, subnet, Log Analytics workspace, Key Vault, and AKS cluster
- Azure RBAC enabled for cluster access
- AKS OIDC issuer and workload identity enabled
- frontend and backend services deployed to dedicated namespaces
- frontend served through nginx and proxied to backend through `/api`
- ingress published through the AKS-managed application routing add-on
- backend protected with deny-by-default NetworkPolicy plus explicit allow rules
- user-assigned managed identity federated to a Kubernetes service account
- verified Key Vault secret read from a pod using workload identity
- dedicated `apps` node pool with application workloads intentionally scheduled there
- AKS diagnostic settings forwarded to Log Analytics

## Repository structure

- `terraform/` - Azure infrastructure and AKS configuration
- `k8s/` - Kubernetes manifests grouped by runtime concern
- `docs/` - design decisions, security notes, and troubleshooting records

## Deployment flow

1. Apply Azure infrastructure from `terraform/`.
2. Get AKS credentials with `az aks get-credentials`.
3. Apply Kubernetes manifests from `k8s/` in dependency order.
4. Verify ingress, service-to-service communication, and workload identity.

## Verification examples

- Check cluster access with `kubectl get nodes`
- Check app health with `kubectl get pods -A`
- Check ingress with `curl http://<ingress-ip>/`
- Check backend path with `curl http://<ingress-ip>/api`
- Check workload identity by reading a Key Vault secret from the backend test pod

## Current limits

- the project is production-aligned, not fully production-complete
- a private cluster is intentionally not part of the current scope
- application code is intentionally minimal so the focus stays on platform design and operations

## Supporting documentation

- [ARCHITECTURE.md](c:/Users/yaros/Documents/Kubernetes/ARCHITECTURE.md)
- [docs/decisions.md](c:/Users/yaros/Documents/Kubernetes/docs/decisions.md)
- [docs/security.md](c:/Users/yaros/Documents/Kubernetes/docs/security.md)
- [docs/troubleshooting.md](c:/Users/yaros/Documents/Kubernetes/docs/troubleshooting.md)
