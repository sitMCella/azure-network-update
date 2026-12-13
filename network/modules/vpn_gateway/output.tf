output "vpn_gateway_id" {
  description = "The Resource ID of the VPN Gateway."
  value       = azurerm_virtual_network_gateway.vpn_gateway.id
}

output "public_ip_addresses" {
  description = "The Public IP addresses of the VPN Gateway, to configure on the on-premises VPN devices."
  value       = azurerm_public_ip.gateway_public_ip[*].ip_address
}

output "bgp_peering_addresses" {
  description = "The BGP peering addresses of the VPN Gateway (empty when BGP is disabled)."
  value       = var.bgp_enabled ? flatten(azurerm_virtual_network_gateway.vpn_gateway.bgp_settings[0].peering_addresses[*].default_addresses) : []
}

output "subnet_gateway_id" {
  description = "The Resource ID of the GatewaySubnet."
  value       = azurerm_subnet.subnet_gateway.id
}

output "route_table_gateway_id" {
  description = "The Resource ID of the GatewaySubnet Route Table."
  value       = azurerm_route_table.route_table_gateway.id
}
