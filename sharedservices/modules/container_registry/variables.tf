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

variable "sku" {
  type        = string
  description = "(Required) The SKU of the Azure Container Registry. The Private Endpoint and the IP network rules require the Premium SKU."

  validation {
    condition     = var.sku == "Premium"
    error_message = "The Azure Container Registry Private Endpoint requires the Premium SKU."
  }
}

variable "allowed_public_ip_address_ranges" {
  type        = list(string)
  description = "(Optional) The external IP address ranges allowed to access the Azure Container Registry."
  default     = []
}

variable "private_endpoint_subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the subnet for the Container Registry Private Endpoint."
}

variable "private_dns_zone_ids" {
  type        = list(string)
  description = "(Optional) The Resource IDs of the Private DNS Zones privatelink.azurecr.io used to register the Private Endpoint IP addresses. Leave empty to manage the DNS records outside of this project."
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
