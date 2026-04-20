# Kubernetes Manifests

Use this folder for explicit YAML manifests that demonstrate platform concepts on AKS.

Current layout:
- `namespaces/` - namespace definitions for workload separation
- `apps/` - workload deployments and services
- `config/` - ConfigMaps used by workloads
- `network-policies/` - ingress and egress control between namespaces and apps
- `identity/` - service accounts and workload identity wiring
- `ingress/` - external HTTP entry points
- `tests/` - proof and validation manifests that are not part of the steady-state platform

Working rule:
- keep long-lived platform manifests separate from one-off test or proof manifests
- prefer consistent filenames such as `deployment.yaml`, `service.yaml`, and `serviceaccount.yaml`
- keep app runtime resources under `apps/`, not mixed with identity or tests
