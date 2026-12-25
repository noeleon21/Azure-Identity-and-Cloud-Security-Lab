[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-z0-9][a-z0-9-]{1,22}[a-z0-9]$')]
    [string]$KeyVaultName,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9-]+$')]
    [string]$SecretName,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9._()-]+$')]
    [string]$ResourceGroupName,

    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9._()-]+$')]
    [string]$VmName
)

$script = @'
#!/bin/bash
set -e

echo "STEP 1: Starting managed identity test"

VAULT_NAME="__KEY_VAULT_NAME__"
SECRET_NAME="__SECRET_NAME__"

TOKEN_RESPONSE=$(curl -fsS --noproxy "*" \
  -H "Metadata: true" \
  "http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net")

echo "STEP 2: Managed identity token response received"

ACCESS_TOKEN=$(echo "$TOKEN_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin)['access_token'])")

echo "STEP 3: Access token extracted"

SECRET_RESPONSE=$(curl -fsS \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  "https://${VAULT_NAME}.vault.azure.net/secrets/${SECRET_NAME}?api-version=7.4")

echo "STEP 4: Key Vault returned a response"

if echo "$SECRET_RESPONSE" | python3 -c "import sys,json; value=json.load(sys.stdin).get('value'); sys.exit(0 if isinstance(value,str) else 1)"; then
  echo "SUCCESS: Managed identity authenticated."
  echo "SUCCESS: Key Vault secret retrieved without printing its value."
else
  echo "FAILURE: Key Vault response did not contain a secret value."
  exit 1
fi

unset ACCESS_TOKEN TOKEN_RESPONSE SECRET_RESPONSE
'@

$script = $script.Replace("__KEY_VAULT_NAME__", $KeyVaultName)
$script = $script.Replace("__SECRET_NAME__", $SecretName)

az vm run-command invoke `
  --resource-group $ResourceGroupName `
  --name $VmName `
  --command-id RunShellScript `
  --scripts $script `
  --output json