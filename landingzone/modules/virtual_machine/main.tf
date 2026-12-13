resource "azurerm_network_interface" "network_interface" {
  name                = "nic-vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "virtual_machine" {
  name                  = "vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.network_interface.id]
  tags                  = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    name                 = "osdisk-vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }
}

# The Microsoft Entra ID login extension is required to sign in to the Linux Virtual Machine with Entra ID accounts.
resource "azurerm_virtual_machine_extension" "aad_ssh_login" {
  count = length(var.login_user_object_ids) > 0 ? 1 : 0

  name                       = "AADSSHLoginForLinux"
  virtual_machine_id         = azurerm_linux_virtual_machine.virtual_machine.id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADSSHLoginForLinux"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  tags                       = var.tags
}

resource "azurerm_role_assignment" "virtual_machine_user_login" {
  for_each = toset(var.login_user_object_ids)

  scope                = azurerm_linux_virtual_machine.virtual_machine.id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = each.value
  principal_type       = "User"
}

# Azure Monitor Agent: collects the guest OS performance counters and sends them to the Log Analytics Workspace
# through the Data Collection Rule. It authenticates with the Virtual Machine system-assigned Managed Identity.
resource "azurerm_virtual_machine_extension" "azure_monitor_agent" {
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.virtual_machine.id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
  tags                       = var.tags
}

# Data Collection Rule: VM Insights performance counters (CPU, memory, logical disks, network) stored in the
# InsightsMetrics table of the Log Analytics Workspace.
resource "azurerm_monitor_data_collection_rule" "vm_metrics" {
  name                = "dcr-vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = "Linux"
  description         = "Performance counters of the Virtual Machine vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001 sent to the Log Analytics Workspace."
  tags                = var.tags

  data_sources {
    performance_counter {
      name                          = "VMInsightsPerfCounters"
      streams                       = ["Microsoft-InsightsMetrics"]
      sampling_frequency_in_seconds = var.metrics_sampling_frequency_in_seconds
      counter_specifiers            = ["\\VmInsights\\DetailedMetrics"]
    }
  }

  destinations {
    log_analytics {
      name                  = "log-analytics-workspace"
      workspace_resource_id = var.log_analytics_workspace_id
    }
  }

  data_flow {
    streams      = ["Microsoft-InsightsMetrics"]
    destinations = ["log-analytics-workspace"]
  }
}

resource "azurerm_monitor_data_collection_rule_association" "vm_metrics" {
  name                    = "dcra-vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id      = azurerm_linux_virtual_machine.virtual_machine.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.vm_metrics.id
}

# Platform (host) metrics of the Virtual Machine (e.g. Percentage CPU, Network In/Out, Disk Read/Write) stored in the
# AzureMetrics table of the Log Analytics Workspace. They need no agent.
resource "azurerm_monitor_diagnostic_setting" "vm_diagnostic_setting" {
  name                       = "diag-vm-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  target_resource_id         = azurerm_linux_virtual_machine.virtual_machine.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}
