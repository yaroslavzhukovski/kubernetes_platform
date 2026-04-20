# ARCHITECTURE.md

## Overview
This repository models a small but realistic AKS platform on Azure. The focus is platform design rather than application complexity: infrastructure is provisioned with Terraform, Kubernetes resources are defined with YAML, and Azure-native integrations are used where they improve security or operations.

## Core architecture
Internet
-> AKS application routing ingress
-> `frontend` service and pods
-> nginx reverse proxy path `/api`
-> `backend` service and pods
-> Azure Key Vault through workload identity

## Azure platform components
- Resource group
- Virtual network and AKS subnet
- AKS cluster
- Log Analytics workspace
- Key Vault
- AKS application routing add-on

## Kubernetes platform components
- `frontend` namespace for the public workload
- `backend` namespace for the internal service and identity test pod
- frontend deployment and service
- backend deployment and service
- ingress resource for external HTTP access
- backend NetworkPolicy rules
- workload identity service account and validation pod

## Traffic flow
1. External traffic reaches the AKS-managed ingress endpoint.
2. Ingress routes `/` to the frontend service in the `frontend` namespace.
3. The frontend nginx workload serves static content and proxies `/api` to the backend service.
4. The backend service is reachable internally through Kubernetes DNS.
5. Backend identity can read secrets from Azure Key Vault through federated workload identity.

## Security and access model
- Azure RBAC is the chosen AKS access model
- workloads are separated by namespace
- backend ingress is deny-by-default and explicitly opened only for frontend traffic
- secrets are externalized to Azure Key Vault
- pod-to-Azure authentication uses OIDC-based workload identity instead of static credentials

## Scheduling model
- AKS has a `system` node pool for cluster components
- AKS has an `apps` node pool for application workloads
- frontend, backend, and workload identity validation workloads are intentionally scheduled onto the `apps` pool

## Observability model
- Container Insights is connected to Log Analytics
- AKS diagnostic settings forward control-plane and platform logs to Log Analytics
- troubleshooting evidence is documented in `docs/troubleshooting.md`

## Current scope boundaries
- no private cluster
- no persistent storage workload yet
- no dedicated data namespace yet
- application code is intentionally minimal

## Design principles
- platform first, application second
- security and operations should be demonstrable, not assumed
- architecture should be understandable in an interview setting
- cost should stay low without hiding real platform concerns
