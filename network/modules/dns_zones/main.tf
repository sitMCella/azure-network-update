resource "azurerm_dns_zone" "public_dns_zone" {
  for_each = toset(var.public_dns_zone_names)

  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "private_dns_zone" {
  for_each = toset(var.private_dns_zone_names)

  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "private_dns_zone_link" {
  for_each = azurerm_private_dns_zone.private_dns_zone

  name                 = "pdnslink-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  private_dns_zone_id  = each.value.id
  virtual_network_id   = var.vnet_id
  registration_enabled = false
  tags                 = var.tags
}

# The DNS Zones have no logs: only their metrics (e.g. QueryVolume, RecordSetCount) are sent to the Log Analytics Workspace.
resource "azurerm_monitor_diagnostic_setting" "public_dns_zone_diagnostic_setting" {
  for_each = azurerm_dns_zone.public_dns_zone

  name                       = "diag-dns-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "private_dns_zone_diagnostic_setting" {
  for_each = azurerm_private_dns_zone.private_dns_zone

  name                       = "diag-pdns-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}
