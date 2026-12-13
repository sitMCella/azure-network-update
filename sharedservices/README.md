# sharedservices

## Introduction

Terraform project for provisioning the Azure resources in the sharedservices subscription:
- Virtual Network with the Container Registry Private Endpoint subnet and the Key Vault Private Endpoint subnet
- Azure Container Registry (Premium SKU, admin user disabled) with Private Endpoint registered in the hub Private DNS Zone privatelink.azurecr.io
- Azure Key Vault for storing the TLS certificates (RBAC authorization, purge protection enabled) with Private Endpoint registered in the hub Private DNS Zone privatelink.vaultcore.azure.net
- Virtual Network peering between the shared services Virtual Network and the hub Virtual Network (both directions)
- Virtual Network DNS servers set to the hub Private DNS Resolver inbound endpoint
- Route tables on the subnets sending all the traffic (0.0.0.0/0) to the hub Azure Firewall
- Network Security Groups on the subnets allowing the inbound HTTPS traffic only from `allowed_inbound_address_prefixes` and from the landingzone Virtual Network (`landingzone_address_prefixes`)

All the metrics (AllMetrics) of the Virtual Network, the Azure Container Registry, the TLS certificates Key Vault and their Private Endpoints are sent to the Log Analytics Workspace (table AzureMetrics). The Network Security Groups and the Route Tables have no metrics.

The resources are split across four Resource Groups:
- `rg-network-<environment>-<location_abbreviation>-001`: Virtual Network and subnets
- `rg-registry-<environment>-<location_abbreviation>-001`: Azure Container Registry
- `rg-tls-<environment>-<location_abbreviation>-001`: Azure Key Vault for the TLS certificates
- `rg-monitor-<environment>-<location_abbreviation>-001`: Log Analytics Workspace

## Requirements

- Terraform (~> 1.6)
- Azure CLI
- Terraform AzureRM provider 5.16.0

## Terraform

### Configuration

- Assign the RBAC roles "Contributor", "User Access Administrator" to the User account on the Subscription level.
- Assign the RBAC roles "Reader" on the network Subscription, "Network Contributor" on the hub Resource Group `rg-network-<environment>-<location_abbreviation>-001` and "Private DNS Zone Contributor" on the hub Resource Group `rg-dns-<environment>-<location_abbreviation>-001` to the User account in the network Subscription.
- Deploy the network Terraform project first: this project reads the hub Virtual Network, the Azure Firewall, the Private DNS Resolver and the Private DNS Zones privatelink.azurecr.io and privatelink.vaultcore.azure.net from the network Subscription. The hub resources must use the same `environment` and `location_abbreviation` as this project.
- Create the file `terraform.tfvars` with the values for the following Terraform variables:

```sh
subscription_id="<subscription_id>" # ID of the sharedservices Azure Subscription
network_subscription_id="<network_subscription_id>" # ID of the network (hub) Azure Subscription
network_workload_name="<network_workload_name>" # workload_name used in the network Terraform project
location="<azure_region>" # e.g. "westeurope"
location_abbreviation="<azure_region_abbreviation>" # e.g. "weu"
environment="<environment_name>" # e.g. "test"
workload_name="<workload_name>"
allowed_public_ip_address_ranges=[<list_of_allowed_ip_address_ranges>] # Public IP Address ranges allowed to access the Key Vault and the Container Registry e.g. "1.2.3.4/32"
# Optional variables (defaults shown)
# tls_certificates_contributor_user_object_ids=[] # Object IDs of the Entra ID users assigned the role "Key Vault Certificates Officer" on the TLS certificates Key Vault e.g. ["00000000-0000-0000-0000-000000000000"]
# vnet_address_space=["10.2.0.0/22"]
# allowed_inbound_address_prefixes=[] # IP address ranges allowed to send inbound HTTPS traffic to the subnets e.g. ["10.0.0.0/22"]
# landingzone_address_prefixes=["10.1.0.0/22"] # Address space of the landingzone Virtual Network
# subnet_registry_address_prefixes=["10.2.0.0/27"]
# subnet_keyvault_address_prefixes=["10.2.0.32/27"]
# container_registry_sku="Premium"
# log_analytics_retention_in_days=30 # between 30 and 730
# log_analytics_daily_quota_gb=-1 # -1 means no daily cap
```

Before proceeding with the next sections, open a terminal and login in Azure with Azure CLI using the User account.

Note: the Key Vault has purge protection enabled. After `terraform destroy` the Key Vault stays in the soft-deleted state for 90 days and its name cannot be reused during that period.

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
