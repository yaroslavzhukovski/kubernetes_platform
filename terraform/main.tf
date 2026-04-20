data "azurerm_client_config" "current" {}

locals {
  common_tags = merge(
    {
      environment = var.environment
      managed_by  = "terraform"
      project     = "aks-platform"
    },
    var.tags
  )
}

resource "azurerm_resource_group" "platform" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "platform" {
  name                = var.vnet_name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  address_space       = var.vnet_address_space
  tags                = local.common_tags
}

resource "azurerm_subnet" "aks" {
  name                 = var.aks_subnet_name
  resource_group_name  = azurerm_resource_group.platform.name
  virtual_network_name = azurerm_virtual_network.platform.name
  address_prefixes     = var.aks_subnet_address_prefixes
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                = var.log_analytics_workspace_name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  sku                 = var.log_analytics_sku
  retention_in_days   = var.log_analytics_retention_in_days
  tags                = local.common_tags
}

resource "azurerm_key_vault" "platform" {
  name                          = var.key_vault_name
  location                      = azurerm_resource_group.platform.location
  resource_group_name           = azurerm_resource_group.platform.name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  sku_name                      = var.key_vault_sku_name
  rbac_authorization_enabled    = true
  soft_delete_retention_days    = var.key_vault_soft_delete_retention_days
  purge_protection_enabled      = var.key_vault_purge_protection_enabled
  public_network_access_enabled = true
  tags                          = local.common_tags
}

resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_cluster_name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  dns_prefix          = var.aks_dns_prefix
  sku_tier            = "Free"

  role_based_access_control_enabled = true
  local_account_disabled            = true
  workload_identity_enabled         = true
  oidc_issuer_enabled               = true

  azure_active_directory_role_based_access_control {
    tenant_id          = data.azurerm_client_config.current.tenant_id
    azure_rbac_enabled = true
  }

  default_node_pool {
    name                 = "system"
    vm_size              = "Standard_B2s"
    auto_scaling_enabled = true
    min_count            = 1
    max_count            = 2
    vnet_subnet_id       = azurerm_subnet.aks.id
    os_sku               = "AzureLinux3"
    os_disk_size_gb      = 30

    upgrade_settings {
      max_surge = "1"
    }

    tags = local.common_tags
  }

  identity {
    type = "SystemAssigned"
  }

  oms_agent {
    log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "cilium"
    network_data_plane  = "cilium"
    outbound_type       = "loadBalancer"
    load_balancer_sku   = "standard"

    pod_cidr       = "10.244.0.0/16"
    service_cidr   = "10.2.0.0/24"
    dns_service_ip = "10.2.0.10"
  }

  tags = local.common_tags
}

resource "azurerm_kubernetes_cluster_node_pool" "apps" {
  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.aks.id
  vm_size               = "Standard_B2s"
  mode                  = "User"

  auto_scaling_enabled = true
  min_count            = 1
  max_count            = 2

  vnet_subnet_id  = azurerm_subnet.aks.id
  os_sku          = "AzureLinux3"
  os_disk_size_gb = 30

  node_labels = {
    workload = "apps"
  }

  tags = local.common_tags
}


resource "azurerm_role_assignment" "aks_cluster_admin" {
  scope                = azurerm_kubernetes_cluster.aks.id
  role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azapi_update_resource" "aks_app_routing" {
  type        = "Microsoft.ContainerService/managedClusters@2025-07-01"
  resource_id = azurerm_kubernetes_cluster.aks.id
  body = {
    properties = {
      ingressProfile = {
        webAppRouting = {
          enabled = true
          nginx = {
            defaultIngressControllerType = "External"
          }
        }
      }
    }
  }
  depends_on = [azurerm_kubernetes_cluster.aks]
}

resource "azurerm_user_assigned_identity" "backend_workload" {
  name                = "id-backend-workload-dev"
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  tags                = local.common_tags
}

resource "azurerm_federated_identity_credential" "backend_workload" {
  name                      = "fic-backend-workload"
  user_assigned_identity_id = azurerm_user_assigned_identity.backend_workload.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = azurerm_kubernetes_cluster.aks.oidc_issuer_url
  subject                   = "system:serviceaccount:backend:backend-workload"
}

resource "azurerm_role_assignment" "backend_workload_key_vault_secrets_user" {
  scope                = azurerm_key_vault.platform.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.backend_workload.principal_id
}

resource "azurerm_role_assignment" "current_user_key_vault_secrets_officer" {
  scope                = azurerm_key_vault.platform.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_monitor_diagnostic_setting" "aks" {
  name                       = "diag-aks-platform"
  target_resource_id         = azurerm_kubernetes_cluster.aks.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id

  enabled_log {
    category = "kube-apiserver"
  }

  enabled_log {
    category = "kube-audit"
  }

  enabled_log {
    category = "kube-audit-admin"
  }

  enabled_log {
    category = "kube-controller-manager"
  }

  enabled_log {
    category = "kube-scheduler"
  }

  enabled_log {
    category = "cluster-autoscaler"
  }

  enabled_log {
    category = "guard"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
