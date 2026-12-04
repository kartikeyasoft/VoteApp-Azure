targetScope = 'resourceGroup'

param location string
param mysqlServerName string
param mysqlAdminLogin string

@secure()
param mysqlAdminPassword string

param mysqlSubnetId string
param privateDnsZoneId string
param mysqlSkuName string
param mysqlStorageSizeGB int
param backupRetentionDays int
param databaseName string
param tags object = {}

resource mysqlServer 'Microsoft.DBforMySQL/flexibleServers@2024-12-30' = {
  name: mysqlServerName
  location: location
  sku: {
    name: mysqlSkuName
    tier: 'Burstable'
  }
  properties: {
    administratorLogin: mysqlAdminLogin
    administratorLoginPassword: mysqlAdminPassword
    version: '8.0.21'
    createMode: 'Default'
    backup: {
      backupRetentionDays: backupRetentionDays
      geoRedundantBackup: 'Disabled'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    dataEncryption: {
      type: 'SystemManaged'
    }
    network: {
      delegatedSubnetResourceId: mysqlSubnetId
      privateDnsZoneResourceId: privateDnsZoneId
      publicNetworkAccess: 'Disabled'
    }
    storage: {
      storageSizeGB: mysqlStorageSizeGB
      storageRedundancy: 'LocalRedundancy'
    }
  }
  tags: tags
}

resource mysqlDatabase 'Microsoft.DBforMySQL/flexibleServers/databases@2024-12-30' = {
  parent: mysqlServer
  name: databaseName
  properties: {
    charset: 'utf8mb4'
    collation: 'utf8mb4_unicode_ci'
  }
}

output mysqlServerName string = mysqlServer.name
output mysqlServerFqdn string = '${mysqlServerName}.mysql.database.azure.com'
output databaseName string = mysqlDatabase.name
