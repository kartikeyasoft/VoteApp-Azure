using '../main.bicep'

param location = 'centralindia'
param projectName = 'voteapp'
param environment = 'dev'
param aksVmSize = 'Standard_D4s_v3'
param aksNodeCount = 1
param aksTier = 'Free'
param tags = {
  project: 'VoteApp'
  environment: 'dev'
  managedBy: 'Bicep'
  purpose: 'Learning'
}
