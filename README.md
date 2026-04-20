# AKS Platform Project

Production-aligned AKS platform project built for interview presentation and hands-on platform practice. The repository demonstrates how to provision, secure, connect, and operate a small Azure Kubernetes Service platform using Terraform for Azure infrastructure and YAML manifests for Kubernetes resources.

## What this project demonstrates

- Azure infrastructure provisioned with Terraform
- AKS with Azure RBAC, Azure CNI Overlay, and Cilium-based network policy enforcement
- frontend and backend workload separation by namespace and node pool
- internal service discovery through Kubernetes DNS
- ingress through the AKS application routing add-on
- workload identity and Azure Key Vault integration
- Log Analytics integration for cluster monitoring and diagnostics

## Current status

The project is currently in Baseline 3 hardening. Baseline 1 and Baseline 2 have been implemented and validated, and the current hardening work focuses on stronger workload placement and improved observability without adding unnecessary complexity such as a private cluster.

## Baseline model

- Baseline 1: working AKS foundation with Azure networking, monitoring, and verified `kubectl` access
- Baseline 2: secure platform behavior with namespaces, ingress, NetworkPolicy, workload identity, and Key Vault access
- Baseline 3: production-aligned hardening with dedicated workload node pools, stronger diagnostics, and clearer operational boundaries

## Implemented features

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

## Scope and limits

- The project is production-aligned, not fully production-complete
- A private cluster is intentionally not part of the current scope
- Application code is intentionally minimal so the repository stays focused on platform engineering rather than software development

## Supporting documentation

- [ARCHITECTURE.md](c:/Users/yaros/Documents/Kubernetes/ARCHITECTURE.md)
- [docs/decisions.md](c:/Users/yaros/Documents/Kubernetes/docs/decisions.md)
- [docs/security.md](c:/Users/yaros/Documents/Kubernetes/docs/security.md)
- [docs/troubleshooting.md](c:/Users/yaros/Documents/Kubernetes/docs/troubleshooting.md)
