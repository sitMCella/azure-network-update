# Azure Network Update

Terraform projects for a hub-and-spoke network across three Azure Subscriptions.

| Project | Subscription | Resources |
|---|---|---|
| [network](network/README.md) | network (hub) | Virtual Network, Log Analytics Workspace, Azure Firewall Policy and network rules, Azure Firewall, optional VPN Gateway with GatewaySubnet Route Table and site-to-site connections, public DNS Zone contoso.com, Private DNS Zones (contoso.com, privatelink.vaultcore.azure.net, privatelink.azurecr.io), Private DNS Resolver |
| [landingzone](landingzone/README.md) | landingzone (spoke) | Virtual Network, Azure Virtual Machine, Azure Key Vault with Private Endpoint and diagnostic settings, Log Analytics Workspace, Route Tables, Network Security Groups, peering with the hub |
| [sharedservices](sharedservices/README.md) | sharedservices (spoke) | Virtual Network, Log Analytics Workspace, Azure Container Registry with Private Endpoint, Azure Key Vault for the TLS certificates with Private Endpoint, Route Tables, Network Security Groups, peering with the hub |

Each project has its own Terraform state and targets its own Subscription through the `subscription_id` variable. The spoke projects use a second `azurerm` provider (`azurerm.network`) to read the hub resources and to create the hub-to-spoke peering in the network Subscription.

## Architecture

| Virtual Network | Default address space | Subnets |
|---|---|---|
| hub (network) | 10.0.0.0/22 | AzureFirewallSubnet 10.0.0.0/26, DNS Resolver inbound 10.0.1.0/28, DNS Resolver outbound 10.0.1.16/28, GatewaySubnet 10.0.2.0/27 (only with `vpn_gateway_enabled`) |
| landingzone | 10.1.0.0/22 | Virtual Machine 10.1.0.0/24, Key Vault Private Endpoint 10.1.1.0/27 |
| sharedservices | 10.2.0.0/22 | Container Registry Private Endpoint 10.2.0.0/27, Key Vault Private Endpoint 10.2.0.32/27 |

- **Routing**: every spoke subnet has a Route Table sending `0.0.0.0/0` to the Azure Firewall private IP address. Traffic between the two spokes always crosses the Azure Firewall. Traffic between a spoke and the hub uses the Virtual Network peering directly.
- **Hybrid connectivity** (optional, `vpn_gateway_enabled=true`): a zone-redundant route-based VPN Gateway in the GatewaySubnet with one site-to-site IPsec (IKEv2) connection per entry of `vpn_local_network_gateways`. The GatewaySubnet Route Table sends `spoke_address_prefixes` to the Azure Firewall, so the traffic from the on-premises networks to the spokes is inspected in both directions (the return traffic follows the spoke `0.0.0.0/0` route). The on-premises ranges must be listed in `internal_address_ranges` (firewall rule) and in the spoke `allowed_inbound_address_prefixes` (Network Security Groups).
- **Firewall**: the Azure Firewall denies all the traffic that is not allowed by the network rules defined in `network/modules/firewall/main.tf`. The rules allow:
  - HTTPS (TCP 443) from the landingzone (10.1.0.0/22) to the sharedservices (10.2.0.0/22) Virtual Network.
  - HTTPS (TCP 443) from the landingzone (10.1.0.0/22) to the service tag AzureMonitor (Azure Monitor Agent of the Virtual Machine).
  - All the traffic from `internal_address_ranges` to the landingzone and sharedservices Virtual Networks. The spoke Network Security Groups must also allow these ranges through `allowed_inbound_address_prefixes`.

  All the other Internet access is denied.
- **DNS**: the spoke Virtual Networks use the Private DNS Resolver inbound endpoint as DNS server. The Private DNS Zones are linked to the hub Virtual Network, so the Private Endpoints of the Key Vaults and of the Container Registry resolve to their private IP addresses from every Virtual Network.
- **Network Security Groups**: the spoke subnets accept inbound traffic only from `allowed_inbound_address_prefixes`, plus the Virtual Machine subnet towards the landingzone Key Vault and the landingzone Virtual Network towards the sharedservices Private Endpoints (HTTPS only).

