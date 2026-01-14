targetScope = 'resourceGroup'

@minLength(1)
@maxLength(64)
@description('Name of the environment that can be used as part of naming resource convention')
param environmentName string

@minLength(1)
@description('Primary location for all resources')
param location string

// Container Registry SKU
@allowed(['Basic', 'Standard', 'Premium'])
@description('Container Registry SKU')
param containerRegistrySku string = 'Basic'

// App Service Plan SKU
@description('App Service Plan SKU')
param appServicePlanSku string = 'B1'

// Cognitive Services (Microsoft Foundry) SKU
@description('Cognitive Services SKU for Microsoft Foundry')
param cognitiveServicesSku string = 'S0'

// Tags
var tags = { 'azd-env-name': environmentName }

// Generate unique token for resource naming
var resourceToken = uniqueString(subscription().id, resourceGroup().id, location, environmentName)

// User-Assigned Managed Identity
module managedIdentity 'modules/managed-identity.bicep' = {
  name: 'managed-identity'
  params: {
    location: location
    tags: tags
    identityName: 'id-${environmentName}-${resourceToken}'
  }
}

// Log Analytics Workspace for Application Insights
module logAnalytics 'modules/log-analytics.bicep' = {
  name: 'log-analytics'
  params: {
    location: location
    tags: tags
    workspaceName: 'log-${environmentName}-${resourceToken}'
  }
}

// Application Insights
module appInsights 'modules/app-insights.bicep' = {
  name: 'app-insights'
  params: {
    location: location
    tags: tags
    appInsightsName: 'appi-${environmentName}-${resourceToken}'
    logAnalyticsWorkspaceId: logAnalytics.outputs.id
  }
}

// Azure Container Registry
module containerRegistry 'modules/container-registry.bicep' = {
  name: 'container-registry'
  params: {
    location: location
    tags: tags
    registryName: 'acr${resourceToken}'
    sku: containerRegistrySku
    managedIdentityPrincipalId: managedIdentity.outputs.principalId
  }
}

// App Service Plan (Linux)
module appServicePlan 'modules/app-service-plan.bicep' = {
  name: 'app-service-plan'
  params: {
    location: location
    tags: tags
    planName: 'plan-${environmentName}-${resourceToken}'
    sku: appServicePlanSku
    kind: 'linux'
  }
}

// App Service (Web App for Containers)
module appService 'modules/app-service.bicep' = {
  name: 'app-service'
  params: {
    location: location
    tags: union(tags, { 'azd-service-name': 'web' })
    appServiceName: 'app-${environmentName}-${resourceToken}'
    appServicePlanId: appServicePlan.outputs.id
    managedIdentityId: managedIdentity.outputs.id
    containerRegistryUrl: containerRegistry.outputs.loginServer
    appInsightsConnectionString: appInsights.outputs.connectionString
    cognitiveServicesEndpoint: cognitiveServices.outputs.endpoint
    logAnalyticsWorkspaceId: logAnalytics.outputs.id
  }
}

// Microsoft Foundry (Cognitive Services)
module cognitiveServices 'modules/cognitive-services.bicep' = {
  name: 'cognitive-services'
  params: {
    location: location
    tags: tags
    accountName: 'cog-${environmentName}-${resourceToken}'
    sku: cognitiveServicesSku
    managedIdentityPrincipalId: managedIdentity.outputs.principalId
  }
}

// Outputs
output AZURE_LOCATION string = location
output AZURE_TENANT_ID string = tenant().tenantId
output AZURE_RESOURCE_GROUP string = resourceGroup().name
output RESOURCE_GROUP_ID string = resourceGroup().id

output AZURE_CONTAINER_REGISTRY_ENDPOINT string = containerRegistry.outputs.loginServer
output AZURE_CONTAINER_REGISTRY_NAME string = containerRegistry.outputs.name

output APPLICATIONINSIGHTS_CONNECTION_STRING string = appInsights.outputs.connectionString
output APPLICATIONINSIGHTS_NAME string = appInsights.outputs.name

output WEB_APP_NAME string = appService.outputs.name
output WEB_APP_URL string = appService.outputs.uri
output WEB_APP_IDENTITY_PRINCIPAL_ID string = managedIdentity.outputs.principalId

output AZURE_OPENAI_ENDPOINT string = cognitiveServices.outputs.endpoint
output AZURE_OPENAI_NAME string = cognitiveServices.outputs.name
