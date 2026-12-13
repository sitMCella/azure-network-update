output "public_dns_zone_ids" {
  description = "The Resource IDs of the public DNS Zones, keyed by zone name."
  value       = { for name, zone in azurerm_dns_zone.public_dns_zone : name => zone.id }
}

output "public_dns_zone_name_servers" {
  description = "The name servers of the public DNS Zones, keyed by zone name."
  value       = { for name, zone in azurerm_dns_zone.public_dns_zone : name => zone.name_servers }
}

output "private_dns_zone_ids" {
  description = "The Resource IDs of the Private DNS Zones, keyed by zone name."
  value       = { for name, zone in azurerm_private_dns_zone.private_dns_zone : name => zone.id }
}
