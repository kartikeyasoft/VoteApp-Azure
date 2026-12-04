targetScope = 'resourceGroup'

@description('Azure region. Use the resource group region for all Phase 1 resources.')
param location string = resourceGroup().location

@description('Short project identifier used in resource names.')
@minLength(3)
@maxLength(10)
param projectName string = 'voteapp'

@description('Environment name.')
@allowed([
  'dev'
  'test'
  'qa'
  'prod'
])
param environment string = 'dev'

@description('AKS system node VM size. Must be supported for AKS system pools in the selected region and subscription.')
param aksVmSize string = 'Standard_D2s_v5'

@description('Number of system nodes. One node is suitable only for a disposable learning cluster.')
@minValue(1)
@maxValue(3)
param aksNodeCount int = 1

@description('AKS control-plane pricing tier. Free is intended for learning and non-production use.')
@allowed([
  'Free'
  'Standard'
])
param aksTier string = 'Free'

@description('Tags applied to resources.')
param tags object = {
  project: 'VoteApp'
  environment: environment
  managedBy: 'Bicep'
}

var suffix = uniqueString(subscription().id, resourceGroup().id)
var vnetName = '${projectName}-${environment}-vnet'
var aksName = '${projectName}-${environment}-aks'
var acrName = '${projectName}${suffix}'
var identityName = '${projectName}-${environment}-aks-identity'

module network 'modules/network.bicep' = {
  name: 'deploy-network'
  params: {
    location: location
    vnetName: vnetName
    tags: tags
  }
}

module aksIdentity 'modules/identity.bicep' = {
  name: 'deploy-aks-identity'
  params: {
    location: location
    identityName: identityName
    tags: tags
  }
}

module acr 'modules/acr.bicep' = {
  name: 'deploy-acr'
  params: {
    location: location
    acrName: acrName
    tags: tags
  }
}

// Existing subnet reference is used as the scope for the Network Contributor assignment.
resource existingVnet 'Microsoft.Network/virtualNetworks@2025-01-01' existing = {
  name: vnetName
}

resource aksSubnet 'Microsoft.Network/virtualNetworks/subnets@2025-01-01' existing = {
  parent: existingVnet
  name: 'aks-subnet'
}

var networkContributorRoleId = '4d97b98b-1d4f-4787-a291-c67834d212e7'

// The user-assigned identity needs subnet permissions before AKS is created.
resource aksSubnetNetworkContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceId('Microsoft.Network/virtualNetworks/subnets', vnetName, 'aks-subnet'), identityName, networkContributorRoleId)
  scope: aksSubnet
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', networkContributorRoleId)
    principalId: aksIdentity.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

module aks 'modules/aks.bicep' = {
  name: 'deploy-aks'
  params: {
    location: location
    aksName: aksName
    dnsPrefix: '${projectName}-${environment}-${suffix}'
    aksVmSize: aksVmSize
    nodeCount: aksNodeCount
    aksTier: aksTier
    subnetId: network.outputs.subnetId
    userAssignedIdentityId: aksIdentity.outputs.identityId
    tags: tags
  }
  dependsOn: [
    aksSubnetNetworkContributor
  ]
}

// Grant the AKS kubelet identity permission to pull images from this ACR.
resource existingAcr 'Microsoft.ContainerRegistry/registries@2025-04-01' existing = {
  name: acrName
}

var acrPullRoleId = '7f951dda-4ed3-4680-a7ca-43fe172d538d'

resource aksAcrPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceId('Microsoft.ContainerRegistry/registries', acrName), aksName, acrPullRoleId)
  scope: existingAcr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', acrPullRoleId)
    principalId: aks.outputs.kubeletObjectId
    principalType: 'ServicePrincipal'
  }
}

output resourceGroupName string = resourceGroup().name
output location string = location
output aksName string = aks.outputs.aksName
output aksResourceId string = aks.outputs.aksResourceId
output acrName string = acr.outputs.acrName
output acrLoginServer string = acr.outputs.loginServer
output vnetName string = network.outputs.vnetName
output aksSubnetId string = network.outputs.subnetId
output aksIdentityName string = aksIdentity.outputs.identityName
output aksIdentityPrincipalId string = aksIdentity.outputs.principalId
output kubeletObjectId string = aks.outputs.kubeletObjectId
