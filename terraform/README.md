# Terraform

This folder contains the Azure infrastructure for the AKS platform.

## Current scope
- resource group
- virtual network and AKS subnet
- Log Analytics workspace
- Key Vault with Azure RBAC
- AKS cluster
- dedicated `apps` node pool
- AKS application routing add-on through `azapi`
- workload identity and Key Vault role assignments
- AKS diagnostic settings

## Working rule
- keep Azure infrastructure in Terraform
- keep Kubernetes runtime resources in `k8s/`
- prefer explicit resources over hidden manual setup steps
