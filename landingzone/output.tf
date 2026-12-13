output "vnet_id" {
  description = "The Resource ID of the landing zone Virtual Network."
  value       = module.virtual_network.vnet_id
}

output "vm_private_ip_address" {
  description = "The private IP address of the Virtual Machine."
  value       = module.virtual_machine.private_ip_address
}

output "key_vault_uri" {
  description = "The URI of the Azure Key Vault."
  value       = module.key_vault.key_vault_uri
}

output "key_vault_private_endpoint_ip_address" {
  description = "The private IP address of the Key Vault Private Endpoint."
  value       = module.key_vault.private_endpoint_ip_address
}

output "log_analytics_workspace_id" {
  description = "The Resource ID of the Log Analytics Workspace."
  value       = module.log_analytics.log_analytics_workspace_id
}
