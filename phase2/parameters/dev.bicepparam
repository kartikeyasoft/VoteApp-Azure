using '../main.bicep'

param location = 'centralindia'

param vnetName = 'voteapp-dev-vnet'
param mysqlSubnetName = 'mysql-subnet'
param mysqlSubnetPrefix = '10.20.2.0/24'

param privateDnsZoneName = 'voteapp.private.mysql.database.azure.com'

param mysqlServerName = 'voteapp-mysql-7dim2jokit2oe'
param mysqlAdminLogin = 'voteappadmin'
param mysqlAdminPassword = readEnvironmentVariable('VOTEAPP_MYSQL_ADMIN_PASSWORD')

param mysqlSkuName = 'Standard_B1ms'
param mysqlStorageSizeGB = 32
param backupRetentionDays = 7
param databaseName = 'mydb'
