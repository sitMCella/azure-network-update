output "container_registry_id" {
  description = "The Resource ID of the Azure Container Registry."
  value       = azurerm_container_registry.container_registry.id
}

output "login_server" {
  description = "The login server of the Azure Container Registry."
  value       = azurerm_container_registry.container_registry.login_server
}

output "private_endpoint_ip_addresses" {
  description = "The private IP addresses of the Container Registry Private Endpoint (registry and data endpoints), keyed by FQDN."
  value = {
    for record_set in flatten(azurerm_private_endpoint.container_registry_private_endpoint.private_dns_zone_configs[*].record_sets) :
    record_set.fqdn => record_set.ip_addresses
  }
}
