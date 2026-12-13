# network

## Introduction

Terraform project for provisioning the Azure resources in the network subscription:
- Virtual Network (hub) with the subnets AzureFirewallSubnet and the Private DNS Resolver inbound/outbound subnets
- Azure Firewall Policy
- Azure Firewall (with Public IP address)
- Azure Firewall Policy network rules, defined in `modules/firewall/main.tf` (all traffic from `internal_address_ranges` to the landingzone and sharedservices Virtual Networks; HTTPS from the landingzone Virtual Network 10.1.0.0/22 to the sharedservices Virtual Network 10.2.0.0/22)
- Public DNS Zone contoso.com
- Private DNS Zone contoso.com (linked to the Virtual Network)
- Private DNS Resolver (inbound and outbound endpoints)
- Log Analytics Workspace, with the diagnostic settings of the hub resources: Virtual Network, Azure Firewall (all logs in the resource-specific tables AZFW*), Firewall Public IP address, VPN Gateway and its Public IP addresses (all logs), public and Private DNS Zones (metrics only). All the resources also send their metrics (AllMetrics)
- Optional (`vpn_gateway_enabled=true`): GatewaySubnet, Route Table of the GatewaySubnet (spoke address spaces to the Azure Firewall), VPN Gateway with Public IP addresses, Local Network Gateways and site-to-site connections (`modules/vpn_gateway`)

The resources are split across four Resource Groups:
- `rg-network-<environment>-<location_abbreviation>-001`: Virtual Network and subnets, VPN Gateway and its related resources
- `rg-firewall-<environment>-<location_abbreviation>-001`: Azure Firewall Policy, Azure Firewall, Firewall Public IP address
- `rg-dns-<environment>-<location_abbreviation>-001`: public DNS Zone, Private DNS Zone, Private DNS Resolver
- `rg-monitor-<environment>-<location_abbreviation>-001`: Log Analytics Workspace

## Requirements

- Terraform (~> 1.6)
- Azure CLI
- Terraform AzureRM provider 5.16.0

## Terraform

### Configuration

- Assign the RBAC roles "Contributor", "User Access Administrator" to the User account on the Subscription level.
- Create the file `terraform.tfvars` with the values for the following Terraform variables:

```sh
subscription_id="<subscription_id>" # ID of the network Azure Subscription
location="<azure_region>" # e.g. "westeurope"
location_abbreviation="<azure_region_abbreviation>" # e.g. "weu"
environment="<environment_name>" # e.g. "test"
workload_name="<workload_name>"
# Optional variables (defaults shown)
# vnet_address_space=["10.0.0.0/22"]
# subnet_firewall_address_prefixes=["10.0.0.0/26"]
# subnet_dns_resolver_inbound_address_prefixes=["10.0.1.0/28"]
# subnet_dns_resolver_outbound_address_prefixes=["10.0.1.16/28"]
# internal_address_ranges=[] # Internal IP address ranges allowed by the Azure Firewall to access the landingzone and sharedservices Virtual Networks e.g. ["192.168.0.0/16"]
# public_dns_zone_names=["contoso.com"]
# private_dns_zone_names=["contoso.com", "privatelink.vaultcore.azure.net", "privatelink.azurecr.io"]
# log_analytics_retention_in_days=30 # between 30 and 730
# log_analytics_daily_quota_gb=-1 # -1 means no daily cap
# vpn_gateway_enabled=false
# subnet_gateway_address_prefixes=["10.0.2.0/27"]
# spoke_address_prefixes=["10.1.0.0/22", "10.2.0.0/22"]
# vpn_gateway_sku="VpnGw1AZ"
# vpn_gateway_public_ip_zones=["1", "2", "3"]
# vpn_gateway_active_active=false
# vpn_gateway_bgp_enabled=false
# vpn_gateway_bgp_asn=65515
# vpn_local_network_gateways={} # e.g. { onprem={ gateway_address="203.0.113.10", address_space=["192.168.0.0/16"] } }, or bgp_asn and bgp_peering_address instead of address_space for BGP
# vpn_connection_shared_keys={} # e.g. { onprem="<pre_shared_key>" }, sensitive
```

Before proceeding with the next sections, open a terminal and login in Azure with Azure CLI using the User account.

### Terraform Project Initialization

```sh
terraform init -reconfigure
```

### Verify the Updates in the Terraform Code

```sh
terraform plan
```

### Apply the Updates from the Terraform Code

```sh
terraform apply -auto-approve
```

### Format Terraform Code

```sh
find . -not -path "*/.terraform/*" -type f -name '*.tf' -print | uniq | xargs -n1 terraform fmt
```

### Destroy Resources

```sh
terraform destroy -auto-approve
```
