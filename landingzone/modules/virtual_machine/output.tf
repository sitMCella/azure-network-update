output "virtual_machine_id" {
  description = "The Resource ID of the Virtual Machine."
  value       = azurerm_linux_virtual_machine.virtual_machine.id
}

output "private_ip_address" {
  description = "The private IP address of the Virtual Machine."
  value       = azurerm_network_interface.network_interface.private_ip_address
}

output "principal_id" {
  description = "The Principal ID of the Virtual Machine system-assigned Managed Identity."
  value       = azurerm_linux_virtual_machine.virtual_machine.identity[0].principal_id
}
