#!/usr/bin/env bash
set -uo pipefail

# ── Usage ─────────────────────────────────────────────────────────────────────
usage() {
  echo "Usage: ./deploy.sh [--bicep | --terraform] [--destroy]"
  echo ""
  echo "Options:"
  echo "  --bicep       Deploy using Bicep (default)"
  echo "  --terraform   Deploy using Terraform"
  echo "  --destroy     Tear down all resources"
  echo ""
  echo "Environment variables (optional):"
  echo "  RESOURCE_GROUP  Resource group name (default: rg-apim-soap-demo)"
  echo "  LOCATION        Azure region (default: eastus)"
  return 0 2>/dev/null || exit 0
}

# ── Configuration ─────────────────────────────────────────────────────────────
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-apim-soap-demo}"
LOCATION="${LOCATION:-eastus}"
PROVIDER="bicep"
DESTROY=false

for arg in "$@"; do
  case $arg in
    --bicep)     PROVIDER="bicep" ;;
    --terraform) PROVIDER="terraform" ;;
    --destroy)   DESTROY=true ;;
    --help|-h)   usage ;;
    *)           echo "Unknown option: $arg"; usage ;;
  esac
done

# ── Destroy ───────────────────────────────────────────────────────────────────
if [ "$DESTROY" = true ]; then
  if [ "$PROVIDER" = "terraform" ]; then
    echo "==> Destroying with Terraform..."
    cd terraform
    terraform destroy -auto-approve
  else
    echo "==> Deleting resource group: ${RESOURCE_GROUP}"
    az group delete --name "${RESOURCE_GROUP}" --yes --no-wait
    echo "==> Resource group deletion initiated (runs in background)."
  fi
  return 0 2>/dev/null || exit 0
fi

# ── Deploy with Bicep ─────────────────────────────────────────────────────────
deploy_bicep() {
  echo "==> [Bicep] Creating resource group: ${RESOURCE_GROUP} in ${LOCATION}"
  if ! az group create \
    --name "${RESOURCE_GROUP}" \
    --location "${LOCATION}" \
    --output none; then
    echo "ERROR: Failed to create resource group." >&2
    return 1 2>/dev/null || exit 1
  fi

  echo "==> [Bicep] Deploying (this may take 10-20 minutes for APIM provisioning)..."
  if ! az deployment group create \
    --resource-group "${RESOURCE_GROUP}" \
    --template-file bicep/main.bicep \
    --parameters bicep/bicepparam/main.bicepparam \
    --output json; then
    echo "ERROR: Deployment failed." >&2
    return 1 2>/dev/null || exit 1
  fi

  GATEWAY_URL=$(az deployment group show \
    --resource-group "${RESOURCE_GROUP}" \
    --name main \
    --query "properties.outputs.apimGatewayUrl.value" \
    --output tsv 2>/dev/null || echo "Check Azure Portal for gateway URL")

  print_summary "${GATEWAY_URL}"
}

# ── Deploy with Terraform ─────────────────────────────────────────────────────
deploy_terraform() {
  echo "==> [Terraform] Initializing..."
  cd terraform

  if ! terraform init -input=false; then
    echo "ERROR: Terraform init failed." >&2
    return 1 2>/dev/null || exit 1
  fi

  echo "==> [Terraform] Planning..."
  terraform plan -out=tfplan

  echo "==> [Terraform] Applying (this may take 10-20 minutes for APIM provisioning)..."
  if ! terraform apply tfplan; then
    echo "ERROR: Terraform apply failed." >&2
    rm -f tfplan
    return 1 2>/dev/null || exit 1
  fi
  rm -f tfplan

  GATEWAY_URL=$(terraform output -raw apim_gateway_url 2>/dev/null || echo "Check terraform output for gateway URL")

  print_summary "${GATEWAY_URL}"
}

# ── Summary ───────────────────────────────────────────────────────────────────
print_summary() {
  local gw_url="$1"
  echo ""
  echo "=============================================="
  echo "  APIM SOAP Demo - Deployment Summary"
  echo "=============================================="
  echo "  Provider       : ${PROVIDER}"
  echo "  Resource Group : ${RESOURCE_GROUP}"
  echo "  Gateway URL    : ${gw_url}"
  echo ""
  echo "  Test endpoints:"
  echo "    WSDL     : ${gw_url}/tempconvert?soapAction=wsdl"
  echo "    HTML Page: ${gw_url}/tempconvert?soapAction=html"
  echo "    SOAP     : ${gw_url}/tempconvert  (POST with SOAPAction header)"
  echo ""
  echo "  Visual Studio: Add Service Reference →"
  echo "    ${gw_url}/tempconvert?soapAction=wsdl"
  echo "=============================================="
}

# ── Run ───────────────────────────────────────────────────────────────────────
echo "==> Deploying with: ${PROVIDER}"
if [ "$PROVIDER" = "terraform" ]; then
  deploy_terraform
else
  deploy_bicep
fi
