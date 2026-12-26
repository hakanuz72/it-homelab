<#
.SYNOPSIS
    Creates Active Directory users from a spreadsheet (CSV file).
.DESCRIPTION
    Skips anyone who already has an account, asks for a first password without
    showing it, and makes each person choose a new password when they sign in.
.EXAMPLE
    .\add-users.ps1 -CsvPath .\users-example.csv -WhatIf
    Shows what would happen without changing anything.
.EXAMPLE
    .\add-users.ps1 -CsvPath .\users-example.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$CsvPath,
    [string]$OrganisationalUnit = 'OU=Students,DC=hakanlab,DC=local',
    [string]$GroupName = 'Students',
    [string]$Domain = 'hakanlab.local'
)

$ErrorActionPreference = 'Stop'

$people = @(Import-Csv -Path $CsvPath)
if (-not $people) { throw 'The spreadsheet has no people in it.' }
$missing = 'FirstName', 'LastName', 'Username' | Where-Object { $_ -notin $people[0].PSObject.Properties.Name }
if ($missing) { throw "The spreadsheet is missing these columns: $($missing -join ', ')" }

$password = if (-not $WhatIfPreference) { Read-Host 'First password for new users' -AsSecureString }

$results = foreach ($person in $people) {
    $username = "$($person.Username)".Trim()
    $status = 'Not created'
    $created = $false

    if (-not $username) {
        $status = 'Rejected: no username'
    }
    # An apostrophe, as in o'brien, must be doubled or it ends the filter early.
    elseif (Get-ADUser -Filter "SamAccountName -eq '$($username -replace "'", "''")'") {
        $status = 'Skipped: already exists'
    }
    elseif ($PSCmdlet.ShouldProcess($username, 'Create user')) {
        try {
            $newUser = @{
                Name                  = "$($person.FirstName) $($person.LastName)"
                GivenName             = $person.FirstName
                Surname               = $person.LastName
                SamAccountName        = $username
                UserPrincipalName     = "$username@$Domain"
                Path                  = $OrganisationalUnit
                AccountPassword       = $password
                ChangePasswordAtLogon = $true
                Enabled               = $true
            }
            New-ADUser @newUser
            $created = $true
            Add-ADGroupMember -Identity $GroupName -Members $username
            $status = 'Created'
        }
        catch {
            $status = "Failed: $($_.Exception.Message)"
            # The account exists by now, so a second run would skip this person.
            if ($created) { $status = "Created, but not added to $GroupName. Add it by hand: $($_.Exception.Message)" }
        }
    }

    [pscustomobject]@{ Username = $username; Status = $status }
}

$results
