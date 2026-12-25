
[CmdletBinding(SupportsShouldProcess = $true)]
param()

$ErrorActionPreference = "Stop"

# Confirm the correct tenant
$expectedTenantId = "f59a5040-f7d9-4fc7-b7d5-d43ac5e5951b"
$context = Get-MgContext

if ($context.TenantId -ne $expectedTenantId) {
    throw "Incorrect tenant. Connect to the P2 lab tenant before continuing."
}

# Confirm required permission
if ("Group.ReadWrite.All" -notin $context.Scopes) {
    throw "Missing Graph permission: Group.ReadWrite.All"
}

$groupName = "SG-CA-MFA-Pilot"

Write-Host "`nChecking group: $groupName" -ForegroundColor Cyan

# Check whether the group already exists
$existingGroup = Get-MgGroup `
    -Filter "displayName eq '$groupName'" `
    -Property Id,DisplayName,SecurityEnabled

if ($existingGroup) {
    Write-Host "Group already exists." -ForegroundColor Yellow
    $existingGroup | Select-Object DisplayName,Id,SecurityEnabled
    return
}

# Create security group
if ($PSCmdlet.ShouldProcess($groupName, "Create MFA pilot security group")) {

    $newGroup = New-MgGroup `
        -DisplayName $groupName `
        -Description "Conditional Access MFA pilot group for CloudSecure Australia lab" `
        -MailEnabled:$false `
        -MailNickname "SGCAMFAPilot" `
        -SecurityEnabled:$true

    Write-Host "`nCreated successfully!" -ForegroundColor Green

    $newGroup | Select-Object DisplayName,Id,SecurityEnabled
}
