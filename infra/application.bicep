param location string = resourceGroup().location
param appName string
param serviceName string
param environmentName string
param identityId string
param registryServer string
param image string
param targetPort int = 8080
param environmentVariables array = []
@secure()
param secretValues object = {}
param readyPath string = '/health/ready'
param livePath string = '/health/live'
param minReplicas int = 0

resource environment 'Microsoft.App/managedEnvironments@2026-07-01' existing = {
  name: environmentName
}

resource app 'Microsoft.App/containerApps@2026-07-01' = {
  name: appName
  location: location
  tags: { workload: 'bcldb-workshop', purpose: 'synthetic-training' }
  identity: { type: 'UserAssigned', userAssignedIdentities: { '${identityId}': {} } }
  properties: {
    environmentId: environment.id
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: { external: true, targetPort: targetPort, allowInsecure: false, transport: 'auto' }
      registries: [{ server: registryServer, identity: identityId }]
      secrets: [for secret in items(secretValues): { name: secret.key, value: secret.value }]
    }
    template: {
      containers: [{
        name: serviceName
        image: image
        env: environmentVariables
        resources: { cpu: json('0.5'), memory: '1Gi' }
        probes: [
          { type: 'Startup', httpGet: { path: livePath, port: targetPort }, initialDelaySeconds: 5, periodSeconds: 5, timeoutSeconds: 3, failureThreshold: 60 }
          { type: 'Liveness', httpGet: { path: livePath, port: targetPort }, periodSeconds: 30, timeoutSeconds: 5, failureThreshold: 3 }
          { type: 'Readiness', httpGet: { path: readyPath, port: targetPort }, periodSeconds: 10, timeoutSeconds: 5, failureThreshold: 3 }
        ]
      }]
      scale: {
        minReplicas: minReplicas
        maxReplicas: 2
        rules: [{ name: 'http', http: { metadata: { concurrentRequests: '30' } } }]
      }
    }
  }
}

output url string = 'https://${app.properties.configuration.ingress.fqdn}'
output revision string = app.properties.latestRevisionName
