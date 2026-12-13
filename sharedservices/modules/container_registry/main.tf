# The Container Registry name must be alphanumeric and between 5 and 50 characters.
resource "azurerm_container_registry" "container_registry" {
  name                = "cr${var.workload_name}${var.environment}${var.location_abbreviation}001"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  admin_enabled       = false
  tags                = var.tags

  network_rule_set {
    default_action = "Deny"
    ip_rule = [
      for ip_range in var.allowed_public_ip_address_ranges : {
        action   = "Allow"
        ip_range = ip_range
      }
    ]
  }
}

resource "azurerm_private_endpoint" "container_registry_private_endpoint" {
  name                          = "pe-cr-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  subnet_id                     = var.private_endpoint_subnet_id
  custom_network_interface_name = "nic-pe-cr-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  tags                          = var.tags

  private_service_connection {
    name                           = "psc-cr-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
    private_connection_resource_id = azurerm_container_registry.container_registry.id
    subresource_names              = ["registry"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = length(var.private_dns_zone_ids) > 0 ? [1] : []
    content {
      name                 = "default"
      private_dns_zone_ids = var.private_dns_zone_ids
    }
  }
}

# Container Registry metrics (e.g. SuccessfulPullCount, TotalPullCount, StorageUsed) sent to the Log Analytics Workspace (table AzureMetrics).
resource "azurerm_monitor_diagnostic_setting" "container_registry_diagnostic_setting" {
  name                       = "diag-cr-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_container_registry.container_registry.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}

# Private Endpoint metrics (PEBytesIn, PEBytesOut) sent to the Log Analytics Workspace (table AzureMetrics).
resource "azurerm_monitor_diagnostic_setting" "container_registry_private_endpoint_diagnostic_setting" {
  name                       = "diag-pe-cr-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_private_endpoint.container_registry_private_endpoint.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}
