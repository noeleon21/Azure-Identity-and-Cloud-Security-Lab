
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [string]$Domain
)

$ErrorActionPreference = "Stop"

$assignments = @(
    @{
        User  = "john.smith@$domain"
        Group = "SG-IT-Admins"
    },
    @{
        User  = "emily.wilson@$domain"
        Group = "SG-Cloud-Engineers"
    },
    @{
        User  = "sarah.jones@$domain"
        Group = "SG-HR"
    },
    @{
        User  = "david.brown@$domain"
        Group = "SG-Finance"
    },
    @{
        User  = "michael.lee@$domain"
        Group = "SG-Operations"
    }
)

foreach ($assignment in $assignments) {

    Write-Host "`nProcessing: $($assignment.User)" -ForegroundColor Cyan

    $user = Get-MgUser `
        -Filter "userPrincipalName eq '$($assignment.User)'" `
        -Property Id, UserPrincipalName

    if (-not $user) {
        Write-Warning "User not found: $($assignment.User)"
        continue
    }

    $group = Get-MgGroup `
        -Filter "displayName eq '$($assignment.Group)'" `
        -Property Id, DisplayName

    if (-not $group) {
        Write-Warning "Group not found: $($assignment.Group)"
        continue
    }

    $members = Get-MgGroupMember `
        -GroupId $group.Id `
        -All

    $alreadyMember = $members | Where-Object {
        $_.Id -eq $user.Id
    }

    if ($alreadyMember) {
        Write-Host "Already a member: $($assignment.Group)" -ForegroundColor Yellow
        continue
    }

    if ($PSCmdlet.ShouldProcess(
        $assignment.User,
        "Add to $($assignment.Group)"
    )) {

        New-MgGroupMember `
            -GroupId $group.Id `
            -DirectoryObjectId $user.Id

        Write-Host "Added successfully!" -ForegroundColor Green
    }
}
