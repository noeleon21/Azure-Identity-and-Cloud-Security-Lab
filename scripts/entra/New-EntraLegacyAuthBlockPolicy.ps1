
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [guid]$ExpectedTenantId,

    [Parameter(Mandatory)]
    [guid]$PilotGroupId,

    [Parameter(Mandatory)]
    [guid]$EmergencyGroupId
)

$ErrorActionPreference = "Stop"

$displayName = "CA-Block-Legacy-Authentication-Pilot"

# Verify Microsoft Graph session
$context = Get-MgContext

if (-not $context) {
    throw "No Microsoft Graph session found. Connect to Microsoft Graph first."
}

if ($context.TenantId -ne $ExpectedTenantId.ToString()) {
    throw "Connected tenant does not match the supplied expected tenant ID."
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
            includeGroups = @($PilotGroupId.ToString())
            excludeGroups = @($EmergencyGroupId.ToString())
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
