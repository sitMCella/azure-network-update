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

variable "subnet_registry_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the Container Registry Private Endpoint subnet."
}

variable "subnet_keyvault_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the Key Vault Private Endpoint subnet."
}

variable "firewall_private_ip_address" {
  type        = string
  description = "(Required) The private IP address of the hub Azure Firewall used as next hop for all the outbound traffic of the subnets."
}

variable "allowed_inbound_address_prefixes" {
  type        = list(string)
  description = "(Optional) The IP address ranges allowed to send inbound HTTPS traffic to the subnets."
  default     = []
}

variable "landingzone_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address space of the landingzone Virtual Network allowed to send inbound HTTPS traffic to the subnets."
  default     = []
}

variable "dns_servers" {
  type        = list(string)
  description = "(Optional) The custom DNS servers of the Virtual Network (e.g. the Private DNS Resolver inbound endpoint IP address). Leave empty to use the Azure-provided DNS."
  default     = []
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "(Required) The Resource ID of the Log Analytics Workspace receiving the metrics."
}

variable "tags" {
  type        = map(string)
  description = "(Optional) The Tags for the Azure resources."
  default     = {}
}
