# VoteApp Azure - Phase 1 (Bicep infrastructure)

This phase provisions the Azure foundation for the VoteApp learning environment in Central India:

- Resource Group (created separately with Azure CLI)
- Virtual Network `10.20.0.0/16`
- AKS subnet `10.20.1.0/24`
- User-assigned managed identity for AKS control plane
- Network Contributor role assignment on the AKS subnet
- Azure Container Registry (Basic SKU, admin user disabled)
- AKS Free control-plane tier with one Linux system node
- Azure CNI Overlay networking
- AcrPull role assignment for the AKS kubelet identity
- OIDC issuer and Workload Identity enabled for later Key Vault integration

> Learning environment only. One AKS system node is not highly available. AKS Free tier has no financially backed control-plane uptime SLA. The node VM, managed disk, load balancer/public IP, ACR and network resources can still incur charges.

## Prerequisites

- Azure subscription with permission to create resource groups, managed identities, role assignments, AKS, ACR and virtual networks.
- Azure CLI and Bicep CLI (`az bicep install`).
- Subscription quota and `Standard_D2s_v5` availability in Central India.

## 1. Login and select subscription

```bash
az login
az account list --output table
az account set --subscription "<SUBSCRIPTION_ID>"
az account show --output table
```

## 2. Register resource providers

```bash
az provider register --namespace Microsoft.ContainerService --wait
az provider register --namespace Microsoft.Network --wait
az provider register --namespace Microsoft.ContainerRegistry --wait
az provider register --namespace Microsoft.ManagedIdentity --wait
az provider register --namespace Microsoft.Authorization --wait
```

## 3. Preflight checks

```bash
az aks get-versions --location centralindia --output table
az vm list-skus --location centralindia --size Standard_D2s_v5 --all --output table
az vm list-usage --location centralindia --output table
```

Confirm that the selected VM size is available and that regional vCPU quota is sufficient. AKS system pools should not use B-series VM sizes; use a supported system-pool SKU with at least 2 vCPUs and 4 GiB memory. If `Standard_D2s_v5` is unavailable in your subscription/region, select another supported non-B-series SKU and pass it as `aksVmSize`.

## 4. Create the resource group

```bash
az group create \
  --name rg-voteapp-dev-centralindia \
  --location centralindia \
  --tags project=VoteApp environment=dev managedBy=Bicep
```

## 5. Validate Bicep

Run from `infrastructure/bicep`:

```bash
az bicep install
az bicep version
az bicep build --file main.bicep
```

## 6. Preview deployment (What-if)

```bash
az deployment group what-if \
  --resource-group rg-voteapp-dev-centralindia \
  --template-file main.bicep \
  --parameters @parameters/dev.bicepparam
```

Review the changes. Do not continue if the preview proposes unexpected changes.

## 7. Deploy

```bash
az deployment group create \
  --name voteapp-phase1 \
  --resource-group rg-voteapp-dev-centralindia \
  --template-file main.bicep \
  --parameters @parameters/dev.bicepparam \
  --mode Incremental
```

Save the deployment outputs:

```bash
az deployment group show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-phase1 \
  --query properties.outputs \
  --output json
```

## 8. Validate Azure resources

```bash
az resource list \
  --resource-group rg-voteapp-dev-centralindia \
  --output table

az network vnet show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-dev-vnet \
  --output table

az network vnet subnet show \
  --resource-group rg-voteapp-dev-centralindia \
  --vnet-name voteapp-dev-vnet \
  --name aks-subnet \
  --output table

az acr list \
  --resource-group rg-voteapp-dev-centralindia \
  --output table

az aks show \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-dev-aks \
  --query '{name:name,location:location,provisioningState:provisioningState,kubernetesVersion:kubernetesVersion,nodeResourceGroup:nodeResourceGroup,oidcIssuer:oidcIssuerProfile.issuerUrl}' \
  --output yaml

az aks nodepool list \
  --resource-group rg-voteapp-dev-centralindia \
  --cluster-name voteapp-dev-aks \
  --output table
```

## 9. Validate ACR pull role assignment

```bash
ACR_ID=$(az acr show --resource-group rg-voteapp-dev-centralindia --name "$(az deployment group show -g rg-voteapp-dev-centralindia -n voteapp-phase1 --query properties.outputs.acrName.value -o tsv)" --query id -o tsv)

KUBELET_OID=$(az aks show -g rg-voteapp-dev-centralindia -n voteapp-dev-aks --query identityProfile.kubeletidentity.objectId -o tsv)

az role assignment list \
  --scope "$ACR_ID" \
  --assignee "$KUBELET_OID" \
  --query '[].{role:roleDefinitionName,principalId:principalId,scope:scope}' \
  --output table
```

Role assignment propagation can take several minutes. The AKS kubelet identity should have `AcrPull` on the registry.

## 10. Connect to AKS and validate

```bash
az aks get-credentials \
  --resource-group rg-voteapp-dev-centralindia \
  --name voteapp-dev-aks \
  --overwrite-existing

kubectl get nodes -o wide
kubectl get namespaces
kubectl get pods -A
kubectl cluster-info
```

Expected result: one node should eventually report `Ready`. Initial provisioning and node readiness can take several minutes.

## 11. Delete lab resources when finished

This deletes every resource in the resource group, including AKS and ACR images. Make sure you do not need anything in the group first.

```bash
az group delete --name rg-voteapp-dev-centralindia --yes --no-wait
```

## Important notes

- This phase does not deploy MySQL, Key Vault, VoteApp, ingress, or Azure DevOps pipelines. Those are subsequent phases.
- ACR uses Basic SKU and has admin access disabled. AKS pulls images through the kubelet managed identity and the `AcrPull` role.
- The AKS control-plane user-assigned identity receives Network Contributor on the AKS subnet before AKS deployment.
- OIDC and Workload Identity are enabled now for the later Key Vault integration.
- The API version and VM SKU should be revalidated against the subscription and current Azure regional availability before deployment.
