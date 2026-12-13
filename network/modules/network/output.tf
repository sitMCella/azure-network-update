output "vnet_id" {
  description = "The Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.virtual_network.id
}

output "vnet_name" {
  description = "The name of the Virtual Network."
  value       = azurerm_virtual_network.virtual_network.name
}

output "subnet_firewall_id" {
  description = "The Resource ID of the AzureFirewallSubnet."
  value       = azurerm_subnet.subnet_firewall.id
}

output "subnet_dns_resolver_inbound_id" {
  description = "The Resource ID of the Private DNS Resolver inbound endpoint subnet."
  value       = azurerm_subnet.subnet_dns_resolver_inbound.id
}

output "subnet_dns_resolver_outbound_id" {
  description = "The Resource ID of the Private DNS Resolver outbound endpoint subnet."
  value       = azurerm_subnet.subnet_dns_resolver_outbound.id
}
