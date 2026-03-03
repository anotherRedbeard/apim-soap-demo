targetScope = 'resourceGroup'

@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Name of the API Management instance')
param apimName string

@description('Publisher email address')
param publisherEmail string

@description('Publisher organization name')
param publisherName string

@description('APIM SKU')
@allowed(['BasicV2', 'StandardV2'])
param sku string = 'BasicV2'

module apim 'modules/apim.bicep' = {
  name: 'apim-deployment'
  params: {
    location: location
    apimName: apimName
    publisherEmail: publisherEmail
    publisherName: publisherName
    sku: sku
  }
}

module api 'modules/api.bicep' = {
  name: 'soap-api-deployment'
  params: {
    apimName: apim.outputs.apimName
    gatewayUrl: apim.outputs.gatewayUrl
  }
}

output apimGatewayUrl string = apim.outputs.gatewayUrl
output apimName string = apim.outputs.apimName
output soapEndpoint string = '${apim.outputs.gatewayUrl}/tempconvert'
output wsdlEndpoint string = '${apim.outputs.gatewayUrl}/tempconvert?soapAction=wsdl'
output htmlEndpoint string = '${apim.outputs.gatewayUrl}/tempconvert?soapAction=html'
