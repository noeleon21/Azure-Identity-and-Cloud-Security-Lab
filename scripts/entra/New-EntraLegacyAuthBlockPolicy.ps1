
[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = "Stop"

# Expected P2 lab tenant
$expectedTenantId = "f59a5040-f7d9-4fc7-b7d5-d43ac5e5951b"

# Pilot and emergency access groups
$pilotGroupId = "5be58cf8-0c26-441e-8fd8-76ae9bd49583"
$emergencyGroupId = "b08def36-2e3b-4b3a-bda9-c6ec26b3d527"

$displayName = "CA-Block-Legacy-Authentication-Pilot"

# Verify Microsoft Graph session
$context = Get-MgContext

if (-not $context) {
    throw "No Microsoft Graph session found. Connect to Microsoft Graph first."
}

if ($context.TenantId -ne $expectedTenantId) {
    throw "Wrong tenant. Expected $expectedTenantId but connected to $($context.TenantId)."
}

if ($context.Scopes -notcontains "Policy.ReadWrite.ConditionalAccess") {
    throw "Missing Policy.ReadWrite.ConditionalAccess permission."
}

# Check for duplicate policy
$existing = Invoke-MgGraphRequest -Method GET `
    -Uri "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies"

if ($existing.value | Where-Object { $_.displayName -eq $displayName }) {
    throw "A policy named '$displayName' already exists."
}

# Configure report-only legacy authentication blocking policy
$body = @{
    displayName = $displayName
    state = "enabledForReportingButNotEnforced"
    conditions = @{
        users = @{
            includeGroups = @($pilotGroupId)
            excludeGroups = @($emergencyGroupId)
        }
        applications = @{
            includeApplications = @("All")
        }
        clientAppTypes = @(
            "exchangeActiveSync",
            "other"
        )
    }
    grantControls = @{
        operator = "OR"
        builtInControls = @("block")
    }
} | ConvertTo-Json -Depth 10

if ($PSCmdlet.ShouldProcess($displayName, "Create report-only Conditional Access policy")) {
    Invoke-MgGraphRequest -Method POST `
        -Uri "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies" `
        -Body $body `
        -ContentType "application/json"

    Write-Host "Legacy authentication pilot policy created." -ForegroundColor Green
}
