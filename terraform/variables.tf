variable "environment" {
  description = "Short environment name used in tags."
  type        = string
}

variable "location" {
  description = "Azure region for the shared platform resources."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Azure resource group."
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network that will host AKS-related subnets."
  type        = string
}

variable "vnet_address_space" {
  description = "Address space assigned to the virtual network."
  type        = list(string)
}

variable "aks_subnet_name" {
  description = "Name of the subnet reserved for the AKS cluster."
  type        = string
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes assigned to the AKS subnet."
  type        = list(string)
}

variable "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace for AKS and platform monitoring."
  type        = string
}

variable "log_analytics_sku" {
  description = "SKU for the Log Analytics workspace."
  type        = string
  default     = "PerGB2018"
}

variable "log_analytics_retention_in_days" {
  description = "Retention period in days for Log Analytics data."
  type        = number
  default     = 30
}

variable "key_vault_name" {
  description = "Globally unique Azure Key Vault name."
  type        = string
}

variable "key_vault_sku_name" {
  description = "SKU for the Key Vault."
  type        = string
  default     = "standard"
}

variable "key_vault_soft_delete_retention_days" {
  description = "Number of days a deleted Key Vault can be recovered."
  type        = number
  default     = 7
}

variable "key_vault_purge_protection_enabled" {
  description = "Enable purge protection on the Key Vault. Leave false while the platform is still evolving."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to all Azure resources."
  type        = map(string)
  default     = {}
}

variable "aks_cluster_name" {
  description = "Name of the Baseline 1 AKS cluster."
  type        = string
}

variable "aks_dns_prefix" {
  description = "DNS prefix for the Baseline 1 AKS cluster."
  type        = string
}
