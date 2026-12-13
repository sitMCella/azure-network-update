variable "spoke_vnet_resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group of the spoke Virtual Network."
}

variable "spoke_vnet_name" {
  type        = string
  description = "(Required) The name of the spoke Virtual Network."
}

variable "spoke_vnet_id" {
  type        = string
  description = "(Required) The Resource ID of the spoke Virtual Network."
}

variable "hub_vnet_resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group of the hub Virtual Network."
}

variable "hub_vnet_name" {
  type        = string
  description = "(Required) The name of the hub Virtual Network."
}

variable "hub_vnet_id" {
  type        = string
  description = "(Required) The Resource ID of the hub Virtual Network."
}
