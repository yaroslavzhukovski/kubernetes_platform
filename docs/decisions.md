# Decisions

This document records the main design choices behind the platform and the reasons they were preferred over simpler or older alternatives.

## Infrastructure as code
- Azure infrastructure is managed with Terraform
- Kubernetes resources are managed with YAML manifests

Why:
- keeps the infrastructure and cluster resources explicit
- makes the project easy to review in GitHub
- matches how platform work is usually separated in practice

## AKS access model
- Azure RBAC is used for AKS authorization

Why:
- aligns cluster access with Azure identity and role assignment patterns
- fits the Azure-first nature of the project better than treating Kubernetes RBAC as the primary access model

## Networking model
- Azure CNI Overlay is the selected AKS network model
- Cilium is enabled for data plane and NetworkPolicy enforcement

Why:
- Azure CNI Overlay keeps pod IP management efficient
- Cilium allows real NetworkPolicy enforcement, which is necessary to demonstrate deny-by-default behavior

## Ingress model
- AKS application routing is enabled through Terraform with the `azapi` provider
- the ingress class in use is `webapprouting.kubernetes.azure.com`

Why:
- avoids the older HTTP application routing setting
- keeps ingress configuration in code instead of a manual CLI step
- matches the current managed AKS ingress direction better than older approaches

## Identity model
- workload identity is used for pod-to-Azure authentication
- a user-assigned managed identity is federated to the backend service account

Why:
- avoids static credentials and client secrets in manifests
- demonstrates a modern AKS-to-Azure authentication pattern
- is a stronger interview story than legacy secret-based access

## Secret management model
- Key Vault is the secret store
- Key Vault uses Azure RBAC
- the operator has write access
- the backend workload identity has read-only secret access

Why:
- keeps secrets out of Kubernetes YAML
- demonstrates least-privilege separation between operator and workload

## Node pool model
- the AKS cluster has a `system` node pool and an `apps` node pool
- application workloads are scheduled intentionally onto the `apps` pool

Why:
- separates platform and application concerns more clearly
- makes workload placement a deliberate design choice instead of a default side effect

## Scope discipline
- the project is production-aligned, not production-complete
- a private cluster is intentionally out of scope for now
- application code is intentionally minimal

Why:
- keeps the repository focused on platform engineering
- avoids adding operational complexity that is not required to demonstrate the target skills
