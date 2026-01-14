@description('Location for the App Service Plan')
param location string

@description('Tags to apply to the resource')
param tags object = {}

@description('Name of the App Service Plan')
param planName string

@description('SKU for the App Service Plan')
param sku string = 'B1'

@description('Kind of App Service Plan (linux or windows)')
@allowed(['linux', 'windows'])
param kind string = 'linux'

resource appServicePlan 'Microsoft.Web/serverfarms@2023-01-01' = {
  name: planName
  location: location
  tags: tags
  kind: kind
  sku: {
    name: sku
  }
  properties: {
    reserved: kind == 'linux' ? true : false
  }
}

@description('The resource ID of the App Service Plan')
output id string = appServicePlan.id

@description('The name of the App Service Plan')
output name string = appServicePlan.name