The address spaces are hard-coded in more than one project. When you change the address space of a Virtual Network, update also:
- the network rules in `network/modules/firewall/main.tf`
- `spoke_address_prefixes` in the network project (GatewaySubnet Route Table)
- `landingzone_address_prefixes` in the sharedservices project

## Runbook

### 1. Prerequisites

- Terraform `~> 1.6` (the projects pin the AzureRM provider to `5.16.0`)
- Azure CLI
- Three Azure Subscriptions: network, landingzone, sharedservices
- An SSH key pair for the landingzone Virtual Machine administrator
- The Object IDs of the Microsoft Entra ID users that receive the RBAC roles on the Key Vaults and on the Virtual Machine:

  ```sh
  az ad user show --id <user_principal_name> --query id -o tsv
  ```

### 2. Choose the shared values

The spoke projects find the hub resources by name, so the following values must be the same in the three projects:

| Value | Used as |
|---|---|
| `environment` | `environment` in every project |
| `location` and `location_abbreviation` | `location` and `location_abbreviation` in every project |
| `workload_name` of the network project | `network_workload_name` in the landingzone and sharedservices projects |
| ID of the network Subscription | `subscription_id` in the network project, `network_subscription_id` in the spoke projects |

Name length limits:
- The Key Vault names (`kv-<workload_name>-<environment>-<location_abbreviation>-001` and `kv-tls-<workload_name>-<environment>-<location_abbreviation>-001`) must be at most 24 characters: keep `workload_name` short.
- The Container Registry name (`cr<workload_name><environment><location_abbreviation>001`) must be alphanumeric: do not use hyphens in the sharedservices `workload_name` and `environment`.

### 3. Login with Azure CLI

```sh
az login
az account list --query "[].{name:name, id:id}" -o table
```

### 4. Assign the RBAC roles in the spoke Subscriptions

Assign to the User account running Terraform, on the landingzone and on the sharedservices Subscriptions:
- Contributor
- User Access Administrator (the projects create RBAC role assignments)

```sh
for SUBSCRIPTION_ID in <landingzone_subscription_id> <sharedservices_subscription_id>; do
  az role assignment create --assignee <user_principal_name> --role "Contributor" --scope "/subscriptions/${SUBSCRIPTION_ID}"
  az role assignment create --assignee <user_principal_name> --role "User Access Administrator" --scope "/subscriptions/${SUBSCRIPTION_ID}"
done
```

### 5. Provision the network (hub) project

Assign to the User account the roles Contributor and User Access Administrator on the network Subscription, then create `network/terraform.tfvars`:

```sh
subscription_id="<network_subscription_id>"
location="westeurope"
location_abbreviation="weu"
environment="test"
workload_name="hub"
# Optional (defaults shown in network/README.md):
# internal_address_ranges=["<internal_ip_address_range>"] # e.g. on-premises ranges allowed to access the spokes
# public_dns_zone_names=["contoso.com"]
# private_dns_zone_names=["contoso.com", "privatelink.vaultcore.azure.net", "privatelink.azurecr.io"]
# Optional hybrid connectivity (site-to-site VPN):
# vpn_gateway_enabled=true
# vpn_local_network_gateways={ onprem={ gateway_address="<on_premises_vpn_device_public_ip>", address_space=["<on_premises_ip_address_range>"] } }
# vpn_connection_shared_keys={ onprem="<pre_shared_key>" } # sensitive: prefer the TF_VAR_vpn_connection_shared_keys environment variable
```

The VPN Gateway takes 30-45 minutes to create. After the apply, configure the on-premises VPN device with the addresses returned by `terraform output vpn_gateway_public_ip_addresses`, the same pre-shared key, IKEv2, and the hub and spoke address spaces as remote ranges.

```sh
cd network
terraform init -reconfigure
terraform plan -out tfplan
terraform apply tfplan
terraform output
cd ..
```

The network project must be applied before the spoke projects: they read the hub Virtual Network, the Azure Firewall, the Private DNS Resolver and the Private DNS Zones during the plan.

### 6. Delegate the public DNS Zone

Configure at the domain registrar of contoso.com the name servers returned by:

```sh
terraform -chdir=network output public_dns_zone_name_servers
```

### 7. Assign the RBAC roles in the network Subscription for the spoke deployments

