# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  api.tf — SOAP API, Operations, and Policies                              ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: modules/api.bicep + policies/*.xml                      ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep uses `parent:` to nest child resources; Terraform uses            ║
# ║    `api_management_name` + `api_name` fields to reference the parent.     ║
# ║  • Bicep: loadTextContent('../policies/file.xml') loads file at compile;   ║
# ║    Terraform: file("${path.module}/../policies/file.xml") loads at plan.  ║
# ║  • Bicep: replace() is a compile-time function;                            ║
# ║    Terraform: replace() works the same way but at plan time.              ║
# ║  • Bicep uses `existing` keyword to reference existing resources;          ║
# ║    Terraform uses `data` blocks (data sources) for the same purpose,      ║
# ║    but here we just reference the resource directly since we create it.    ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# ─── Local values ─────────────────────────────────────────────────────────────
# Bicep equivalent: creating a variable inline like '${gatewayUrl}/tempconvert'
# Terraform uses `locals` for computed values reused across resources.
locals {
  gateway_url      = azurerm_api_management.apim.gateway_url
  tempconvert_url  = "${local.gateway_url}/tempconvert"
  backend_base_url = "https://www.w3schools.com/xml/tempconvert.asmx"
  wsdl_url         = "https://www.w3schools.com/xml/tempconvert.asmx?WSDL"
  policies_path    = "${path.module}/../policies"
}

# ─── SOAP Pass-Through API (imported from WSDL) ──────────────────────────────
#
# Bicep equivalent:
#   resource soapApi 'Microsoft.ApiManagement/service/apis@2024-05-01' = {
#     parent: apim
#     properties: { apiType: 'soap', format: 'wsdl-link', ... }
#   }
#
# Terraform uses a dedicated `import` block inside the resource instead of
# setting format/value/wsdlSelector as top-level properties.
resource "azurerm_api_management_api" "tempconvert" {
  name                = "tempconvert"
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  revision            = "1" # Required in Terraform, not needed in Bicep

  display_name = "TempConvert SOAP Service"
  description  = "Temperature conversion SOAP service with WSDL and HTML discovery."
  path         = "tempconvert"
  protocols    = ["https"]
  service_url  = local.backend_base_url

  api_type = "soap" # Bicep equivalent: apiType: 'soap' — makes this a SOAP pass-through API

  subscription_required = false

  # WSDL import — Bicep equivalent:
  #   format: 'wsdl-link'
  #   value: wsdlUrl
  #   wsdlSelector: { wsdlServiceName: '...', wsdlEndpointName: '...' }
  import {
    content_format = "wsdl-link"
    content_value  = local.wsdl_url

    wsdl_selector {
      service_name  = "TempConvert"
      endpoint_name = "TempConvertSoap"
    }
  }
}

# ─── API-level policy ────────────────────────────────────────────────────────
#
# Bicep: separate child resource with parent: soapApi
# Terraform: separate resource referencing the API by name
resource "azurerm_api_management_api_policy" "tempconvert" {
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  api_name            = azurerm_api_management_api.tempconvert.name

  xml_content = file("${local.policies_path}/api-policy.xml")

  # Bicep equivalent:
  #   properties: {
  #     format: 'rawxml'
  #     value: loadTextContent('../policies/api-policy.xml')
  #   }
}

# ─── GET WSDL Discovery Operation ────────────────────────────────────────────
resource "azurerm_api_management_api_operation" "get_wsdl" {
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  api_name            = azurerm_api_management_api.tempconvert.name

  operation_id = "get-wsdl"
  display_name = "Get WSDL"
  method       = "GET"
  url_template = "/?soapAction=wsdl"
  description  = "Returns the WSDL with backend URLs rewritten to the APIM gateway."
}

resource "azurerm_api_management_api_operation_policy" "get_wsdl" {
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  api_name            = azurerm_api_management_api.tempconvert.name
  operation_id        = azurerm_api_management_api_operation.get_wsdl.operation_id

  # Terraform's replace() works like Bicep's replace() — same concept!
  xml_content = replace(
    file("${local.policies_path}/wsdl-operation.xml"),
    "__GATEWAY_URL__",
    local.tempconvert_url
  )
}

# ─── GET HTML Discovery Operation ────────────────────────────────────────────
resource "azurerm_api_management_api_operation" "get_html" {
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  api_name            = azurerm_api_management_api.tempconvert.name

  operation_id = "get-html"
  display_name = "Get Service Page"
  method       = "GET"
  url_template = "/?soapAction=html"
  description  = "Returns the HTML discovery page with links rewritten to the APIM gateway."
}

resource "azurerm_api_management_api_operation_policy" "get_html" {
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  api_name            = azurerm_api_management_api.tempconvert.name
  operation_id        = azurerm_api_management_api_operation.get_html.operation_id

  xml_content = replace(
    file("${local.policies_path}/html-operation.xml"),
    "__GATEWAY_URL__",
    local.tempconvert_url
  )
}
