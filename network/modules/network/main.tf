resource "azurerm_virtual_network" "virtual_network" {
  name                = "vnet-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  location            = var.location
  tags                = var.tags
}

# The Azure Firewall requires a subnet named exactly "AzureFirewallSubnet".
resource "azurerm_subnet" "subnet_firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = var.subnet_firewall_address_prefixes
}

resource "azurerm_subnet" "subnet_dns_resolver_inbound" {
  name                 = "snet-dnspr-in-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = var.subnet_dns_resolver_inbound_address_prefixes

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "subnet_dns_resolver_outbound" {
  name                 = "snet-dnspr-out-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = var.subnet_dns_resolver_outbound_address_prefixes

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

# Virtual Network logs (VMProtectionAlerts) and metrics sent to the Log Analytics Workspace.
resource "azurerm_monitor_diagnostic_setting" "vnet_diagnostic_setting" {
  name                       = "diag-vnet-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_virtual_network.virtual_network.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
