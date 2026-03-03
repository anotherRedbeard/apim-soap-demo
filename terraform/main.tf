# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  main.tf — Provider Configuration & Resource Group                         ║
# ║                                                                            ║
# ║  BICEP EQUIVALENT: targetScope + implicit provider                         ║
# ║                                                                            ║
# ║  KEY DIFFERENCES:                                                          ║
# ║  • Bicep has an implicit Azure provider; Terraform requires explicit       ║
# ║    `provider` and `terraform` blocks with version pinning                  ║
# ║  • Bicep deploys into an existing resource group (targetScope = 'rg');     ║
# ║    Terraform typically creates the resource group as a resource            ║
# ║  • Terraform tracks state in a .tfstate file — this is the BIGGEST        ║
# ║    conceptual difference. Bicep is stateless (ARM compares desired vs      ║
# ║    actual). Terraform compares desired vs its state file.                  ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

# terraform {} block — declares required providers and versions.
# No Bicep equivalent; Bicep always uses the Azure provider implicitly.
terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# provider {} block — configures the Azure provider.
# Bicep has no equivalent — it authenticates via `az` CLI automatically.
# Terraform also uses `az login` credentials by default.
provider "azurerm" {
  features {}

  # Terraform needs a subscription ID. It reads from:
  # 1. This field, 2. ARM_SUBSCRIPTION_ID env var, 3. az CLI default
  # subscription_id = "your-subscription-id"
}

# ╔══════════════════════════════════════════════════════════════════════════════╗
# ║  Resource Group                                                            ║
# ║                                                                            ║
# ║  In Bicep, the RG is created by `az deployment group create` or the       ║
# ║  deploy.sh script before deployment. In Terraform, the RG is just         ║
# ║  another resource in the same config.                                      ║
# ╚══════════════════════════════════════════════════════════════════════════════╝

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}
