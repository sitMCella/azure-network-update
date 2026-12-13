output "key_vault_id" {
  description = "The Resource ID of the Azure Key Vault."
  value       = azurerm_key_vault.key_vault.id
}

output "key_vault_uri" {
  description = "The URI of the Azure Key Vault for the TLS certificates."
  value       = azurerm_key_vault.key_vault.vault_uri
}

output "private_endpoint_ip_address" {
  description = "The private IP address of the Key Vault Private Endpoint."
  value       = azurerm_private_endpoint.key_vault_private_endpoint.private_service_connection[0].private_ip_address
}
