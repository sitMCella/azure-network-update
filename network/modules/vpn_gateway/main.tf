locals {
  # An active-active VPN Gateway needs one Public IP address and one IP configuration per instance.
  instance_count = var.active_active ? 2 : 1
}

# The VPN Gateway requires a subnet named exactly "GatewaySubnet" (minimum /27 recommended).
# Network Security Groups are not supported on the GatewaySubnet.
resource "azurerm_subnet" "subnet_gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = var.vnet_resource_group_name
  virtual_network_name = var.vnet_name
  address_prefixes     = var.subnet_gateway_address_prefixes
}

# Route Table of the GatewaySubnet: the traffic from the on-premises networks to the spoke Virtual Networks
# crosses the Azure Firewall. The BGP route propagation must stay enabled on the GatewaySubnet.
resource "azurerm_route_table" "route_table_gateway" {
  name                          = "rt-gateway-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  bgp_route_propagation_enabled = true
  tags                          = var.tags

  dynamic "route" {
    for_each = toset(var.spoke_address_prefixes)
    content {
      name                   = "route-${replace(replace(route.value, ".", "-"), "/", "_")}-to-firewall"
      address_prefix         = route.value
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = var.firewall_private_ip_address
    }
  }
}

resource "azurerm_subnet_route_table_association" "subnet_gateway_route_table" {
  subnet_id      = azurerm_subnet.subnet_gateway.id
  route_table_id = azurerm_route_table.route_table_gateway.id
}

resource "azurerm_public_ip" "gateway_public_ip" {
  count = local.instance_count

  name                = "pip-vpng-${var.workload_name}-${var.environment}-${var.location_abbreviation}-${format("%03d", count.index + 1)}"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.public_ip_zones
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  name                = "vpng-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = var.sku
  generation          = var.generation
  active_active       = var.active_active
  bgp_enabled         = var.bgp_enabled
  tags                = var.tags

  dynamic "ip_configuration" {
    for_each = azurerm_public_ip.gateway_public_ip
    content {
      name                          = "ipconfig-vpng-${format("%03d", ip_configuration.key + 1)}"
      public_ip_address_id          = ip_configuration.value.id
      private_ip_address_allocation = "Dynamic"
      subnet_id                     = azurerm_subnet.subnet_gateway.id
    }
  }

  dynamic "bgp_settings" {
    for_each = var.bgp_enabled ? [1] : []
    content {
      asn = var.bgp_asn
    }
  }

  # The Route Table must be associated before the gateway is deployed: changing the GatewaySubnet afterwards
  # can interrupt the connections.
  depends_on = [azurerm_subnet_route_table_association.subnet_gateway_route_table]
}

# One Local Network Gateway and one site-to-site IPsec connection per on-premises site.
resource "azurerm_local_network_gateway" "local_network_gateway" {
  for_each = var.local_network_gateways

  name                = "lgw-${each.key}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  gateway_address     = each.value.gateway_address
  address_space       = each.value.address_space
  tags                = var.tags

  dynamic "bgp_settings" {
    for_each = each.value.bgp_asn != null ? [1] : []
    content {
      asn                 = each.value.bgp_asn
      bgp_peering_address = each.value.bgp_peering_address
    }
  }

  lifecycle {
    precondition {
      condition     = length(each.value.address_space) > 0 || each.value.bgp_asn != null
      error_message = "The Local Network Gateway \"${each.key}\" needs the address_space (static routing) or the bgp_asn and bgp_peering_address (BGP)."
    }
  }
}

resource "azurerm_virtual_network_gateway_connection" "connection" {
  for_each = var.local_network_gateways

  name                       = "con-${each.key}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  type                       = "IPsec"
  connection_protocol        = "IKEv2"
  virtual_network_gateway_id = azurerm_virtual_network_gateway.vpn_gateway.id
  local_network_gateway_id   = azurerm_local_network_gateway.local_network_gateway[each.key].id
  shared_key                 = lookup(var.connection_shared_keys, each.key, null)
  bgp_enabled                = var.bgp_enabled && each.value.bgp_asn != null
  tags                       = var.tags

  lifecycle {
    precondition {
      condition     = lookup(var.connection_shared_keys, each.key, null) != null
      error_message = "connection_shared_keys has no shared key for the on-premises site \"${each.key}\"."
    }
  }
}

# VPN Gateway logs (GatewayDiagnosticLog, TunnelDiagnosticLog, RouteDiagnosticLog, IKEDiagnosticLog, P2SDiagnosticLog)
# and metrics sent to the Log Analytics Workspace.
resource "azurerm_monitor_diagnostic_setting" "vpn_gateway_diagnostic_setting" {
  name                       = "diag-vpng-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_virtual_network_gateway.vpn_gateway.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# VPN Gateway Public IP addresses logs (DDoS protection notifications and mitigation reports) and metrics.
resource "azurerm_monitor_diagnostic_setting" "gateway_public_ip_diagnostic_setting" {
  count = local.instance_count

  name                       = "diag-pip-vpng-${var.workload_name}-${var.environment}-${var.location_abbreviation}-${format("%03d", count.index + 1)}"
  target_resource_id         = azurerm_public_ip.gateway_public_ip[count.index].id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
