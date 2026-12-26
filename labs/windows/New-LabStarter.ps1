<#
.SYNOPSIS
    Creates accounts for new starters from a CSV file.
.DESCRIPTION
    Checks every row first. Picks a free username, puts the person in the right
    groups for their department, sets a random first password and writes a log.
    One bad row never stops the good ones.
    Passwords are shown once on screen and are never written to the log.
.PARAMETER ReadyForCloud
    Does not force a password change at first sign-in. Use this when the person
    will sign in to Microsoft 365 before they ever sign in to a domain computer,
    because a password that must be changed is not copied to the cloud.
.EXAMPLE
    .\New-LabStarter.ps1 -CsvPath .\starters.csv -WhatIf
.EXAMPLE
    .\New-LabStarter.ps1 -CsvPath .\starters.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$CsvPath,
    [string]$Domain = 'hakanlab.local',
    [string]$Path = 'OU=Staff,DC=hakanlab,DC=local',
    [string]$GroupFile = (Join-Path $PSScriptRoot 'groups.psd1'),
    [string]$LogPath = (Join-Path $PSScriptRoot 'starter-log.csv'),
    [switch]$ReadyForCloud
)

$ErrorActionPreference = 'Stop'

function New-RandomPassword {
    # Leaves out characters that look alike (O and 0, l and 1).
    $sets = 'ABCDEFGHJKMNPQRSTUVWXYZ', 'abcdefghijkmnpqrstuvwxyz', '23456789', '!#%+=?@'
    $all = -join $sets
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $pick = {
        param($chars)
        $bytes = New-Object byte[] 4
        $rng.GetBytes($bytes)
        $chars[[int]([BitConverter]::ToUInt32($bytes, 0) % $chars.Length)]
    }
    $list = @($sets | ForEach-Object { & $pick $_ }) + @(1..12 | ForEach-Object { & $pick $all })
    -join ($list | Sort-Object { & $pick '0123456789abcdefghijklmnopqrstuvwxyz' })
}

function ConvertTo-PlainName {
    # "Jose" with an accent becomes "jose". Uses the same rules on every computer,
    # because Turkish Windows would otherwise turn I into a letter with no dot.
    param([string]$Name)
    $text = $Name.Replace([string][char]0x131, 'i').Normalize([Text.NormalizationForm]::FormD)
    $text.ToLowerInvariant() -creplace '[^a-z\-]', ''
}

function Get-FreeUsername {
    param([string]$FirstName, [string]$LastName, [string[]]$Taken)
    $base = "$(ConvertTo-PlainName $FirstName).$(ConvertTo-PlainName $LastName)"
    # Windows sign-in names can be 20 characters at most. Leave room for a number.
    if ($base.Length -gt 18) { $base = $base.Substring(0, 18).TrimEnd('.', '-') }
    $name = $base
    $number = 2
    while ($name -in $Taken -or (Get-ADUser -Filter "SamAccountName -eq '$name'")) {
        $name = "$base$number"
        $number++
    }
    $name
}

$rows = @(Import-Csv -Path $CsvPath)
if (-not $rows) { throw 'The CSV file has no people in it.' }
$needed = 'FirstName', 'LastName', 'Department', 'JobTitle', 'Ticket'
$missing = $needed | Where-Object { $_ -notin $rows[0].PSObject.Properties.Name }
if ($missing) { throw "The CSV file is missing these columns: $($missing -join ', ')" }

$map = Import-PowerShellDataFile -Path $GroupFile
$taken = @()

$results = foreach ($row in $rows) {
    $first = "$($row.FirstName)".Trim()
    $last = "$($row.LastName)".Trim()
    $department = "$($row.Department)".Trim()
    $username = ''
    $password = ''
    $status = ''

    if (-not $first -or -not $last) {
        $status = 'Rejected: first or last name is empty'
    }
    elseif ((ConvertTo-PlainName $first) -notmatch '[a-z]' -or (ConvertTo-PlainName $last) -notmatch '[a-z]') {
        $status = 'Rejected: cannot make a username from this name. Create it by hand'
    }
    elseif (-not $map.Department.ContainsKey($department)) {
        $status = "Rejected: unknown department '$department'"
    }
    else {
        $username = Get-FreeUsername -FirstName $first -LastName $last -Taken $taken
        $taken += $username
        $groups = @($map.Everyone) + @($map.Department[$department])
        $status = "Would create, groups: $($groups -join ', ')"

        if ($PSCmdlet.ShouldProcess($username, "Create user and add to $($groups -join ', ')")) {
            $plain = New-RandomPassword
            $made = $false
            try {
                $user = @{
                    # The display name must be unique in its folder, so reuse the username's number.
                    Name                  = "$first $last$(if ($username -match '(\d+)$') { " ($($Matches[1]))" })"
                    DisplayName           = "$first $last"
                    GivenName             = $first
                    Surname               = $last
                    SamAccountName        = $username
                    UserPrincipalName     = "$username@$Domain"
                    Department            = $department
                    Title                 = "$($row.JobTitle)".Trim()
                    Description           = "Created for ticket $($row.Ticket)"
                    Path                  = $Path
                    AccountPassword       = ConvertTo-SecureString $plain -AsPlainText -Force
                    ChangePasswordAtLogon = -not $ReadyForCloud
                    Enabled               = $true
                }
                New-ADUser @user
                $made = $true
                foreach ($group in $groups) { Add-ADGroupMember -Identity $group -Members $username }
                $status = 'Created'
                $password = $plain
            }
            catch {
                $status = "Failed: $($_.Exception.Message)"
                if ($made) {
                    $status = "Created, but not finished: $($_.Exception.Message)"
                    $password = $plain
                }
            }
        }
    }

    [pscustomobject]@{
        Ticket   = $row.Ticket
        Person   = "$first $last".Trim()
        Username = $username
        Password = $password
        Status   = $status
    }
}

if (-not $WhatIfPreference) {
    $results |
        Select-Object @{ n = 'Time'; e = { Get-Date -Format 's' } }, @{ n = 'By'; e = { $env:USERNAME } }, Ticket, Person, Username, Status |
        Export-Csv -Path $LogPath -Append -NoTypeInformation
}
$results
