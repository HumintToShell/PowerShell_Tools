<#
.SYNOPSIS
  AD User Quick Info Lookup

.DESCRIPTION
  Retrieves key AD user attributes for helpdesk or sysadmin triage.
  Designed for rapid, one-off lookup during support calls.

.NOTES
  - Requires elevated privileges
  - Output is transient and console-based
  - Built for speed, clarity, and teachable handoff

.AUTHOR
  HumintToShell (https://github.com/HumintToShell)
#>

# Check for elevation
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "This script must be run as Administrator."
    exit
}

do {
    # Prompt for AD username
    Write-Host "`nAD User Quick Info Lookup" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Example: jsmith, john.doe, jdoe`n" -ForegroundColor Gray
    $ADUser = Read-Host "Enter AD Username"

    # Validate input
    if ([string]::IsNullOrWhiteSpace($ADUser)) {
        Write-Host "Username is required" -ForegroundColor Red
        continue
    }

    # Retrieve user info
    try {
        $user = Get-ADUser -Identity $ADUser -Properties * -ErrorAction Stop

        # Account status header
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host "User Found: " -NoNewline -ForegroundColor Cyan
        Write-Host $user.DisplayName -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "Account Status: " -NoNewline
        if ($user.Enabled) {
            Write-Host "ENABLED" -ForegroundColor Green
        } else {
            Write-Host "DISABLED" -ForegroundColor Red
        }
        Write-Host ""

        # Display organized user info
        $userInfo = $user | Select-Object `
            @{Name="Username"; Expression={$_.SamAccountName}},
            @{Name="Display Name"; Expression={$_.DisplayName}},
            @{Name="Email"; Expression={$_.EmailAddress}},
            @{Name="Title"; Expression={$_.Title}},
            @{Name="Department"; Expression={$_.Department}},
            @{Name="Employee ID"; Expression={$_.EmployeeID}},
            @{Name="Mobile"; Expression={$_.MobilePhone}},
            @{Name="Office Phone"; Expression={$_.OfficePhone}},
            @{Name="Manager"; Expression={$_.Manager}},
            @{Name="Last Logon"; Expression={$_.LastLogonDate}},
            @{Name="Password Last Set"; Expression={$_.PasswordLastSet}},
            @{Name="Account Enabled"; Expression={$_.Enabled}},
            @{Name="Account Locked"; Expression={$_.LockedOut}}

        # Console output
        $userInfo | Format-List

        # GridView for easy copy/paste
        $userInfo | Out-GridView -Title "AD User: $ADUser" -Wait

    } catch [Microsoft.ActiveDirectory.Management.ADIdentityNotFoundException] {
        Write-Host "`nUser '$ADUser' not found in Active Directory" -ForegroundColor Red
    } catch {
        Write-Host "`nError retrieving user: $_" -ForegroundColor Red
    }

    # Ask to continue
    Write-Host ""
    $continue = Read-Host "Lookup another user? (Y/N)"

} while ($continue -eq 'Y' -or $continue -eq 'y')
