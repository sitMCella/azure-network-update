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

variable "address_space" {
  type        = list(string)
  description = "(Required) The address space of the Virtual Network."
}

variable "subnet_firewall_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the AzureFirewallSubnet."
}

variable "subnet_dns_resolver_inbound_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the Private DNS Resolver inbound endpoint subnet."
}

variable "subnet_dns_resolver_outbound_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the Private DNS Resolver outbound endpoint subnet."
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
