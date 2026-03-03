@description('Azure region')
param location string

@description('Name of the API Management instance')
param apimName string

@description('Publisher email')
param publisherEmail string

@description('Publisher name')
param publisherName string

@description('APIM SKU')
param sku string

resource apim 'Microsoft.ApiManagement/service@2024-05-01' = {
  name: apimName
  location: location
  sku: {
    name: sku
    capacity: 1
  }
  properties: {
    publisherEmail: publisherEmail
    publisherName: publisherName
  }
}

output apimName string = apim.name
output gatewayUrl string = apim.properties.gatewayUrl
output apimId string = apim.id
