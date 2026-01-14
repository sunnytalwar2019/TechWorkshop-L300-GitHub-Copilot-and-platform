@description('Location for the Cognitive Services account')
param location string

@description('Tags to apply to the resource')
param tags object = {}

@description('Name of the Cognitive Services account')
param accountName string

@description('SKU for the Cognitive Services account')
param sku string = 'S0'

@description('Principal ID of the managed identity to assign Cognitive Services User role')
param managedIdentityPrincipalId string

resource cognitiveServices 'Microsoft.CognitiveServices/accounts@2023-05-01' = {
  name: accountName
  location: location
  tags: tags
  kind: 'OpenAI'
  sku: {
    name: sku
  }
  properties: {
    customSubDomainName: accountName
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
    }
  }
}

// Role assignment: Cognitive Services User role for managed identity
var cognitiveServicesUserRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'a97b65f3-24c7-4388-baec-2e87135dc908')

resource cognitiveServicesUserRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(cognitiveServices.id, managedIdentityPrincipalId, cognitiveServicesUserRoleId)
  scope: cognitiveServices
  properties: {
    roleDefinitionId: cognitiveServicesUserRoleId
    principalId: managedIdentityPrincipalId
    principalType: 'ServicePrincipal'
  }
}

@description('The resource ID of the Cognitive Services account')
output id string = cognitiveServices.id

@description('The name of the Cognitive Services account')
output name string = cognitiveServices.name

@description('The endpoint URL of the Cognitive Services account')
output endpoint string = cognitiveServices.properties.endpoint
