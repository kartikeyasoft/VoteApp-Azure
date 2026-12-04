# VoteApp – Phase 2: Azure Database for MySQL (Independent Deployment)

This Phase 2 deployment creates Azure Database for MySQL Flexible Server using **private VNet integration**. It is intentionally separated from Phase 1.

## What this deployment creates

1. `mysql-subnet` (`10.20.2.0/24`) in the existing `voteapp-dev-vnet`, delegated to `Microsoft.DBforMySQL/flexibleServers`.
2. Private DNS zone: `voteapp.private.mysql.database.azure.com`.
3. Private DNS VNet link: `voteapp-vnet-link`.
4. MySQL Flexible Server: `voteapp-mysql-7dim2jokit2oe`.
5. Database: `mydb`.

## What this deployment does NOT redeploy or modify

- AKS cluster `voteapp-dev-aks`
- ACR `voteapp7dim2jokit2oe`
- Existing AKS subnet (`10.20.1.0/24`)
- Existing VNet resource configuration
- User-assigned identities
- AKS/ACR role assignments

The VNet is declared as an `existing` resource. Only the new child subnet is deployed under it. The existing AKS subnet is not declared in this Phase 2 template.

## File structure

```text
phase2/
├── main.bicep
├── modules/
│   ├── mysql-network.bicep
│   ├── mysql-private-dns.bicep
│   └── mysql-server.bicep
├── parameters/
│   └── dev.bicepparam
└── README.md
```

## Prerequisites

- Azure CLI logged in: `az login`
- Correct subscription selected.
- Phase 1 resource group and VNet already exist.
- `voteapp-dev-vnet` is in `rg-voteapp-dev-centralindia`, Central India.
- `10.20.2.0/24` is within the VNet address space and does not overlap any existing subnet.
- The MySQL server name is globally unique.
- Confirm `Standard_B1ms` is available for Azure Database for MySQL Flexible Server in Central India and your subscription.

Check the current subscription and VNet:

```bash
az account show --output table

az network vnet show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-dev-vnet \
  --query "{location:location,addressSpace:addressSpace.addressPrefixes,subnets:subnets[].{name:name,prefix:addressPrefix}}" \
  --output json
```

If `10.20.2.0/24` overlaps an existing subnet or is outside the VNet address space, change `mysqlSubnetPrefix` in `parameters/dev.bicepparam` before continuing.

## Set the MySQL password (Git Bash)

Do not place the password in the `.bicepparam` file or commit it to Git.

```bash
read -s -p "Enter MySQL admin password: " VOTEAPP_MYSQL_ADMIN_PASSWORD
echo
export VOTEAPP_MYSQL_ADMIN_PASSWORD
```

Use a strong password that meets Azure Database for MySQL password requirements. The parameter is marked secure and is read from the environment at deployment time.

## Validate Bicep

Run these commands from the `phase2` directory:

```bash
az bicep build --file main.bicep

az deployment group validate \
  --resource-group rg-voteapp-dev-centralindia \
  --parameters parameters/dev.bicepparam
```

## Review What-if BEFORE deployment

```bash
az deployment group what-if \
  --resource-group rg-voteapp-dev-centralindia \
  --parameters parameters/dev.bicepparam
```

### Expected What-if

You should see approximately **5 resources to create**:

- MySQL delegated subnet
- Private DNS zone
- Private DNS VNet link
- MySQL Flexible Server
- MySQL database (`mydb`)

There should be **no modifications** to the AKS cluster, ACR, existing AKS subnet, VNet parent configuration, identities, or role assignments.

**STOP if What-if proposes modifying or deleting any of those existing resources. Do not deploy until the unexpected changes are investigated.**

The subnet may be represented in What-if as a child resource under the existing VNet. That is expected; a full VNet resource update is not.

## Deploy Phase 2

Only after validation succeeds and What-if shows the expected resource changes:

```bash
az deployment group create \
  --name voteapp-phase2-mysql \
  --resource-group rg-voteapp-dev-centralindia \
  --parameters parameters/dev.bicepparam \
  --mode Incremental
```

Clear the password from the current shell after deployment:

```bash
unset VOTEAPP_MYSQL_ADMIN_PASSWORD
```

## Verify resources

```bash
az mysql flexible-server show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-mysql-7dim2jokit2oe \
  --query "{name:name,state:state,version:version,sku:sku.name,fqdn:fullyQualifiedDomainName,publicNetworkAccess:network.publicNetworkAccess}" \
  --output yaml

az mysql flexible-server db show \
  --resource-group rg-voteapp-dev-centralindia \
  --server-name voteapp-mysql-7dim2jokit2oe \
  --database-name mydb \
  --output table

az network vnet subnet show \
  --resource-group rg-voteapp-dev-centralindia \
  --vnet-name voteapp-dev-vnet \
  --name mysql-subnet \
  --query "{name:name,prefix:addressPrefix,delegations:delegations[].serviceName}" \
  --output yaml

az network private-dns zone show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp.private.mysql.database.azure.com \
  --output table
```

## Important connectivity note

Public network access is disabled. The MySQL server is intended to be reached privately from workloads with network connectivity to the VNet, such as your AKS cluster. A laptop outside that VNet will not connect directly unless you configure an approved private connectivity path (for example VPN/ExpressRoute or a jump host).

Use the server FQDN, not a hard-coded private IP, in the application connection configuration.

## Notes

- This is a learning/dev configuration: Burstable `Standard_B1ms`, 32 GB storage, 7-day backup retention, no HA, local storage redundancy.
- SKU availability and pricing can vary by region and subscription. Check availability before deployment.
- MySQL Flexible Server subnet delegation and private DNS integration are required for this private VNet deployment.
- Do not run Phase 1 again just to deploy Phase 2.
