# Troubleshooting

This document records real platform issues encountered during implementation, along with the symptoms, root causes, and fixes.

## Azure RBAC role assigned but `kubectl` returned `Forbidden`

### Symptom
- `kubectl get pods` returned `Forbidden` even though an AKS role assignment had been created in Azure

### Cause
- the cluster had Entra integration enabled, but Azure RBAC for Kubernetes authorization was disabled
- Azure role assignment and cluster authorization mode were out of sync

### Fix
- enable Azure RBAC in the AKS configuration
- re-apply the cluster configuration so the cluster authorization model matches the Azure role assignment model

## NetworkPolicy objects existed but traffic was still allowed

### Symptom
- a deny-by-default policy was applied in the backend namespace
- traffic from other namespaces still reached the backend service

### Cause
- the policy object existed, but the cluster did not yet have an enforcement-capable network policy engine configured

### Fix
- enable Cilium-backed policy enforcement in the AKS network profile
- re-test namespace-to-namespace traffic after the cluster update

## Workload identity test failed with `az login --identity`

### Symptom
- the backend test pod returned an MSI-related failure when `az login --identity` was used

### Cause
- AKS workload identity is OIDC federation, not the older IMDS/MSI flow
- the test used the wrong authentication method for the workload identity model

### Fix
- authenticate with Azure CLI by using the federated token exposed inside the pod
- verify that the pod received `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, and `AZURE_FEDERATED_TOKEN_FILE`

## Workload identity broke after recreating infrastructure

### Symptom
- the backend service account existed and the pod still ran
- Azure authentication failed after the cluster and identity resources were recreated

### Cause
- the managed identity client ID changed after recreation
- the Kubernetes service account annotation still pointed to the old client ID

### Fix
- refresh the service account annotation with the current managed identity client ID
- re-apply the service account manifest

## AKS node pool update returned `409 Conflict`

### Symptom
- Terraform failed while updating the `apps` node pool with an `EtagMismatch` and `Another operation is in progress` message

### Cause
- AKS was still processing a previous cluster operation
- the node pool update was sent while Azure still had another long-running change open

### Fix
- wait until the cluster and node pool provisioning state return to `Succeeded`
- rerun `terraform apply` after Azure finishes the previous operation
