# Security

This document describes the current security model of the AKS platform and the parts that have been validated in the running environment.

## Security objectives
- restrict administrative access to Azure-authenticated operators
- separate public and internal workloads
- limit pod-to-pod communication to required paths only
- keep secrets out of Kubernetes manifests
- avoid static cloud credentials inside workloads

## Current controls

### Cluster access
- Azure RBAC is enabled for AKS access control
- cluster administration is granted through Azure role assignment rather than local kubeconfig-only access

### Namespace separation
- `frontend` contains the public-facing application workload
- `backend` contains the internal service and workload identity validation resources

Namespace separation is treated as a logical boundary, not as network isolation by itself.

### NetworkPolicy enforcement
- Cilium-backed NetworkPolicy enforcement is enabled in AKS
- the backend namespace uses deny-by-default ingress
- only traffic from the `frontend` namespace is allowed to the backend application port

This means the backend is intentionally reachable only through the approved application path.

### Ingress exposure
- external HTTP traffic enters through the AKS-managed ingress controller
- the backend is not exposed directly by ingress
- frontend nginx proxies the `/api` path to the internal backend service

### Secret handling
- secrets are stored in Azure Key Vault
- Key Vault uses Azure RBAC
- the operator has write access for setup and testing
- the backend workload identity has read-only access to secrets

### Workload identity
- AKS OIDC issuer is enabled
- AKS workload identity is enabled
- the backend workload uses a Kubernetes service account mapped to a user-assigned managed identity
- access to Key Vault is granted through federated identity, not through stored client secrets

## Validated outcomes
- backend ingress is blocked by default until explicitly allowed
- frontend can reach backend only through the allowed NetworkPolicy path
- a pod in the backend namespace successfully authenticated with workload identity
- a pod in the backend namespace successfully read a real Key Vault secret

## Current limitations
- the cluster is not private
- Kubernetes-native RBAC objects are not the primary access-control model
- TLS and certificate management are not yet a major part of the repository story

These limits are intentional and keep the project focused on the strongest AKS platform controls already implemented.
