
[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = "Stop"

$expectedTenantId = "f59a5040-f7d9-4fc7-b7d5-d43ac5e5951b"
$pilotGroupId = "5be58cf8-0c26-441e-8fd8-76ae9bd49583"
$policyName = "CA-MFA-Pilot-Require-MFA"

# Verify tenant
$context = Get-MgContext

if ($context.TenantId -ne $expectedTenantId) {
    throw "Incorrect tenant. Connect to the P2 lab tenant."
}

if ("Policy.ReadWrite.ConditionalAccess" -notin $context.Scopes) {
    throw "Missing Graph permission: Policy.ReadWrite.ConditionalAccess"
}

# Check for duplicate policy
$existing = Invoke-MgGraphRequest -Method GET `
    -Uri "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies"

if ($existing.value | Where-Object { $_.displayName -eq $policyName }) {
    throw "Policy already exists. No duplicate created."
}

# Policy configuration
$body = @{
    displayName = $policyName
    state = "enabledForReportingButNotEnforced"

    conditions = @{
        users = @{
            includeGroups = @($pilotGroupId)
        }

        applications = @{
            includeApplications = @("All")
        }

        clientAppTypes = @("all")
    }

    grantControls = @{
        operator = "OR"
        builtInControls = @("mfa")
    }
}

if ($PSCmdlet.ShouldProcess($policyName, "Create Conditional Access policy in Report-only mode")) {
    $result = Invoke-MgGraphRequest `
        -Method POST `
        -Uri "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies" `
        -Body ($body | ConvertTo-Json -Depth 10) `
        -ContentType "application/json"

    Write-Host "`nPolicy created successfully!" -ForegroundColor Green

    $result | Select-Object id,displayName,state
}