The spoke projects read and change hub resources. If the User account running the spoke projects is not already Contributor on the network Subscription, assign these roles after step 5 (the Resource Groups must exist):

| Role | Scope | Why |
|---|---|---|
| Reader | network Subscription | Read the Azure Firewall, the Private DNS Resolver and the Private DNS Zones |
| Network Contributor | `rg-network-<environment>-<location_abbreviation>-001` | Create the hub-to-spoke Virtual Network peering |
| Private DNS Zone Contributor | `rg-dns-<environment>-<location_abbreviation>-001` | Register the Private Endpoint records in the Private DNS Zones |

```sh
NETWORK_SUBSCRIPTION_ID="<network_subscription_id>"
az role assignment create --assignee <user_principal_name> --role "Reader" \
  --scope "/subscriptions/${NETWORK_SUBSCRIPTION_ID}"
az role assignment create --assignee <user_principal_name> --role "Network Contributor" \
  --scope "/subscriptions/${NETWORK_SUBSCRIPTION_ID}/resourceGroups/rg-network-<environment>-<location_abbreviation>-001"
az role assignment create --assignee <user_principal_name> --role "Private DNS Zone Contributor" \
  --scope "/subscriptions/${NETWORK_SUBSCRIPTION_ID}/resourceGroups/rg-dns-<environment>-<location_abbreviation>-001"
```

### 8. Provision the sharedservices project

Create `sharedservices/terraform.tfvars`:

```sh
subscription_id="<sharedservices_subscription_id>"
network_subscription_id="<network_subscription_id>"
network_workload_name="hub"
location="westeurope"
location_abbreviation="weu"
environment="test"
workload_name="shared"
allowed_public_ip_address_ranges=["<operator_public_ip>/32"] # public access to the Key Vault and the Container Registry
# Optional:
# allowed_inbound_address_prefixes=[]                    # ranges allowed to reach the Private Endpoints (HTTPS), e.g. the network internal_address_ranges
# landingzone_address_prefixes=["10.1.0.0/22"]
# tls_certificates_contributor_user_object_ids=["<object_id>"] # role Key Vault Certificates Officer
```

```sh
cd sharedservices
terraform init -reconfigure
terraform plan -out tfplan
terraform apply tfplan
terraform output
cd ..
```

### 9. Provision the landingzone project

Create `landingzone/terraform.tfvars`:

```sh
subscription_id="<landingzone_subscription_id>"
network_subscription_id="<network_subscription_id>"
network_workload_name="hub"
location="westeurope"
location_abbreviation="weu"
environment="test"
workload_name="lz"
vm_admin_ssh_public_key="<ssh_public_key>"
allowed_public_ip_address_ranges=["<operator_public_ip>/32"] # public access to the Key Vault
# Optional:
# allowed_inbound_address_prefixes=[]                     # ranges allowed to reach the subnets, e.g. the network internal_address_ranges
# vm_login_user_object_ids=["<object_id>"]                # role Virtual Machine User Login
# key_vault_contributor_user_object_ids=["<object_id>"]   # role Key Vault Secrets Officer
```

```sh
cd landingzone
terraform init -reconfigure
terraform plan -out tfplan
terraform apply tfplan
terraform output
cd ..
```

The sharedservices and landingzone projects are independent from each other: steps 8 and 9 can run in any order.

### 10. Verify the deployment

Peering state (expected `Connected` for both spokes):

```sh
az network vnet peering list --subscription <network_subscription_id> \
  --resource-group rg-network-<environment>-<location_abbreviation>-001 \
  --vnet-name vnet-<network_workload_name>-<environment>-<location_abbreviation>-001 \
  --query "[].{name:name, state:peeringState}" -o table
```

Effective routes of the Virtual Machine (expected `0.0.0.0/0` with next hop `VirtualAppliance` and the Azure Firewall private IP address):

```sh
az network nic show-effective-route-table --subscription <landingzone_subscription_id> \
  --resource-group rg-vm-<environment>-<location_abbreviation>-001 \
  --name nic-vm-<workload_name>-<environment>-<location_abbreviation>-001 -o table
```

