output "firewall_id" {
  description = "The Resource ID of the Azure Firewall."
  value       = azurerm_firewall.firewall.id
}

output "firewall_policy_id" {
  description = "The Resource ID of the Azure Firewall Policy."
  value       = azurerm_firewall_policy.firewall_policy.id
}

output "firewall_private_ip_address" {
  description = "The private IP address of the Azure Firewall."
  value       = azurerm_firewall.firewall.ip_configuration[0].private_ip_address
}

output "firewall_public_ip_address" {
  description = "The public IP address of the Azure Firewall."
  value       = azurerm_public_ip.firewall_public_ip.ip_address
}
