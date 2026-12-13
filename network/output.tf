output "vnet_id" {
  description = "The Resource ID of the hub Virtual Network."
  value       = module.virtual_network.vnet_id
}

output "firewall_private_ip_address" {
  description = "The private IP address of the Azure Firewall."
  value       = module.firewall.firewall_private_ip_address
}

output "firewall_public_ip_address" {
  description = "The public IP address of the Azure Firewall."
  value       = module.firewall.firewall_public_ip_address
}

output "public_dns_zone_name_servers" {
  description = "The name servers of the public DNS Zones, keyed by zone name."
  value       = module.dns_zones.public_dns_zone_name_servers
}

output "private_dns_zone_ids" {
  description = "The Resource IDs of the Private DNS Zones, keyed by zone name."
  value       = module.dns_zones.private_dns_zone_ids
}

output "dns_resolver_inbound_ip_address" {
  description = "The private IP address of the Private DNS Resolver inbound endpoint."
  value       = module.dns_resolver.inbound_endpoint_ip_address
}

output "vpn_gateway_public_ip_addresses" {
  description = "The Public IP addresses of the VPN Gateway, to configure on the on-premises VPN devices (empty when the VPN Gateway is disabled)."
  value       = var.vpn_gateway_enabled ? module.vpn_gateway[0].public_ip_addresses : []
}

output "vpn_gateway_bgp_peering_addresses" {
  description = "The BGP peering addresses of the VPN Gateway (empty when the VPN Gateway or BGP is disabled)."
  value       = var.vpn_gateway_enabled ? module.vpn_gateway[0].bgp_peering_addresses : []
}

output "log_analytics_workspace_id" {
  description = "The Resource ID of the Log Analytics Workspace."
  value       = module.log_analytics.log_analytics_workspace_id
}
