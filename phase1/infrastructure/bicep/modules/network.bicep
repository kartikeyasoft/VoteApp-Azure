param location string
param vnetName string
param tags object = {}

resource vnet 'Microsoft.Network/virtualNetworks@2025-01-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.20.0.0/16'
      ]
    }
  }

  resource aksSubnet 'subnets' = {
    name: 'aks-subnet'
    properties: {
      addressPrefix: '10.20.1.0/24'
    }
  }
}

output vnetName string = vnet.name
output vnetId string = vnet.id
output subnetId string = vnet::aksSubnet.id
