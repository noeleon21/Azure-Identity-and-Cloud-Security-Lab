
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

# Get the Microsoft Entra ID P2 licence SKU
$p2Sku = Get-MgSubscribedSku -All |
    Where-Object { $_.SkuPartNumber -eq "AAD_PREMIUM_P2" }

if (-not $p2Sku) {
    throw "Microsoft Entra ID P2 licence SKU was not found."
}

Write-Host "`nP2 Trial Licence Inventory" -ForegroundColor Cyan

$p2Sku |
    Select-Object SkuPartNumber, SkuId, ConsumedUnits,
        @{Name="EnabledUnits"; Expression={$_.PrepaidUnits.Enabled}} |
    Format-Table -AutoSize |
    Out-Host

# Test accounts
$testUsers = @(
    "john.smith@noel558.onmicrosoft.com",
    "emily.wilson@noel558.onmicrosoft.com",
    "sarah.jones@noel558.onmicrosoft.com",
    "david.brown@noel558.onmicrosoft.com",
    "michael.lee@noel558.onmicrosoft.com"
)

Write-Host "`nTest User Licence Assignments" -ForegroundColor Cyan

# Collect individual validation results
$results = foreach ($upn in $testUsers) {
    try {
        $licenses = Get-MgUserLicenseDetail -UserId $upn -All -ErrorAction Stop

        $hasP2 = [bool](
            $licenses | Where-Object {
                $_.SkuId.ToString() -eq $p2Sku.SkuId.ToString()
            }
        )

        [PSCustomObject]@{
            UserPrincipalName = $upn
            EntraIDP2Assigned  = $hasP2
            Status             = if ($hasP2) { "PASS" } else { "MISSING" }
            AssignedLicences   = ($licenses.SkuPartNumber -join ", ")
        }
    }
    catch {
        [PSCustomObject]@{
            UserPrincipalName = $upn
            EntraIDP2Assigned  = $false
            Status             = "ERROR"
            AssignedLicences   = $_.Exception.Message
        }
    }
}

# Explicitly display the results
$results |
    Format-Table UserPrincipalName, EntraIDP2Assigned, Status, AssignedLicences -AutoSize |
    Out-Host

# Overall result
$failed = @($results | Where-Object { $_.Status -ne "PASS" })

if ($failed.Count -eq 0) {
    Write-Host "`nSUCCESS: All five users have P2 licences." -ForegroundColor Green
}
else {
    Write-Warning "$($failed.Count) account(s) require investigation."
}
