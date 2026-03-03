# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  variables.tf — Input Variables                                            ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: Parameters declared with @description and `param`       ║
# ║                                                                            ║
# ║  Bicep:                                                                    ║
# ║    @description('Azure region')                                            ║
# ║    param location string = resourceGroup().location                        ║
# ║                                                                            ║
# ║  Terraform:                                                                ║
# ║    variable "location" {                                                   ║
# ║      description = "Azure region"                                          ║
# ║      type        = string                                                  ║
# ║      default     = "eastus"                                                ║
# ║    }                                                                       ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep infers types; Terraform requires explicit `type`                  ║
# ║  • Bicep uses @allowed for validation; Terraform uses `validation` blocks  ║
# ║  • Bicep params come from .bicepparam files; Terraform uses .tfvars files  ║
# ║  • Terraform has no equivalent of resourceGroup().location — you must      ║
# ║    pass the location explicitly                                            ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
  default     = "rg-apim-soap-demo"
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "eastus"
}

variable "apim_name" {
  description = "Name of the API Management instance"
  type        = string
  default     = "apim-soap-demo"
}

variable "publisher_email" {
  description = "Publisher email address"
  type        = string
  default     = "admin@contoso.com"
}

variable "publisher_name" {
  description = "Publisher organization name"
  type        = string
  default     = "Contoso"
}

# Terraform validation block = Bicep's @allowed decorator
variable "sku" {
  description = "APIM SKU"
  type        = string
  default     = "BasicV2"

  validation {
    condition     = contains(["BasicV2", "StandardV2"], var.sku)
    error_message = "SKU must be BasicV2 or StandardV2."
  }
}
