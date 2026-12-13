variable "resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group of the VPN Gateway, its Public IP addresses, the Route Table, the Local Network Gateways and the connections."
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

variable "vnet_resource_group_name" {
  type        = string
  description = "(Required) The name of the Resource Group of the hub Virtual Network."
}

variable "vnet_name" {
  type        = string
  description = "(Required) The name of the hub Virtual Network hosting the GatewaySubnet."
}

variable "subnet_gateway_address_prefixes" {
  type        = list(string)
  description = "(Required) The address prefixes of the GatewaySubnet (minimum /27 recommended)."
}

variable "firewall_private_ip_address" {
  type        = string
  description = "(Required) The private IP address of the Azure Firewall, next hop of the traffic from the on-premises networks to the spoke Virtual Networks."
}

variable "spoke_address_prefixes" {
  type        = list(string)
  description = "(Required) The address spaces of the spoke Virtual Networks routed from the GatewaySubnet to the Azure Firewall."
}

variable "sku" {
  type        = string
  description = "(Optional) The SKU of the VPN Gateway. Only the zone-redundant SKUs (VpnGw1AZ-VpnGw5AZ) can be created in new deployments."
  default     = "VpnGw1AZ"

  validation {
    condition     = can(regex("^VpnGw[1-5]AZ$", var.sku))
    error_message = "The sku must be one of VpnGw1AZ, VpnGw2AZ, VpnGw3AZ, VpnGw4AZ, VpnGw5AZ."
  }
}

variable "generation" {
  type        = string
  description = "(Optional) The generation of the VPN Gateway (Generation1, Generation2). VpnGw1AZ supports only Generation1."
  default     = "Generation1"
}

variable "public_ip_zones" {
  type        = list(string)
  description = "(Optional) The Availability Zones of the VPN Gateway Public IP addresses. Use [] in regions without Availability Zones."
  default     = ["1", "2", "3"]
}

variable "active_active" {
  type        = bool
  description = "(Optional) Deploy the VPN Gateway in active-active mode (two instances, two Public IP addresses)."
  default     = false
}

variable "bgp_enabled" {
  type        = bool
  description = "(Optional) Enable BGP on the VPN Gateway."
  default     = false
}

variable "bgp_asn" {
  type        = number
  description = "(Optional) The BGP Autonomous System Number of the VPN Gateway."
  default     = 65515
}

variable "local_network_gateways" {
  type = map(object({
    gateway_address     = string
    address_space       = optional(list(string), [])
    bgp_asn             = optional(number)
    bgp_peering_address = optional(string)
  }))
  description = "(Optional) The on-premises sites, keyed by a short site name (e.g. \"milan\"). gateway_address is the public IP address of the on-premises VPN device, address_space the on-premises ranges (static routing). Set bgp_asn and bgp_peering_address to use BGP instead."
  default     = {}
}

variable "connection_shared_keys" {
  type        = map(string)
  description = "(Optional) The IPsec pre-shared keys of the site-to-site connections, keyed by the same site names as local_network_gateways."
  default     = {}
  sensitive   = true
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
