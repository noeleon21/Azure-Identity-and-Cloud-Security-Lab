
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [guid]$ExpectedTenantId
)

$ErrorActionPreference = "Stop"

# Confirm the correct tenant
$context = Get-MgContext

if ($context.TenantId -ne $ExpectedTenantId.ToString()) {
    throw "Connected tenant does not match the supplied expected tenant ID."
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