DNS resolution and connectivity from the Virtual Machine. The Virtual Machine has no public IP address: use Run Command, which does not need network access to the Virtual Machine. The Key Vault and the Container Registry names must resolve to private IP addresses (10.1.1.x and 10.2.0.x):

```sh
az vm run-command invoke --subscription <landingzone_subscription_id> \
  --resource-group rg-vm-<environment>-<location_abbreviation>-001 \
  --name vm-<workload_name>-<environment>-<location_abbreviation>-001 \
  --command-id RunShellScript --scripts '
    nslookup kv-<workload_name>-<environment>-<location_abbreviation>-001.vault.azure.net
    nslookup kv-tls-<sharedservices_workload_name>-<environment>-<location_abbreviation>-001.vault.azure.net
    nslookup cr<sharedservices_workload_name><environment><location_abbreviation>001.azurecr.io
    curl -s -o /dev/null -w "acr: %{http_code}\n" https://cr<sharedservices_workload_name><environment><location_abbreviation>001.azurecr.io/v2/
  '
```

Virtual Machine metrics in the landingzone Log Analytics Workspace (first data after about 10 minutes):

```sh
az monitor log-analytics query \
  --workspace $(az monitor log-analytics workspace show --subscription <landingzone_subscription_id> \
    --resource-group rg-monitor-<environment>-<location_abbreviation>-001 \
    --workspace-name log-<workload_name>-<environment>-<location_abbreviation>-001 --query customerId -o tsv) \
  --analytics-query "InsightsMetrics | where TimeGenerated > ago(30m) | summarize count() by Namespace, Name" -o table
```

Azure Firewall logs in the network Log Analytics Workspace (denied and allowed flows of the network rules):

```sh
az monitor log-analytics query \
  --workspace $(az monitor log-analytics workspace show --subscription <network_subscription_id> \
    --resource-group rg-monitor-<environment>-<location_abbreviation>-001 \
    --workspace-name log-<network_workload_name>-<environment>-<location_abbreviation>-001 --query customerId -o tsv) \
  --analytics-query "AZFWNetworkRule | where TimeGenerated > ago(1h) | summarize count() by SourceIp, DestinationIp, DestinationPort, Action" -o table
```

Secret retrieval from the landingzone Key Vault with the Virtual Machine Managed Identity. Create a test secret first (your public IP address must be in `allowed_public_ip_address_ranges`):

```sh
az keyvault secret set --vault-name kv-<workload_name>-<environment>-<location_abbreviation>-001 --name test-secret --value hello

az vm run-command invoke --subscription <landingzone_subscription_id> \
  --resource-group rg-vm-<environment>-<location_abbreviation>-001 \
  --name vm-<workload_name>-<environment>-<location_abbreviation>-001 \
  --command-id RunShellScript --scripts '
    TOKEN=$(curl -s -H Metadata:true "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net" | python3 -c "import sys, json; print(json.load(sys.stdin)[\"access_token\"])")
    curl -s -H "Authorization: Bearer ${TOKEN}" "https://kv-<workload_name>-<environment>-<location_abbreviation>-001.vault.azure.net/secrets/test-secret?api-version=7.4"
  '
```

### 11. Day-2 operations

- **Change the firewall rules**: edit the network rules in `network/modules/firewall/main.tf` and apply the network project. The Virtual Machine has no Internet access until rules for Internet destinations are added (e.g. OS updates, Microsoft Entra ID login for `az ssh vm`).
- **Add a spoke**: create the spoke project with the same pattern (`hub_peering` module, `azurerm.network` provider, DNS servers set to the Private DNS Resolver, Route Tables to the Azure Firewall), then add its firewall rules in the network project.
- **Format the code**:

  ```sh
  terraform fmt -recursive .
  ```

### 12. Destroy the resources

Destroy the spoke projects first: their hub-to-spoke peerings and Private DNS records live in the network Subscription.

```sh
terraform -chdir=landingzone destroy
terraform -chdir=sharedservices destroy
terraform -chdir=network destroy
```

The TLS certificates Key Vault in sharedservices has purge protection enabled: after the destroy it stays soft-deleted for 90 days, and its name cannot be reused during that period. The landingzone Key Vault stays soft-deleted for 7 days and can be purged:

```sh
az keyvault purge --name kv-<workload_name>-<environment>-<location_abbreviation>-001
```
