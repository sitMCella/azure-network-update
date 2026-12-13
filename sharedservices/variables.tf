variable "subscription_id" {
  type        = string
  description = "(Required) The ID of the Azure Subscription."
}

variable "location" {
  type        = string
  description = "(Required) The location of the Azure resources (e.g. westeurope)."
}

variable "location_abbreviation" {
  type        = string
  description = "(Required) The location abbreviation (e.g. weu)."
}

variable "environment" {
  type        = string
  description = "(Required) The environment name (e.g. test)."
}

variable "workload_name" {
  type        = string
  description = "(Required) The name of the workload."
}

variable "network_subscription_id" {
  type        = string
  description = "(Required) The ID of the network (hub) Azure Subscription."
}

variable "network_workload_name" {
  type        = string
  description = "(Required) The workload name used in the network (hub) Terraform project. The hub resources are looked up with the same environment and location abbreviation as this project."
}

variable "allowed_public_ip_address_ranges" {
  type        = list(string)
  description = "(Optional) The external IP address ranges allowed to access the Azure Key Vault and the Azure Container Registry."
  default     = []
}

variable "allowed_inbound_address_prefixes" {
  type        = list(string)
  description = "(Optional) The IP address ranges allowed to send inbound HTTPS traffic to the shared services subnets. All the other inbound traffic is denied."
  default     = []
}

variable "landingzone_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address space of the landingzone Virtual Network allowed to send inbound HTTPS traffic to the shared services subnets."
  default     = ["10.1.0.0/22"]
}

variable "vnet_address_space" {
  type        = list(string)
  description = "(Optional) The address space of the shared services Virtual Network."
  default     = ["10.2.0.0/22"]
}

variable "subnet_registry_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Container Registry Private Endpoint subnet."
  default     = ["10.2.0.0/27"]
}

variable "subnet_keyvault_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Key Vault Private Endpoint subnet."
  default     = ["10.2.0.32/27"]
}

variable "tls_certificates_contributor_user_object_ids" {
  type        = list(string)
  description = "(Optional) The Object IDs of the Microsoft Entra ID users assigned the role Key Vault Certificates Officer on the TLS certificates Azure Key Vault."
  default     = []
}

variable "container_registry_sku" {
  type        = string
  description = "(Optional) The SKU of the Azure Container Registry. The Private Endpoint requires the Premium SKU."
  default     = "Premium"
}

variable "log_analytics_retention_in_days" {
  type        = number
  description = "(Optional) The retention of the data in the Log Analytics Workspace, in days (30-730)."
  default     = 30
}

variable "log_analytics_daily_quota_gb" {
  type        = number
  description = "(Optional) The daily ingestion cap of the Log Analytics Workspace, in GB. Use -1 for no cap."
  default     = -1
}
