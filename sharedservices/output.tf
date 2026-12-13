output "vnet_id" {
  description = "The Resource ID of the shared services Virtual Network."
  value       = module.virtual_network.vnet_id
}

output "container_registry_login_server" {
  description = "The login server of the Azure Container Registry."
  value       = module.container_registry.login_server
}

output "key_vault_uri" {
  description = "The URI of the Azure Key Vault for the TLS certificates."
  value       = module.tls_certificates_key_vault.key_vault_uri
}

output "container_registry_private_endpoint_ip_addresses" {
  description = "The private IP addresses of the Container Registry Private Endpoint, keyed by FQDN."
  value       = module.container_registry.private_endpoint_ip_addresses
}

output "key_vault_private_endpoint_ip_address" {
  description = "The private IP address of the TLS certificates Key Vault Private Endpoint."
  value       = module.tls_certificates_key_vault.private_endpoint_ip_address
}

output "log_analytics_workspace_id" {
  description = "The Resource ID of the Log Analytics Workspace."
  value       = module.log_analytics.log_analytics_workspace_id
}
