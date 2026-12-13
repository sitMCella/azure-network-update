locals {
  tags = {
    environment = var.environment
  }

  # Names of the hub resources created by the network Terraform project.
  hub_vnet_resource_group_name = "rg-network-${var.environment}-${var.location_abbreviation}-001"
  hub_vnet_name                = "vnet-${var.network_workload_name}-${var.environment}-${var.location_abbreviation}-001"
  hub_dns_resource_group_name  = "rg-dns-${var.environment}-${var.location_abbreviation}-001"
  hub_dns_resolver_name        = "dnspr-${var.network_workload_name}-${var.environment}-${var.location_abbreviation}-001"
  hub_dns_resolver_inbound     = "in-${var.network_workload_name}-${var.environment}-${var.location_abbreviation}-001"
  hub_firewall_resource_group  = "rg-firewall-${var.environment}-${var.location_abbreviation}-001"
  hub_firewall_name            = "afw-${var.network_workload_name}-${var.environment}-${var.location_abbreviation}-001"
}

data "azurerm_firewall" "hub_firewall" {
  provider = azurerm.network

  name                = local.hub_firewall_name
  resource_group_name = local.hub_firewall_resource_group
}

data "azurerm_virtual_network" "hub_vnet" {
  provider = azurerm.network

  name                = local.hub_vnet_name
  resource_group_name = local.hub_vnet_resource_group_name
}

data "azurerm_private_dns_resolver" "hub_dns_resolver" {
  provider = azurerm.network

  name                = local.hub_dns_resolver_name
  resource_group_name = local.hub_dns_resource_group_name
}

data "azurerm_private_dns_resolver_inbound_endpoint" "hub_dns_resolver_inbound" {
  provider = azurerm.network

  name                    = local.hub_dns_resolver_inbound
  private_dns_resolver_id = data.azurerm_private_dns_resolver.hub_dns_resolver.id
}

data "azurerm_private_dns_zone" "key_vault" {
  provider = azurerm.network

  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = local.hub_dns_resource_group_name
}

resource "azurerm_resource_group" "resource_group_network" {
  name     = "rg-network-${var.environment}-${var.location_abbreviation}-001"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "resource_group_vm" {
  name     = "rg-vm-${var.environment}-${var.location_abbreviation}-001"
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

  resource_group_name              = azurerm_resource_group.resource_group_network.name
  location                         = var.location
  location_abbreviation            = var.location_abbreviation
  environment                      = var.environment
  workload_name                    = var.workload_name
  address_space                    = var.vnet_address_space
  subnet_vm_address_prefixes       = var.subnet_vm_address_prefixes
  subnet_keyvault_address_prefixes = var.subnet_keyvault_address_prefixes
  dns_servers                      = [for ip_configuration in data.azurerm_private_dns_resolver_inbound_endpoint.hub_dns_resolver_inbound.ip_configurations : ip_configuration.private_ip_address]
  firewall_private_ip_address      = data.azurerm_firewall.hub_firewall.ip_configuration[0].private_ip_address
  allowed_inbound_address_prefixes = var.allowed_inbound_address_prefixes
  tags                             = local.tags
}

module "hub_peering" {
  source = "./modules/hub_peering"

  providers = {
    azurerm         = azurerm
    azurerm.network = azurerm.network
  }

  spoke_vnet_resource_group_name = azurerm_resource_group.resource_group_network.name
  spoke_vnet_name                = module.virtual_network.vnet_name
  spoke_vnet_id                  = module.virtual_network.vnet_id
  hub_vnet_resource_group_name   = data.azurerm_virtual_network.hub_vnet.resource_group_name
  hub_vnet_name                  = data.azurerm_virtual_network.hub_vnet.name
  hub_vnet_id                    = data.azurerm_virtual_network.hub_vnet.id
}

module "virtual_machine" {
  source = "./modules/virtual_machine"

  resource_group_name   = azurerm_resource_group.resource_group_vm.name
  location              = var.location
  location_abbreviation = var.location_abbreviation
  environment           = var.environment
  workload_name         = var.workload_name
  subnet_id             = module.virtual_network.subnet_vm_id
  vm_size               = var.vm_size
  admin_username        = var.vm_admin_username
  admin_ssh_public_key  = var.vm_admin_ssh_public_key
  login_user_object_ids = var.vm_login_user_object_ids

  log_analytics_workspace_id            = module.log_analytics.log_analytics_workspace_id
  metrics_sampling_frequency_in_seconds = var.vm_metrics_sampling_frequency_in_seconds

  tags = local.tags
}

module "key_vault" {
  source = "./modules/key_vault"

  resource_group_name              = azurerm_resource_group.resource_group_vm.name
  location                         = var.location
  location_abbreviation            = var.location_abbreviation
  environment                      = var.environment
  workload_name                    = var.workload_name
  allowed_public_ip_address_ranges = var.allowed_public_ip_address_ranges
  contributor_user_object_ids      = var.key_vault_contributor_user_object_ids
  private_endpoint_subnet_id       = module.virtual_network.subnet_keyvault_id
  private_dns_zone_ids             = [data.azurerm_private_dns_zone.key_vault.id]
  log_analytics_workspace_id       = module.log_analytics.log_analytics_workspace_id
  secrets_user_principal_ids = {
    virtual_machine = module.virtual_machine.principal_id
  }
  tags = local.tags
}
