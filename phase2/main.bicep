targetScope = 'resourceGroup'

@description('Azure region. Must match the existing VNet region.')
param location string = 'centralindia'

@description('Existing Phase 1 virtual network name. This template references it; it does not redeploy it.')
param vnetName string = 'voteapp-dev-vnet'

@description('Name of the new delegated subnet for Azure Database for MySQL.')
param mysqlSubnetName string = 'mysql-subnet'

@description('Unused address range inside the existing VNet address space.')
param mysqlSubnetPrefix string = '10.20.2.0/24'

@description('Private DNS zone name. Must end with mysql.database.azure.com.')
param privateDnsZoneName string = 'voteapp.private.mysql.database.azure.com'

@description('Globally unique MySQL Flexible Server name.')
param mysqlServerName string = 'voteapp-mysql-7dim2jokit2oe'

@description('MySQL administrator login. Do not use reserved Azure administrator names.')
param mysqlAdminLogin string = 'voteappadmin'

@secure()
@description('MySQL administrator password. Supply through VOTEAPP_MYSQL_ADMIN_PASSWORD in dev.bicepparam.')
param mysqlAdminPassword string

@description('MySQL Flexible Server SKU. Standard_B1ms is a low-cost Burstable option; verify regional availability.')
param mysqlSkuName string = 'Standard_B1ms'

@description('MySQL storage size in GB.')
@minValue(20)
param mysqlStorageSizeGB int = 32

@description('Backup retention in days.')
@minValue(1)
@maxValue(35)
param backupRetentionDays int = 7

@description('Database to create on the MySQL server.')
param databaseName string = 'mydb'

@description('Resource tags.')
param tags object = {
  application: 'voteapp'
  environment: 'dev'
  managedBy: 'bicep'
  phase: 'phase2'
}

module mysqlNetwork 'modules/mysql-network.bicep' = {
  name: 'voteapp-mysql-network'
  params: {
    vnetName: vnetName
    subnetName: mysqlSubnetName
    subnetPrefix: mysqlSubnetPrefix
  }
}

module mysqlPrivateDns 'modules/mysql-private-dns.bicep' = {
  name: 'voteapp-mysql-private-dns'
  params: {
    vnetName: vnetName
    privateDnsZoneName: privateDnsZoneName
    tags: tags
  }
}

module mysqlServer 'modules/mysql-server.bicep' = {
  name: 'voteapp-mysql-server'
  params: {
    location: location
    mysqlServerName: mysqlServerName
    mysqlAdminLogin: mysqlAdminLogin
    mysqlAdminPassword: mysqlAdminPassword
    mysqlSubnetId: mysqlNetwork.outputs.subnetId
    privateDnsZoneId: mysqlPrivateDns.outputs.privateDnsZoneId
    mysqlSkuName: mysqlSkuName
    mysqlStorageSizeGB: mysqlStorageSizeGB
    backupRetentionDays: backupRetentionDays
    databaseName: databaseName
    tags: tags
  }
}

output mysqlServerName string = mysqlServer.outputs.mysqlServerName
output mysqlServerFqdn string = mysqlServer.outputs.mysqlServerFqdn
output mysqlDatabaseName string = mysqlServer.outputs.databaseName
output mysqlSubnetId string = mysqlNetwork.outputs.subnetId
output privateDnsZoneId string = mysqlPrivateDns.outputs.privateDnsZoneId
