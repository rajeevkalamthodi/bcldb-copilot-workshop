targetScope = 'subscription'

@description('A dedicated workshop resource group. Do not reuse a production group.')
param resourceGroupName string
param location string = 'canadacentral'
@minLength(3)
@maxLength(18)
param prefix string
param adminObjectId string
param adminPrincipalName string
@description('Exact public IPv4 for the operator applying the schema. Remove after rehearsal.')
param bootstrapIp string

resource group 'Microsoft.Resources/resourceGroups@2025-04-01' = {
  name: resourceGroupName
  location: location
  tags: {
    workload: 'bcldb-workshop'
    purpose: 'synthetic-training'
    workshopDate: '2026-12-03'
  }
}

module resources 'resources.bicep' = {
  name: '${prefix}-resources'
  scope: group
  params: {
    location: location
    prefix: prefix
    adminObjectId: adminObjectId
    adminPrincipalName: adminPrincipalName
    bootstrapIp: bootstrapIp
  }
}

output resourceGroupName string = group.name
output registryName string = resources.outputs.registryName
output registryServer string = resources.outputs.registryServer
output environmentName string = resources.outputs.environmentName
output postgresName string = resources.outputs.postgresName
output postgresHost string = resources.outputs.postgresHost
output branchflowIdentity object = resources.outputs.branchflowIdentity
output photoalbumIdentity object = resources.outputs.photoalbumIdentity
output guideIdentity object = resources.outputs.guideIdentity
