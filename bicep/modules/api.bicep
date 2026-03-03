@description('Name of the existing APIM instance')
param apimName string

@description('APIM gateway URL (e.g. https://myapim.azure-api.net)')
param gatewayUrl string

// Reference the existing APIM instance
resource apim 'Microsoft.ApiManagement/service@2024-05-01' existing = {
  name: apimName
}

// ─── SOAP Pass-Through API (imported from WSDL) ─────────────────────────────
// apiType: 'soap' creates a true SOAP pass-through API. The WSDL import
// auto-creates FahrenheitToCelsius and CelsiusToFahrenheit operations.
resource soapApi 'Microsoft.ApiManagement/service/apis@2024-05-01' = {
  parent: apim
  name: 'tempconvert'
  properties: {
    displayName: 'TempConvert SOAP Service'
    description: 'Temperature conversion SOAP service with WSDL and HTML discovery.'
    path: 'tempconvert'
    protocols: ['https']
    serviceUrl: 'https://www.w3schools.com/xml/tempconvert.asmx'
    apiType: 'soap'
    format: 'wsdl-link'
    value: 'https://www.w3schools.com/xml/tempconvert.asmx?WSDL'
    wsdlSelector: {
      wsdlServiceName: 'TempConvert'
      wsdlEndpointName: 'TempConvertSoap'
    }
    subscriptionRequired: false
  }
}

// ─── SOAP API policy ─────────────────────────────────────────────────────────
resource apiPolicy 'Microsoft.ApiManagement/service/apis/policies@2024-05-01' = {
  parent: soapApi
  name: 'policy'
  properties: {
    format: 'rawxml'
    value: loadTextContent('../../policies/api-policy.xml')
  }
}

// ─── GET WSDL Discovery Operation ────────────────────────────────────────────
resource wsdlOperation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: soapApi
  name: 'get-wsdl'
  properties: {
    displayName: 'Get WSDL'
    method: 'GET'
    urlTemplate: '/?soapAction=wsdl'
    description: 'Returns the WSDL with backend URLs rewritten to the APIM gateway.'
  }
}

resource wsdlPolicy 'Microsoft.ApiManagement/service/apis/operations/policies@2024-05-01' = {
  parent: wsdlOperation
  name: 'policy'
  properties: {
    format: 'rawxml'
    value: replace(loadTextContent('../../policies/wsdl-operation.xml'), '__GATEWAY_URL__', '${gatewayUrl}/tempconvert')
  }
}

// ─── GET HTML Discovery Operation ────────────────────────────────────────────
resource htmlOperation 'Microsoft.ApiManagement/service/apis/operations@2024-05-01' = {
  parent: soapApi
  name: 'get-html'
  properties: {
    displayName: 'Get Service Page'
    method: 'GET'
    urlTemplate: '/?soapAction=html'
    description: 'Returns the HTML discovery page with links rewritten to the APIM gateway.'
  }
}

resource htmlPolicy 'Microsoft.ApiManagement/service/apis/operations/policies@2024-05-01' = {
  parent: htmlOperation
  name: 'policy'
  properties: {
    format: 'rawxml'
    value: replace(loadTextContent('../../policies/html-operation.xml'), '__GATEWAY_URL__', '${gatewayUrl}/tempconvert')
  }
}
