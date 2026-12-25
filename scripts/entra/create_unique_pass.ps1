$securePassword = Read-Host "Enter a strong temporary password" -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)

try {
    $password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)

    New-MgUser `
        -DisplayName "Emergency Access Admin" `
        -UserPrincipalName "emergency.admin@noel558.onmicrosoft.com" `
        -MailNickname "emergencyadmin" `
        -AccountEnabled:$true `
        -PasswordProfile @{
            Password = $password
            ForceChangePasswordNextSignIn = $true
        }
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    Remove-Variable password, securePassword, ptr -ErrorAction SilentlyContinue
}