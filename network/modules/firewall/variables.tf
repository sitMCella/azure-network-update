variable "resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group."
}

variable "location" {
  type        = string
  description = "(Required) The location of the Azure resources (e.g. westeurope)."
}

variable "location_abbreviation" {
  type        = string
  description = "(Required) The location abbreviation (e.g. weu)."
}

variable "workload_name" {
  type        = string
  description = "(Required) The name of the workload."
}

variable "environment" {
  type        = string
  description = "(Required) The environment name (e.g. test)."
}

variable "firewall_subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the AzureFirewallSubnet."
}

variable "sku_tier" {
  type        = string
  description = "(Optional) The SKU tier of the Azure Firewall and Firewall Policy (Basic, Standard, Premium)."
  default     = "Standard"
}

variable "internal_address_ranges" {
  type        = list(string)
  description = "(Optional) The internal IP address ranges allowed to access the resources in the landingzone and sharedservices Virtual Networks through the Azure Firewall."
  default     = []
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "(Required) The Resource ID of the Log Analytics Workspace receiving the diagnostic logs and metrics."
}

variable "tags" {
  type        = map(string)
  description = "(Optional) The Tags for the Azure resources."
  default     = {}
}
