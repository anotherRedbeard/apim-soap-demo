# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  terraform.tfvars — Variable Values                                        ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: bicepparam/main.bicepparam                              ║
# ║                                                                            ║
# ║  Bicep:     param apimName = 'apim-soap-demo'                             ║
# ║  Terraform: apim_name = "apim-soap-demo"                                  ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep uses `using '../main.bicep'` to link to the template              ║
# ║  • Terraform auto-loads terraform.tfvars from the working directory        ║
# ║  • You can also use: terraform apply -var-file="prod.tfvars"              ║
# ║  • Or CLI flags: terraform apply -var="apim_name=my-apim"                 ║
# ║  • Or env vars: export TF_VAR_apim_name="my-apim"                        ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

resource_group_name = "rg-apim-soap-demo"
location            = "eastus"
apim_name           = "apim-soap-demo-tf"
publisher_email     = "admin@contoso.com"
publisher_name      = "Contoso"
sku                 = "BasicV2"
