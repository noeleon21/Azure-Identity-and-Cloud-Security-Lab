$script = @'
#!/bin/bash
set -e

echo "STEP 1: Starting managed identity test"

VAULT_NAME="kv-mi-lab-h3gu5iqmlk6nu"
SECRET_NAME="managed-identity-demo"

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

SECRET_VALUE=$(echo "$SECRET_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin)['value'])")

if [ "$SECRET_VALUE" = "ManagedIdentityLab-Test-Only" ]; then
  echo "SUCCESS: Managed identity authenticated."
  echo "SUCCESS: Key Vault secret retrieved and validated."
else
  echo "FAILURE: Secret validation failed."
  exit 1
fi

unset ACCESS_TOKEN TOKEN_RESPONSE SECRET_RESPONSE SECRET_VALUE
'@

az vm run-command invoke `
  --resource-group rg-managed-identity-lab-australiaeast `
  --name vm-managed-identity-lab `
  --command-id RunShellScript `
  --scripts $script `
  --output json