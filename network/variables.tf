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

variable "vnet_address_space" {
  type        = list(string)
  description = "(Optional) The address space of the hub Virtual Network."
  default     = ["10.0.0.0/22"]
}

variable "subnet_firewall_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the AzureFirewallSubnet (minimum /26)."
  default     = ["10.0.0.0/26"]
}

variable "subnet_dns_resolver_inbound_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Private DNS Resolver inbound endpoint subnet (minimum /28)."
  default     = ["10.0.1.0/28"]
}

variable "subnet_dns_resolver_outbound_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the Private DNS Resolver outbound endpoint subnet (minimum /28)."
  default     = ["10.0.1.16/28"]
}

variable "public_dns_zone_names" {
  type        = list(string)
  description = "(Optional) The names of the public DNS Zones."
  default     = ["contoso.com"]
}

variable "private_dns_zone_names" {
  type        = list(string)
  description = "(Optional) The names of the Private DNS Zones linked to the Virtual Network."
  default     = ["contoso.com", "privatelink.vaultcore.azure.net", "privatelink.azurecr.io"]
}

variable "internal_address_ranges" {
  type        = list(string)
  description = "(Optional) The internal IP address ranges allowed to access the resources in the landingzone and sharedservices Virtual Networks through the Azure Firewall."
  default     = []
}

variable "vpn_gateway_enabled" {
  type        = bool
  description = "(Optional) Create the VPN Gateway, the GatewaySubnet and its Route Table for the hybrid connectivity with the on-premises networks."
  default     = false
}

variable "subnet_gateway_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address prefixes of the GatewaySubnet (minimum /27 recommended)."
  default     = ["10.0.2.0/27"]
}

variable "spoke_address_prefixes" {
  type        = list(string)
  description = "(Optional) The address spaces of the spoke Virtual Networks (landingzone, sharedservices). The traffic from the VPN Gateway to these ranges is routed to the Azure Firewall."
  default     = ["10.1.0.0/22", "10.2.0.0/22"]
}

variable "vpn_gateway_sku" {
  type        = string
  description = "(Optional) The SKU of the VPN Gateway (VpnGw1AZ-VpnGw5AZ)."
  default     = "VpnGw1AZ"
}

variable "vpn_gateway_public_ip_zones" {
  type        = list(string)
  description = "(Optional) The Availability Zones of the VPN Gateway Public IP addresses. Use [] in regions without Availability Zones."
  default     = ["1", "2", "3"]
}

variable "vpn_gateway_active_active" {
  type        = bool
  description = "(Optional) Deploy the VPN Gateway in active-active mode (two instances, two Public IP addresses)."
  default     = false
}

variable "vpn_gateway_bgp_enabled" {
  type        = bool
  description = "(Optional) Enable BGP on the VPN Gateway."
  default     = false
}

variable "vpn_gateway_bgp_asn" {
  type        = number
  description = "(Optional) The BGP Autonomous System Number of the VPN Gateway."
  default     = 65515
}

variable "vpn_local_network_gateways" {
  type = map(object({
    gateway_address     = string
    address_space       = optional(list(string), [])
    bgp_asn             = optional(number)
    bgp_peering_address = optional(string)
  }))
  description = "(Optional) The on-premises sites connected with a site-to-site VPN, keyed by a short site name. Add their address_space also to internal_address_ranges to allow them through the Azure Firewall."
  default     = {}
}

variable "vpn_connection_shared_keys" {
  type        = map(string)
  description = "(Optional) The IPsec pre-shared keys of the site-to-site connections, keyed by the same site names as vpn_local_network_gateways."
  default     = {}
  sensitive   = true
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
