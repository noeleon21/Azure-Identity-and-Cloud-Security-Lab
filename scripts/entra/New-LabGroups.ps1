
[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = "Stop"

$groupNames = @(
    "SG-IT-Admins",
    "SG-Cloud-Engineers",
    "SG-HR",
    "SG-Finance",
    "SG-Operations"
)

foreach ($name in $groupNames) {

    Write-Host "`nChecking group: $name" -ForegroundColor Cyan

    $existingGroup = Get-MgGroup `
        -Filter "displayName eq '$name'" `
        -Property Id, DisplayName, SecurityEnabled

    if ($existingGroup) {
        Write-Host "Already exists: $name" -ForegroundColor Yellow
        continue
    }

    $mailNickname = $name -replace '[^a-zA-Z0-9]', ''

    if ($PSCmdlet.ShouldProcess($name, "Create security group")) {

        New-MgGroup `
            -DisplayName $name `
            -Description "CloudSecure Australia lab security group" `
            -MailEnabled:$false `
            -MailNickname $mailNickname `
            -SecurityEnabled:$true

        Write-Host "Created: $name" -ForegroundColor Green
    }
}
