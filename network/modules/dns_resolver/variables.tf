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

variable "vnet_id" {
  type        = string
  description = "(Required) The Resource ID of the Virtual Network hosting the Private DNS Resolver."
}

variable "inbound_subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the subnet for the inbound endpoint."
}

variable "outbound_subnet_id" {
  type        = string
  description = "(Required) The Resource ID of the subnet for the outbound endpoint."
}

variable "tags" {
  type        = map(string)
  description = "(Optional) The Tags for the Azure resources."
  default     = {}
}
