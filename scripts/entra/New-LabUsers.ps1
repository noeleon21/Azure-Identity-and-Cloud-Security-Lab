
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory)]
    [string]$Domain
)

$ErrorActionPreference = "Stop"

$users = @(
    @{
        GivenName  = "John"
        Surname    = "Smith"
        Department = "IT"
    },
    @{
        GivenName  = "Emily"
        Surname    = "Wilson"
        Department = "Cloud Engineering"
    },
    @{
        GivenName  = "Sarah"
        Surname    = "Jones"
        Department = "HR"
    },
    @{
        GivenName  = "David"
        Surname    = "Brown"
        Department = "Finance"
    },
    @{
        GivenName  = "Michael"
        Surname    = "Lee"
        Department = "Operations"
    }
)

function New-TemporaryPassword {

    $upper   = "ABCDEFGHJKLMNPQRSTUVWXYZ"
    $lower   = "abcdefghijkmnopqrstuvwxyz"
    $numbers = "23456789"
    $special = "!@#$%"

    $all = $upper + $lower + $numbers + $special

    $passwordChars = @(
        $upper[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($upper.Length)]
        $lower[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($lower.Length)]
        $numbers[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($numbers.Length)]
        $special[[System.Security.Cryptography.RandomNumberGenerator]::GetInt32($special.Length)]
    )

    for ($i = 0; $i -lt 16; $i++) {
        $passwordChars += $all[
            [System.Security.Cryptography.RandomNumberGenerator]::GetInt32($all.Length)
        ]
    }

    for ($i = $passwordChars.Length - 1; $i -gt 0; $i--) {
        $j = [System.Security.Cryptography.RandomNumberGenerator]::GetInt32($i + 1)
        $temp = $passwordChars[$i]
        $passwordChars[$i] = $passwordChars[$j]
        $passwordChars[$j] = $temp
    }

    return -join $passwordChars
}

foreach ($user in $users) {

    $first = $user.GivenName.ToLower()
    $last = $user.Surname.ToLower()

    $upn = "$first.$last@$Domain"
    $displayName = "$($user.GivenName) $($user.Surname)"

    Write-Host "`nChecking user: $displayName" -ForegroundColor Cyan

    $existingUser = Get-MgUser `
        -Filter "userPrincipalName eq '$upn'" `
        -Property Id, DisplayName, UserPrincipalName

    if ($existingUser) {
        Write-Host "Already exists: $upn" -ForegroundColor Yellow
        continue
    }

    if ($PSCmdlet.ShouldProcess($upn, "Create Entra ID user")) {

        $temporaryPassword = New-TemporaryPassword

        $passwordProfile = @{
            Password = $temporaryPassword
            ForceChangePasswordNextSignIn = $true
        }

        $newUser = New-MgUser `
            -AccountEnabled:$true `
            -DisplayName $displayName `
            -GivenName $user.GivenName `
            -Surname $user.Surname `
            -Department $user.Department `
            -UserPrincipalName $upn `
            -MailNickname "$first$last" `
            -PasswordProfile $passwordProfile

        Write-Host "Created: $upn" -ForegroundColor Green
        Write-Host "Temporary password: $temporaryPassword" -ForegroundColor Yellow
        Write-Warning "Store this password securely in KeePass. It will not be saved by this script."
    }
}
