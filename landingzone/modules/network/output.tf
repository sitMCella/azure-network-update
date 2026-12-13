output "vnet_id" {
  description = "The Resource ID of the Virtual Network."
  value       = azurerm_virtual_network.virtual_network.id
}

output "vnet_name" {
  description = "The name of the Virtual Network."
  value       = azurerm_virtual_network.virtual_network.name
}

output "subnet_vm_id" {
  description = "The Resource ID of the Virtual Machine subnet."
  value       = azurerm_subnet.subnet_vm.id
}

output "subnet_keyvault_id" {
  description = "The Resource ID of the Key Vault Private Endpoint subnet."
  value       = azurerm_subnet.subnet_keyvault.id
}
