resource "azurerm_virtual_network" "virtual_network" {
  name                = "vnet-${var.workload_name}-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  location            = var.location
  dns_servers         = var.dns_servers
  tags                = var.tags
}

resource "azurerm_subnet" "subnet_vm" {
  name                 = "snet-vm-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = var.subnet_vm_address_prefixes
}

resource "azurerm_subnet" "subnet_keyvault" {
  name                 = "snet-keyvault-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.virtual_network.name
  address_prefixes     = var.subnet_keyvault_address_prefixes

  # Required to apply the Network Security Group and the Route Table to the Private Endpoint traffic.
  private_endpoint_network_policies = "Enabled"
}

# Route tables: send all the traffic of the subnets to the hub Azure Firewall.
resource "azurerm_route_table" "route_table_vm" {
  name                          = "rt-vm-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  bgp_route_propagation_enabled = false
  tags                          = var.tags

  route {
    name                   = "route-default-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "subnet_vm_route_table" {
  subnet_id      = azurerm_subnet.subnet_vm.id
  route_table_id = azurerm_route_table.route_table_vm.id
}

resource "azurerm_route_table" "route_table_keyvault" {
  name                          = "rt-keyvault-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name           = var.resource_group_name
  location                      = var.location
  bgp_route_propagation_enabled = false
  tags                          = var.tags

  route {
    name                   = "route-default-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "subnet_keyvault_route_table" {
  subnet_id      = azurerm_subnet.subnet_keyvault.id
  route_table_id = azurerm_route_table.route_table_keyvault.id
}

# Network Security Groups: allow the inbound traffic only from the allowed IP address ranges.
resource "azurerm_network_security_group" "nsg_vm" {
  name                = "nsg-vm-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_network_security_rule" "nsg_vm_allow_inbound" {
  count = length(var.allowed_inbound_address_prefixes) > 0 ? 1 : 0

  name                         = "AllowInboundFromAllowedAddressPrefixes"
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg_vm.name
  priority                     = 100
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "*"
  source_port_range            = "*"
  destination_port_range       = "*"
  source_address_prefixes      = var.allowed_inbound_address_prefixes
  destination_address_prefixes = var.subnet_vm_address_prefixes
}

resource "azurerm_network_security_rule" "nsg_vm_deny_inbound" {
  name                        = "DenyAllInbound"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_vm.name
  priority                    = 4096
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
}

resource "azurerm_subnet_network_security_group_association" "subnet_vm_nsg" {
  subnet_id                 = azurerm_subnet.subnet_vm.id
  network_security_group_id = azurerm_network_security_group.nsg_vm.id
}

resource "azurerm_network_security_group" "nsg_keyvault" {
  name                = "nsg-keyvault-${var.environment}-${var.location_abbreviation}-001"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

resource "azurerm_network_security_rule" "nsg_keyvault_allow_inbound" {
  count = length(var.allowed_inbound_address_prefixes) > 0 ? 1 : 0

  name                         = "AllowHttpsInboundFromAllowedAddressPrefixes"
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg_keyvault.name
  priority                     = 100
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "443"
  source_address_prefixes      = var.allowed_inbound_address_prefixes
  destination_address_prefixes = var.subnet_keyvault_address_prefixes
}

# Allow the Virtual Machine to retrieve the secrets from the Key Vault Private Endpoint.
resource "azurerm_network_security_rule" "nsg_keyvault_allow_vm_inbound" {
  name                         = "AllowHttpsInboundFromVmSubnet"
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg_keyvault.name
  priority                     = 110
  direction                    = "Inbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "443"
  source_address_prefixes      = var.subnet_vm_address_prefixes
  destination_address_prefixes = var.subnet_keyvault_address_prefixes
}

resource "azurerm_network_security_rule" "nsg_keyvault_deny_inbound" {
  name                        = "DenyAllInbound"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg_keyvault.name
  priority                    = 4096
  direction                   = "Inbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
}

resource "azurerm_subnet_network_security_group_association" "subnet_keyvault_nsg" {
  subnet_id                 = azurerm_subnet.subnet_keyvault.id
  network_security_group_id = azurerm_network_security_group.nsg_keyvault.id
}
