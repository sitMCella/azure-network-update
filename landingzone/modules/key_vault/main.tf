data "azurerm_client_config" "current" {}

# The Key Vault name must be between 3 and 24 characters.
resource "azurerm_key_vault" "key_vault" {
  name                       = "kv-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = false
  soft_delete_retention_days = 7
  tags                       = var.tags

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
    ip_rules       = var.allowed_public_ip_address_ranges
  }
}

resource "azurerm_private_endpoint" "key_vault_private_endpoint" {
  name                          = "pe-kv-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  subnet_id                     = var.private_endpoint_subnet_id
  custom_network_interface_name = "nic-pe-kv-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  tags                          = var.tags

  private_service_connection {
    name                           = "psc-kv-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
    private_connection_resource_id = azurerm_key_vault.key_vault.id
    subresource_names              = ["vault"]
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

resource "azurerm_role_assignment" "key_vault_administrator" {
  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_role_assignment" "key_vault_secrets_officer" {
  for_each = toset(var.contributor_user_object_ids)

  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = each.value
  principal_type       = "User"
}

resource "azurerm_role_assignment" "key_vault_secrets_user" {
  for_each = var.secrets_user_principal_ids

  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
  principal_type       = "ServicePrincipal"
}

# Send all the Key Vault logs (AuditEvent, AzurePolicyEvaluationDetails) and metrics to the Log Analytics Workspace.
resource "azurerm_monitor_diagnostic_setting" "key_vault_diagnostic_setting" {
  name                       = "diag-kv-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_key_vault.key_vault.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
