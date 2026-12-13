# landingzone

## Introduction

Terraform project for provisioning the Azure resources in the landingzone subscription:
- Virtual Network with the Virtual Machine subnet and the Key Vault Private Endpoint subnet
- Azure Virtual Machine (Linux, Ubuntu 24.04 LTS)
- Azure Key Vault (RBAC authorization) with Private Endpoint registered in the hub Private DNS Zone privatelink.vaultcore.azure.net
- Virtual Network peering between the landing zone Virtual Network and the hub Virtual Network (both directions)
- Virtual Network DNS servers set to the hub Private DNS Resolver inbound endpoint
- Route tables on the subnets sending all the traffic (0.0.0.0/0) to the hub Azure Firewall
- Network Security Groups on the subnets allowing the inbound traffic only from `allowed_inbound_address_prefixes` (plus HTTPS from the Virtual Machine subnet to the Key Vault Private Endpoint subnet)
- RBAC role "Key Vault Secrets User" on the Key Vault for the Virtual Machine system-assigned Managed Identity
- Log Analytics Workspace receiving the Key Vault diagnostic logs (category group allLogs: AuditEvent, AzurePolicyEvaluationDetails) and metrics (AllMetrics)
- Virtual Machine metrics in the Log Analytics Workspace: guest OS performance counters (VM Insights: CPU, memory, logical disks, network, table InsightsMetrics) collected by the Azure Monitor Agent through a Data Collection Rule, and platform metrics (AllMetrics, table AzureMetrics) through a diagnostic setting. The Azure Firewall must allow HTTPS from the landingzone Virtual Network to the service tag AzureMonitor (rule `allow-landingzone-to-azure-monitor` in the network project)

The resources are split across three Resource Groups:
- `rg-network-<environment>-<location_abbreviation>-001`: Virtual Network and subnets
- `rg-vm-<environment>-<location_abbreviation>-001`: Azure Virtual Machine (with network interface and OS disk), Azure Key Vault and its Private Endpoint, Data Collection Rule of the Virtual Machine metrics
- `rg-monitor-<environment>-<location_abbreviation>-001`: Log Analytics Workspace

## Requirements

- Terraform (~> 1.6)
- Azure CLI
- Terraform AzureRM provider 5.16.0

## Terraform

### Configuration

- Assign the RBAC roles "Contributor", "User Access Administrator" to the User account on the Subscription level.
- Assign the RBAC roles "Reader" on the network Subscription, "Network Contributor" on the hub Resource Group `rg-network-<environment>-<location_abbreviation>-001` and "Private DNS Zone Contributor" on the hub Resource Group `rg-dns-<environment>-<location_abbreviation>-001` to the User account in the network Subscription.
- Deploy the network Terraform project first: this project reads the hub Virtual Network, the Azure Firewall, the Private DNS Resolver and the Private DNS Zone privatelink.vaultcore.azure.net from the network Subscription. The hub resources must use the same `environment` and `location_abbreviation` as this project.
- Create the file `terraform.tfvars` with the values for the following Terraform variables:

```sh
subscription_id="<subscription_id>" # ID of the landingzone Azure Subscription
network_subscription_id="<network_subscription_id>" # ID of the network (hub) Azure Subscription
network_workload_name="<network_workload_name>" # workload_name used in the network Terraform project
location="<azure_region>" # e.g. "westeurope"
location_abbreviation="<azure_region_abbreviation>" # e.g. "weu"
environment="<environment_name>" # e.g. "test"
workload_name="<workload_name>"
vm_admin_ssh_public_key="<ssh_public_key>" # SSH public key of the Virtual Machine administrator
allowed_public_ip_address_ranges=[<list_of_allowed_ip_address_ranges>] # Public IP Address ranges allowed to access the Key Vault e.g. "1.2.3.4/32"
# Optional variables (defaults shown)
# allowed_inbound_address_prefixes=[] # IP address ranges allowed to send inbound traffic to the subnets e.g. ["10.0.0.0/22"]
# vm_login_user_object_ids=[] # Object IDs of the Entra ID users assigned the role "Virtual Machine User Login" on the Virtual Machine e.g. ["00000000-0000-0000-0000-000000000000"]
# key_vault_contributor_user_object_ids=[] # Object IDs of the Entra ID users assigned the role "Key Vault Secrets Officer" on the Key Vault e.g. ["00000000-0000-0000-0000-000000000000"]
# vnet_address_space=["10.1.0.0/22"]
# subnet_vm_address_prefixes=["10.1.0.0/24"]
# subnet_keyvault_address_prefixes=["10.1.1.0/27"]
# vm_size="Standard_B2s"
# vm_admin_username="azureuser"
# log_analytics_retention_in_days=30 # between 30 and 730
# log_analytics_daily_quota_gb=-1 # -1 means no daily cap
# vm_metrics_sampling_frequency_in_seconds=60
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
