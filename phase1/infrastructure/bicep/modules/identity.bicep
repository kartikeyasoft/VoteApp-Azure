param location string
param identityName string
param tags object = {}

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: identityName
  location: location
  tags: tags
}

output identityName string = identity.name
output identityId string = identity.id
output principalId string = identity.properties.principalId
