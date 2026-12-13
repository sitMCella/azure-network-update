locals {
  tags = {
    environment = var.environment
  }
}

resource "azurerm_resource_group" "resource_group_network" {
  name     = "rg-network-${var.environment}-${var.location_abbreviation}-001"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "resource_group_firewall" {
  name     = "rg-firewall-${var.environment}-${var.location_abbreviation}-001"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "resource_group_dns" {
  name     = "rg-dns-${var.environment}-${var.location_abbreviation}-001"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "resource_group_monitor" {
  name     = "rg-monitor-${var.environment}-${var.location_abbreviation}-001"
  location = var.location
  tags     = local.tags
}

module "log_analytics" {
  source = "./modules/log_analytics"

  resource_group_name   = azurerm_resource_group.resource_group_monitor.name
  location              = var.location
  location_abbreviation = var.location_abbreviation
  environment           = var.environment
  workload_name         = var.workload_name
  retention_in_days     = var.log_analytics_retention_in_days
  daily_quota_gb        = var.log_analytics_daily_quota_gb
  tags                  = local.tags
}

module "virtual_network" {
  source = "./modules/network"

  resource_group_name                           = azurerm_resource_group.resource_group_network.name
  location                                      = var.location
  location_abbreviation                         = var.location_abbreviation
  environment                                   = var.environment
  workload_name                                 = var.workload_name
  address_space                                 = var.vnet_address_space
  subnet_firewall_address_prefixes              = var.subnet_firewall_address_prefixes
  subnet_dns_resolver_inbound_address_prefixes  = var.subnet_dns_resolver_inbound_address_prefixes
  subnet_dns_resolver_outbound_address_prefixes = var.subnet_dns_resolver_outbound_address_prefixes
  log_analytics_workspace_id                    = module.log_analytics.log_analytics_workspace_id
  tags                                          = local.tags
}

module "firewall" {
  source = "./modules/firewall"

  resource_group_name        = azurerm_resource_group.resource_group_firewall.name
  location                   = var.location
  location_abbreviation      = var.location_abbreviation
  environment                = var.environment
  workload_name              = var.workload_name
  firewall_subnet_id         = module.virtual_network.subnet_firewall_id
  internal_address_ranges    = var.internal_address_ranges
  log_analytics_workspace_id = module.log_analytics.log_analytics_workspace_id
  tags                       = local.tags
}

module "dns_zones" {
  source = "./modules/dns_zones"

  resource_group_name        = azurerm_resource_group.resource_group_dns.name
  location                   = var.location
  location_abbreviation      = var.location_abbreviation
  environment                = var.environment
  workload_name              = var.workload_name
  public_dns_zone_names      = var.public_dns_zone_names
  private_dns_zone_names     = var.private_dns_zone_names
  vnet_id                    = module.virtual_network.vnet_id
  log_analytics_workspace_id = module.log_analytics.log_analytics_workspace_id
  tags                       = local.tags
}

module "dns_resolver" {
  source = "./modules/dns_resolver"

  resource_group_name   = azurerm_resource_group.resource_group_dns.name
  location              = var.location
  location_abbreviation = var.location_abbreviation
  environment           = var.environment
  workload_name         = var.workload_name
  vnet_id               = module.virtual_network.vnet_id
  inbound_subnet_id     = module.virtual_network.subnet_dns_resolver_inbound_id
  outbound_subnet_id    = module.virtual_network.subnet_dns_resolver_outbound_id
  tags                  = local.tags
}

module "vpn_gateway" {
  source = "./modules/vpn_gateway"
  count  = var.vpn_gateway_enabled ? 1 : 0

  resource_group_name             = azurerm_resource_group.resource_group_network.name
  location                        = var.location
  location_abbreviation           = var.location_abbreviation
  environment                     = var.environment
  workload_name                   = var.workload_name
  vnet_resource_group_name        = azurerm_resource_group.resource_group_network.name
  vnet_name                       = module.virtual_network.vnet_name
  subnet_gateway_address_prefixes = var.subnet_gateway_address_prefixes
  firewall_private_ip_address     = module.firewall.firewall_private_ip_address
  spoke_address_prefixes          = var.spoke_address_prefixes
  sku                             = var.vpn_gateway_sku
  public_ip_zones                 = var.vpn_gateway_public_ip_zones
  active_active                   = var.vpn_gateway_active_active
  bgp_enabled                     = var.vpn_gateway_bgp_enabled
  bgp_asn                         = var.vpn_gateway_bgp_asn
  local_network_gateways          = var.vpn_local_network_gateways
  connection_shared_keys          = var.vpn_connection_shared_keys
  log_analytics_workspace_id      = module.log_analytics.log_analytics_workspace_id
  tags                            = local.tags
}
