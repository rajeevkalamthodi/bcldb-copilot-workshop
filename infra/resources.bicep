param location string
param prefix string
param adminObjectId string
param adminPrincipalName string
param bootstrapIp string

var suffix = uniqueString(resourceGroup().id)
var appNames = ['branchflow', 'photoalbum', 'guide']
var commonTags = { workload: 'bcldb-workshop', purpose: 'synthetic-training' }

resource logs 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  name: '${prefix}-logs'
  location: location
  tags: commonTags
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
    workspaceCapping: { dailyQuotaGb: 1 }
  }
}

resource insights 'Microsoft.Insights/components@2020-02-02' = {
  name: '${prefix}-insights'
  location: location
  tags: commonTags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logs.id
    DisableLocalAuth: true
  }
}

resource registry 'Microsoft.ContainerRegistry/registries@2026-11-01' = {
  name: 'cr${replace(prefix, '-', '')}${suffix}'
  location: location
  tags: commonTags
  sku: { name: 'Basic' }
  properties: {
    adminUserEnabled: false
    anonymousPullEnabled: false
    publicNetworkAccess: 'Enabled'
  }
}

resource identities 'Microsoft.ManagedIdentity/userAssignedIdentities@2024-11-30' = [for name in appNames: {
  name: '${prefix}-${name}'
  location: location
  tags: commonTags
}]

resource pulls 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (name, i) in appNames: {
  name: guid(registry.id, identities[i].id, 'AcrPull')
  scope: registry
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7f951dda-4ed3-4680-a7ca-43fe172d538d')
    principalId: identities[i].properties.principalId
    principalType: 'ServicePrincipal'
  }
}]

resource environment 'Microsoft.App/managedEnvironments@2026-07-01' = {
  name: '${prefix}-env'
  location: location
  tags: commonTags
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
    workloadProfiles: [{ name: 'Consumption', workloadProfileType: 'Consumption' }]
  }
}

resource postgres 'Microsoft.DBforPostgreSQL/flexibleServers@2026-10-01' = {
  name: 'pg-${prefix}-${suffix}'
  location: location
  tags: commonTags
  sku: { name: 'Standard_B1ms', tier: 'Burstable' }
  properties: {
    version: '16'
    storage: { storageSizeGB: 32, autoGrow: 'Disabled' }
    backup: { backupRetentionDays: 7, geoRedundantBackup: 'Disabled' }
    highAvailability: { mode: 'Disabled' }
    network: { publicNetworkAccess: 'Enabled' }
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: 'Disabled'
      tenantId: subscription().tenantId
    }
  }
}

resource admin 'Microsoft.DBforPostgreSQL/flexibleServers/administrators@2026-10-01' = {
  parent: postgres
  name: adminObjectId
  properties: {
    principalName: adminPrincipalName
    principalType: 'User'
    tenantId: subscription().tenantId
  }
}

resource bootstrapFirewall 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-10-01' = {
  parent: postgres
  name: 'workshop-bootstrap-operator'
  properties: { startIpAddress: bootstrapIp, endIpAddress: bootstrapIp }
}

resource databases 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-10-01' = [for name in ['branchflow', 'photoalbum']: {
  parent: postgres
  name: name
  properties: { charset: 'UTF8', collation: 'en_US.utf8' }
}]

// Public placeholders establish identities/outbound IPs before private ACR images exist.
// The image deployment module adds the registry link only after AcrPull is verified.
resource apps 'Microsoft.App/containerApps@2026-07-01' = [for (name, i) in appNames: {
  name: '${prefix}-${name}'
  location: location
  tags: commonTags
  identity: { type: 'UserAssigned', userAssignedIdentities: { '${identities[i].id}': {} } }
  properties: {
    environmentId: environment.id
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: { external: true, targetPort: 80, allowInsecure: false, transport: 'auto' }
    }
    template: {
      containers: [{
        name: name
        image: 'mcr.microsoft.com/azuredocs/containerapps-helloworld:latest'
        resources: { cpu: json('0.25'), memory: '0.5Gi' }
      }]
      scale: { minReplicas: 0, maxReplicas: 1 }
    }
  }
}]

output registryName string = registry.name
output registryServer string = registry.properties.loginServer
output environmentName string = environment.name
output postgresName string = postgres.name
output postgresHost string = postgres.properties.fullyQualifiedDomainName
output branchflowIdentity object = {
  id: identities[0].id
  clientId: identities[0].properties.clientId
  principalId: identities[0].properties.principalId
}
output photoalbumIdentity object = {
  id: identities[1].id
  clientId: identities[1].properties.clientId
  principalId: identities[1].properties.principalId
}
output guideIdentity object = {
  id: identities[2].id
  clientId: identities[2].properties.clientId
  principalId: identities[2].properties.principalId
}
