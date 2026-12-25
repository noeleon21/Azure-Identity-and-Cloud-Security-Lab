
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [string]$Domain,

    [Parameter(Mandatory)]
    [guid]$ExpectedTenantId
)

$ErrorActionPreference = "Stop"

# Verify the connected tenant
$context = Get-MgContext

if ($context.TenantId -ne $ExpectedTenantId.ToString()) {
    throw "Connected tenant does not match the supplied expected tenant ID."
}

# Check required permissions
$requiredScopes = @("User.Read.All", "GroupMember.ReadWrite.All")

foreach ($scope in $requiredScopes) {
    if ($scope -notin $context.Scopes) {
        throw "Missing Graph permission: $scope"
    }
}

# Locate the MFA pilot group
$groupName = "SG-CA-MFA-Pilot"

$groups = @(Get-MgGroup `
    -Filter "displayName eq '$groupName'" `
    -Property Id,DisplayName,SecurityEnabled)

if ($groups.Count -ne 1) {
    throw "Expected exactly one MFA pilot group. Found: $($groups.Count)"
}

$group = $groups[0]

if (-not $group.SecurityEnabled) {
    throw "The MFA pilot group is not security-enabled."
}

# Define pilot users
$testUsers = @(
    "john.smith@$Domain",
    "emily.wilson@$Domain",
    "sarah.jones@$Domain",
    "david.brown@$Domain",
    "michael.lee@$Domain"
)

Write-Host "`nMFA Pilot Group: $groupName" -ForegroundColor Cyan

# Retrieve existing members
$members = Get-MgGroupMember -GroupId $group.Id -All
$memberIds = @($members | ForEach-Object { $_.Id })

# Process each user
$results = foreach ($upn in $testUsers) {

    $users = @(Get-MgUser `
        -Filter "userPrincipalName eq '$upn'" `
        -Property Id,DisplayName,UserPrincipalName)

    if ($users.Count -ne 1) {
        throw "Expected exactly one user for $upn. Found: $($users.Count)"
    }

    $user = $users[0]

    if ($memberIds -contains $user.Id) {

        Write-Host "Already a member: $upn" -ForegroundColor Yellow

        [PSCustomObject]@{
            User   = $upn
            Status = "AlreadyMember"
        }

        continue
    }

    if ($PSCmdlet.ShouldProcess($upn, "Add to $groupName")) {

        New-MgGroupMember `
            -GroupId $group.Id `
            -DirectoryObjectId $user.Id `
            -ErrorAction Stop

        $memberIds += $user.Id

        Write-Host "Added successfully: $upn" -ForegroundColor Green

        [PSCustomObject]@{
            User   = $upn
            Status = "Added"
        }
    }
    else {
        [PSCustomObject]@{
            User   = $upn
            Status = "WhatIf"
        }
    }
}

Write-Host "`nMFA Pilot Membership Results" -ForegroundColor Cyan
$results | Format-Table -AutoSize | Out-Host
