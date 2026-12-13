resource "azurerm_public_ip" "firewall_public_ip" {
  name                = "pip-afw-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall_policy" "firewall_policy" {
  name                = "afwp-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku_tier
  tags                = var.tags
}

resource "azurerm_firewall" "firewall" {
  name                = "afw-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku_name            = "AZFW_VNet"
  sku_tier            = var.sku_tier
  firewall_policy_id  = azurerm_firewall_policy.firewall_policy.id
  tags                = var.tags

  ip_configuration {
    name                 = "ipconfig-afw-${var.environment}-${var.location_abbreviation}-001"
    subnet_id            = var.firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.firewall_public_ip.id
  }
}

# Network rules allowed by the Azure Firewall Policy. All the other traffic is denied.
resource "azurerm_firewall_policy_rule_collection_group" "network_rules" {
  name               = "rcg-network-${var.environment}-${var.location_abbreviation}-001"
  firewall_policy_id = azurerm_firewall_policy.firewall_policy.id
  priority           = 200

  network_rule_collection {
    name     = "rc-network-allow-${var.environment}-${var.location_abbreviation}-001"
    priority = 100
    action   = "Allow"

    # HTTPS from the landingzone Virtual Network to the sharedservices Private Endpoints (Container Registry, Key Vault).
    rule {
      name                  = "allow-landingzone-to-sharedservices-https"
      protocols             = ["TCP"]
      source_addresses      = ["10.1.0.0/22"]
      destination_addresses = ["10.2.0.0/22"]
      destination_ports     = ["443"]
    }

    # HTTPS from the landingzone Virtual Network to Azure Monitor: the Azure Monitor Agent of the Virtual Machine
    # downloads the Data Collection Rules (*.handler.control.monitor.azure.com) and sends the metrics to the
    # Log Analytics Workspace (*.ods.opinsights.azure.com).
    rule {
      name                  = "allow-landingzone-to-azure-monitor"
      protocols             = ["TCP"]
      source_addresses      = ["10.1.0.0/22"]
      destination_addresses = ["AzureMonitor"]
      destination_ports     = ["443"]
    }

    # All the traffic from the internal IP address ranges to the landingzone and the sharedservices Virtual Networks.
    dynamic "rule" {
      for_each = length(var.internal_address_ranges) > 0 ? [1] : []
      content {
        name                  = "allow-internal-to-spokes"
        protocols             = ["Any"]
        source_addresses      = var.internal_address_ranges
        destination_addresses = ["10.1.0.0/22", "10.2.0.0/22"]
        destination_ports     = ["*"]
      }
    }
  }
}

# Azure Firewall logs (network rules, application rules, NAT rules, threat intelligence, DNS proxy, flow trace, ...)
# and metrics sent to the Log Analytics Workspace, in the resource-specific tables (AZFWNetworkRule, AZFWApplicationRule, ...).
resource "azurerm_monitor_diagnostic_setting" "firewall_diagnostic_setting" {
  name                           = "diag-afw-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id             = azurerm_firewall.firewall.id
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# Firewall Public IP address logs (DDoS protection notifications and mitigation reports) and metrics.
resource "azurerm_monitor_diagnostic_setting" "firewall_public_ip_diagnostic_setting" {
  name                       = "diag-pip-afw-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_public_ip.firewall_public_ip.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
