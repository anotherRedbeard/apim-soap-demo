# APIM SOAP Pass-Through with WSDL & HTML Discovery

This project deploys an Azure API Management instance that proxies the [W3Schools TempConvert](https://www.w3schools.com/xml/tempconvert.asmx) SOAP service, including full WSDL and HTML discovery page support — so Visual Studio "Add Service Reference" works using only the APIM gateway URL.

## Architecture

```
Visual Studio / SOAP Client
        │
        ▼
  APIM Gateway (BasicV2) — single SOAP API at /tempconvert
   ├── POST /?soapAction=FahrenheitToCelsius   → SOAP pass-through (from WSDL import)
   ├── POST /?soapAction=CelsiusToFahrenheit   → SOAP pass-through (from WSDL import)
   ├── GET  /?soapAction=wsdl                  → WSDL with URLs rewritten to APIM
   └── GET  /?soapAction=html                  → HTML page with links rewritten
        │
        ▼
  Backend: https://www.w3schools.com/xml/tempconvert.asmx
```

## Prerequisites

- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) (`az`)
- [Bicep CLI](https://learn.microsoft.com/azure/azure-resource-manager/bicep/install) (bundled with Azure CLI) — for Bicep deployments
- [Terraform](https://developer.hashicorp.com/terraform/install) — for Terraform deployments
- An active Azure subscription

## Deploy

1. **Log in to Azure:**

   ```bash
   az login
   ```

2. **Edit parameters** (optional):

   - Bicep: `bicep/bicepparam/main.bicepparam`
   - Terraform: `terraform/terraform.tfvars`

3. **Run the deployment:**

   ```bash
   # Deploy with Bicep (default)
   ./deploy.sh --bicep

   # Deploy with Terraform
   ./deploy.sh --terraform

   # Optionally override resource group and location
   export RESOURCE_GROUP="rg-apim-soap-demo"
   export LOCATION="eastus"
   ./deploy.sh --bicep
   ```

   > ⏱ APIM provisioning typically takes 10–20 minutes for BasicV2.

4. **Tear down:**

   ```bash
   ./deploy.sh --bicep --destroy
   ./deploy.sh --terraform --destroy
   ```

## Test

### WSDL (Browser or curl)

```bash
curl -s "https://<your-apim>.azure-api.net/tempconvert?soapAction=wsdl"
```

Verify that `<soap:address location="...">` points to your APIM gateway URL (`/tempconvert`), **not** `www.w3schools.com`.

### HTML Discovery Page

Open in a browser:

```
https://<your-apim>.azure-api.net/tempconvert?soapAction=html
```

Verify that the "Service Description" and operation links point to the APIM gateway.

### SOAP Request (curl)

**Fahrenheit to Celsius:**

```bash
curl -s -X POST "https://<your-apim>.azure-api.net/tempconvert" \
  -H "Content-Type: text/xml; charset=utf-8" \
  -H "SOAPAction: \"https://www.w3schools.com/xml/FahrenheitToCelsius\"" \
  -d '<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"
               xmlns:tns="https://www.w3schools.com/xml/">
  <soap:Body>
    <tns:FahrenheitToCelsius>
      <tns:Fahrenheit>100</tns:Fahrenheit>
    </tns:FahrenheitToCelsius>
  </soap:Body>
</soap:Envelope>'
```

**Celsius to Fahrenheit:**

```bash
curl -s -X POST "https://<your-apim>.azure-api.net/tempconvert" \
  -H "Content-Type: text/xml; charset=utf-8" \
  -H "SOAPAction: \"https://www.w3schools.com/xml/CelsiusToFahrenheit\"" \
  -d '<?xml version="1.0" encoding="utf-8"?>
<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"
               xmlns:tns="https://www.w3schools.com/xml/">
  <soap:Body>
    <tns:CelsiusToFahrenheit>
      <tns:Celsius>37</tns:Celsius>
    </tns:CelsiusToFahrenheit>
  </soap:Body>
</soap:Envelope>'
```

### Visual Studio — Add Service Reference

1. In Visual Studio, right-click your project → **Add** → **Connected Service** → **Microsoft WCF Web Service Reference Provider**
2. Enter the URI: `https://<your-apim>.azure-api.net/tempconvert?soapAction=wsdl`
3. Click **Go** — Visual Studio should discover the `TempConvert` service
4. Complete the wizard to generate the proxy classes

## File Structure

```
soap-sample/
├── deploy.sh                      # Unified deploy script (--bicep or --terraform)
├── policies/                      # Shared APIM policies (used by both Bicep and Terraform)
│   ├── api-policy.xml
│   ├── wsdl-operation.xml
│   └── html-operation.xml
├── bicep/                         # Bicep IaC
│   ├── main.bicep
│   ├── bicepparam/
│   │   └── main.bicepparam
│   └── modules/
│       ├── apim.bicep
│       └── api.bicep
├── terraform/                     # Terraform IaC (with Bicep→Terraform learning guide)
│   ├── main.tf
│   ├── variables.tf
│   ├── apim.tf
│   ├── api.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   └── README.md
└── README.md                      # This file
```

## How It Works

### SOAP Pass-Through
The SOAP API is imported from the WSDL using `apiType: 'soap'`, creating a true SOAP pass-through API in APIM. Operations (`FahrenheitToCelsius`, `CelsiusToFahrenheit`) are auto-created from the WSDL and route by SOAPAction header.

### WSDL Discovery
A GET operation at `/?soapAction=wsdl` on the same SOAP API fetches the WSDL from the backend and uses `find-and-replace` to rewrite all `<soap:address location>` URLs to point to the APIM gateway.

### HTML Page Discovery
A GET operation at `/?soapAction=html` fetches the `.asmx` HTML page from the backend and rewrites internal links to point to APIM endpoints.

## Cleanup

```bash
# Bicep — deletes the resource group
./deploy.sh --bicep --destroy

# Terraform — destroys all managed resources
./deploy.sh --terraform --destroy
```
