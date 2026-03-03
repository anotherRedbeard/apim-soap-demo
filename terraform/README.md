# Terraform Implementation — Bicep Developer's Guide

This is the **Terraform equivalent** of the Bicep templates in the parent directory. Every file has comments mapping Terraform concepts back to Bicep.

## Quick Start

```bash
cd terraform

# 1. Initialize — downloads the Azure provider plugin
#    (No Bicep equivalent — Bicep provider is built into Azure CLI)
terraform init

# 2. Plan — preview what will be created (like az deployment group what-if)
terraform plan

# 3. Apply — deploy everything (like az deployment group create)
terraform apply

# 4. See outputs anytime (no Bicep equivalent — you'd re-query the deployment)
terraform output

# 5. Destroy everything (like az group delete)
terraform destroy
```

## Bicep → Terraform Cheat Sheet

| Concept | Bicep | Terraform |
|---------|-------|-----------|
| **File extension** | `.bicep` | `.tf` |
| **Parameter file** | `.bicepparam` | `.tfvars` |
| **Parameters** | `param name string` | `variable "name" { type = string }` |
| **Variables** | `var name = 'value'` | `locals { name = "value" }` |
| **Resources** | `resource sym 'Type@version' = {}` | `resource "type" "name" {}` |
| **Outputs** | `output name string = value` | `output "name" { value = ... }` |
| **String interpolation** | `'Hello ${name}'` | `"Hello ${var.name}"` |
| **Reference a resource** | `sym.properties.x` | `type.name.x` |
| **Load a file** | `loadTextContent('file')` | `file("file")` |
| **Allowed values** | `@allowed(['a','b'])` | `validation { condition = contains(...) }` |
| **Modules** | `module m 'path.bicep' = {}` | `module "m" { source = "./path" }` |
| **Existing resource** | `resource x '...' existing = {}` | `data "type" "x" {}` |
| **Dependencies** | Implicit from references | Implicit from references (+ `depends_on`) |
| **Conditional** | `condition ? a : b` | `condition ? a : b` (same!) |
| **Loops** | `[for i in list: ...]` | `for_each = toset(list)` |
| **Deployment scope** | `targetScope = 'rg'` | Resource group is a resource |
| **State tracking** | None (ARM handles it) | `.tfstate` file ← **BIG difference** |

## Key Concepts for Bicep Developers

### 1. State File (the biggest difference)

Bicep is **stateless** — ARM compares your template against what's actually in Azure.

Terraform is **stateful** — it maintains a `terraform.tfstate` file that records what it created. It compares your `.tf` files against this state file, NOT against Azure directly.

**Why this matters:**
- Never delete `terraform.tfstate` — Terraform will think nothing exists and try to recreate everything
- For teams, store state remotely (Azure Storage blob, Terraform Cloud)
- If you change a resource outside Terraform, run `terraform refresh` to sync state

### 2. Init / Plan / Apply Workflow

| Step | Command | What it does | Bicep equivalent |
|------|---------|--------------|------------------|
| **Init** | `terraform init` | Downloads providers | None (built-in) |
| **Plan** | `terraform plan` | Preview changes | `az deployment group what-if` |
| **Apply** | `terraform apply` | Deploy | `az deployment group create` |
| **Destroy** | `terraform destroy` | Delete everything | `az group delete` |
| **Output** | `terraform output` | Show outputs | Re-query deployment |

### 3. File Organization

Bicep uses **modules** (separate `.bicep` files called with `module` keyword).

Terraform loads **all `.tf` files** in the same directory automatically. You split into files for organization, not for scoping. Common pattern:

```
terraform/
├── main.tf          # Provider config, resource group (like targetScope)
├── variables.tf     # All input variables (like Bicep params)
├── apim.tf          # APIM resources (like modules/apim.bicep)
├── api.tf           # API resources (like modules/api.bicep)
├── outputs.tf       # All outputs
├── terraform.tfvars # Values (like .bicepparam)
└── README.md
```

### 4. Resource Naming

Bicep: `resource apim 'Microsoft.ApiManagement/service@2024-05-01'`
- You pick a **symbolic name** (`apim`) and specify the full ARM resource type + API version.

Terraform: `resource "azurerm_api_management" "apim"`
- First string is the **provider resource type** (shorter, snake_case)
- Second string is your **local name** (like Bicep's symbolic name)
- Provider handles API version selection

### 5. Multiple Ways to Set Variables

```bash
# terraform.tfvars (auto-loaded, like .bicepparam)
apim_name = "my-apim"

# Named var file (like having multiple .bicepparam files)
terraform apply -var-file="prod.tfvars"

# CLI flag
terraform apply -var="apim_name=my-apim"

# Environment variable (prefix with TF_VAR_)
export TF_VAR_apim_name="my-apim"
```

### 6. Useful Commands

```bash
terraform fmt              # Auto-format .tf files (like no Bicep equivalent)
terraform validate         # Check syntax without deploying
terraform state list       # See what Terraform is tracking
terraform state show <res> # Inspect a specific resource's state
terraform import <res> <id># Import an existing Azure resource into state
terraform taint <res>      # Mark resource for recreation on next apply
```

## File Mapping

| Bicep | Terraform | Purpose |
|-------|-----------|---------|
| `main.bicep` | `main.tf` | Entry point, provider config |
| `modules/apim.bicep` | `apim.tf` | APIM instance |
| `modules/api.bicep` | `api.tf` | SOAP API + operations + policies |
| `bicepparam/main.bicepparam` | `terraform.tfvars` | Parameter values |
| *(outputs in main.bicep)* | `outputs.tf` | Output values |
| *(params in main.bicep)* | `variables.tf` | Input variables |
| `policies/*.xml` | `policies/*.xml` | **Shared!** Both use the same policy files |
