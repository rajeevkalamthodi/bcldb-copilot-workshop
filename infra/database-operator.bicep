param location string = resourceGroup().location
param prefix string
param environmentName string
param postgresName string
param registryName string
param image string
param databaseName string = 'postgres'
param sqlBase64 string

resource environment 'Microsoft.App/managedEnvironments@2026-07-01' existing = {
  name: environmentName
}
resource postgres 'Microsoft.DBforPostgreSQL/flexibleServers@2026-10-01' existing = {
  name: postgresName
}
resource registry 'Microsoft.ContainerRegistry/registries@2026-11-01' existing = {
  name: registryName
}
resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30' = {
  name: '${prefix}-db-operator'
  location: location
  tags: { workload: 'bcldb-workshop', purpose: 'schema-operator-only' }
}
module administrator 'database-administrator.bicep' = {
  name: '${prefix}-operator-administrator'
  params: {
    postgresName: postgresName
    principalId: identity.properties.principalId
    principalName: identity.name
  }
}
var acrPull = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')
resource pull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(registry.id, identity.id, acrPull)
  scope: registry
  properties: {
    principalId: identity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: acrPull
  }
}
resource job 'Microsoft.App/jobs@2026-07-01' = {
  name: '${prefix}-db-operator'
  location: location
  tags: { workload: 'bcldb-workshop', purpose: 'manual-schema-initialization' }
  identity: { type: 'UserAssigned', userAssignedIdentities: { '${identity.id}': {} } }
  properties: {
    environmentId: environment.id
    workloadProfileName: 'Consumption'
    configuration: {
      triggerType: 'Manual'
      replicaTimeout: 300
      replicaRetryLimit: 0
      manualTriggerConfig: { parallelism: 1, replicaCompletionCount: 1 }
      registries: [{ server: registry.properties.loginServer, identity: identity.id }]
    }
    template: {
      containers: [{
        name: 'database-operator'
        image: image
        resources: { cpu: json('0.25'), memory: '0.5Gi' }
        env: [
          { name: 'AZURE_CLIENT_ID', value: identity.properties.clientId }
          { name: 'PGHOST', value: postgres.properties.fullyQualifiedDomainName }
          { name: 'PGUSER', value: identity.name }
          { name: 'PGDATABASE', value: databaseName }
          { name: 'SQL_BASE64', value: sqlBase64 }
        ]
      }]
    }
  }
  dependsOn: [pull, administrator]
}
output operatorIdentity object = {
  id: identity.id
  clientId: identity.properties.clientId
  principalId: identity.properties.principalId
  roleName: identity.name
}
output jobName string = job.name
