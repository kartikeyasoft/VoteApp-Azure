targetScope = 'resourceGroup'

param vnetName string

@description('Must end with mysql.database.azure.com.')
param privateDnsZoneName string

param tags object = {}

resource existingVnet 'Microsoft.Network/virtualNetworks@2024-05-01' existing = {
  name: vnetName
}

resource mysqlPrivateDnsZone 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: privateDnsZoneName
  location: 'global'
  tags: tags
}

resource mysqlPrivateDnsVnetLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: mysqlPrivateDnsZone
  name: 'voteapp-vnet-link'
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: existingVnet.id
    }
  }
}

output privateDnsZoneId string = mysqlPrivateDnsZone.id
