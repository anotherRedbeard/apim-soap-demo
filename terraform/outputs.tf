# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  outputs.tf — Output Values                                                ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: output statements at the bottom of main.bicep           ║
# ║                                                                            ║
# ║  Bicep:   output apimGatewayUrl string = apim.outputs.gatewayUrl           ║
# ║  Terraform: output "apim_gateway_url" { value = azurerm_...gateway_url }   ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep outputs are shown after `az deployment group create`              ║
# ║  • Terraform outputs are shown after `terraform apply` and can be          ║
# ║    queried anytime with `terraform output`                                 ║
# ║  • Terraform supports `sensitive = true` to mask output values             ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

output "apim_gateway_url" {
  description = "APIM gateway base URL"
  value       = azurerm_api_management.apim.gateway_url
}

output "apim_name" {
  description = "APIM instance name"
  value       = azurerm_api_management.apim.name
}

output "soap_endpoint" {
  description = "SOAP endpoint (POST with SOAPAction header)"
  value       = "${azurerm_api_management.apim.gateway_url}/tempconvert"
}

output "wsdl_endpoint" {
  description = "WSDL discovery endpoint"
  value       = "${azurerm_api_management.apim.gateway_url}/tempconvert?soapAction=wsdl"
}

output "html_endpoint" {
  description = "HTML discovery page endpoint"
  value       = "${azurerm_api_management.apim.gateway_url}/tempconvert?soapAction=html"
}
