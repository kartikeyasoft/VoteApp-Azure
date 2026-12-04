targetScope = 'resourceGroup'

@description('Existing VNet name. It is declared as existing and will not be redeployed.')
param vnetName string

param subnetName string
param subnetPrefix string

resource existingVnet 'Microsoft.Network/virtualNetworks@2024-05-01' existing = {
  name: vnetName
}

resource mysqlSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: existingVnet
  name: subnetName
  properties: {
    addressPrefix: subnetPrefix
    delegations: [
      {
        name: 'mysql-flexible-server-delegation'
        properties: {
          serviceName: 'Microsoft.DBforMySQL/flexibleServers'
        }
      }
    ]
  }
}

output subnetId string = mysqlSubnet.id
