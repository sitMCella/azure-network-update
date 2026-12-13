output "dns_resolver_id" {
  description = "The Resource ID of the Private DNS Resolver."
  value       = azurerm_private_dns_resolver.dns_resolver.id
}

output "inbound_endpoint_ip_address" {
  description = "The private IP address of the inbound endpoint."
  value       = azurerm_private_dns_resolver_inbound_endpoint.inbound_endpoint.ip_configurations[0].private_ip_address
}

output "outbound_endpoint_id" {
  description = "The Resource ID of the outbound endpoint."
  value       = azurerm_private_dns_resolver_outbound_endpoint.outbound_endpoint.id
}
