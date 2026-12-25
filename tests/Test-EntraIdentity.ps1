
param(
    [Parameter(Mandatory)]
    [string]$Domain
)

$ErrorActionPreference = "Stop"

$identityMap = @(
    @{ User = "john.smith"; Group = "SG-IT-Admins" }
    @{ User = "emily.wilson"; Group = "SG-Cloud-Engineers" }
    @{ User = "sarah.jones"; Group = "SG-HR" }
    @{ User = "david.brown"; Group = "SG-Finance" }
    @{ User = "michael.lee"; Group = "SG-Operations" }
)

$failed = 0

foreach ($entry in $identityMap) {

    $upn = "$($entry.User)@$Domain"

    $user = Get-MgUser -Filter "userPrincipalName eq '$upn'"
    $group = Get-MgGroup -Filter "displayName eq '$($entry.Group)'"

    if (-not $user) {
        Write-Host "FAIL: User missing - $upn" -ForegroundColor Red
        $failed++
        continue
    }

    if (-not $group) {
        Write-Host "FAIL: Group missing - $($entry.Group)" -ForegroundColor Red
        $failed++
        continue
    }

    $membership = Get-MgGroupMember -GroupId $group.Id -All |
        Where-Object { $_.Id -eq $user.Id }

    if ($membership) {
        Write-Host "PASS: $upn -> $($entry.Group)" -ForegroundColor Green
    }
    else {
        Write-Host "FAIL: $upn is not in $($entry.Group)" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`nValidation complete."

if ($failed -eq 0) {
    Write-Host "All identity checks passed." -ForegroundColor Green
}
else {
    Write-Host "$failed identity check(s) failed." -ForegroundColor Red
}
