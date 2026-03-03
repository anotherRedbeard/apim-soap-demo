# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  apim.tf — API Management Instance                                        ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: modules/apim.bicep                                      ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep uses `module` keyword to call a separate .bicep file;             ║
# ║    Terraform puts resources in .tf files in the same directory.            ║
# ║    All .tf files in a directory are loaded automatically.                  ║
# ║  • Terraform has modules too (subdirectories), but for small projects     ║
# ║    you just split into multiple .tf files — simpler than Bicep modules.    ║
# ║  • Resource references: Bicep uses module outputs (apim.outputs.name);     ║
# ║    Terraform uses resource attributes (azurerm_api_management.apim.name)  ║
# ║  • Dependencies: Bicep infers them from references. Terraform does too,    ║
# ║    but you can add explicit `depends_on` if needed.                        ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

resource "azurerm_api_management" "apim" {
  name                = var.apim_name
  location            = azurerm_resource_group.rg.location # ← implicit dependency on RG
  resource_group_name = azurerm_resource_group.rg.name

  publisher_email = var.publisher_email
  publisher_name  = var.publisher_name

  sku_name = "${var.sku}_1" # Terraform format: "BasicV2_1" (sku_capacity)

  # Bicep equivalent:
  #   sku: {
  #     name: sku
  #     capacity: 1
  #   }
}
