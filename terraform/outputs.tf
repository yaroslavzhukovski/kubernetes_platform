output "resource_group_name" {
  description = "Name of the shared platform resource group."
  value       = azurerm_resource_group.platform.name
}

output "resource_group_id" {
  description = "ID of the shared platform resource group."
  value       = azurerm_resource_group.platform.id
}

output "vnet_id" {
  description = "ID of the platform virtual network."
  value       = azurerm_virtual_network.platform.id
}

output "aks_subnet_id" {
  description = "ID of the subnet reserved for AKS."
  value       = azurerm_subnet.aks.id
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.platform.id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace."
  value       = azurerm_log_analytics_workspace.platform.name
}

output "key_vault_id" {
  description = "ID of the shared platform Key Vault."
  value       = azurerm_key_vault.platform.id
}

output "key_vault_name" {
  description = "Name of the shared platform Key Vault."
  value       = azurerm_key_vault.platform.name
}

output "key_vault_uri" {
  description = "DNS URI of the shared platform Key Vault."
  value       = azurerm_key_vault.platform.vault_uri
}

output "backend_workload_identity_client_id" {
  description = "Client ID of the backend workload managed identity."
  value       = azurerm_user_assigned_identity.backend_workload.client_id
}
