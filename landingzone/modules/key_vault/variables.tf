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

variable "allowed_public_ip_address_ranges" {
  type        = list(string)
  description = "(Optional) The external IP address ranges allowed to access the Azure Key Vault."
  default     = []
}

variable "contributor_user_object_ids" {
  type        = list(string)
  description = "(Optional) The Object IDs of the Microsoft Entra ID users assigned the role Key Vault Secrets Officer on the Azure Key Vault."
  default     = []
}

variable "private_endpoint_subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the subnet for the Key Vault Private Endpoint."
}

variable "private_dns_zone_ids" {
  type        = list(string)
  description = "(Optional) The Resource IDs of the Private DNS Zones privatelink.vaultcore.azure.net used to register the Private Endpoint IP address. Leave empty to manage the DNS record outside of this project."
  default     = []
}

variable "secrets_user_principal_ids" {
  type        = map(string)
  description = "(Optional) The Principal IDs (e.g. Managed Identities) assigned the role Key Vault Secrets User on the Azure Key Vault, keyed by a static name known at plan time."
  default     = {}
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "(Required) The Resource ID of the Log Analytics Workspace receiving the Key Vault diagnostic logs and metrics."
}

variable "tags" {
  type        = map(string)
  description = "(Optional) The Tags for the Azure resources."
  default     = {}
}
