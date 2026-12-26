<#
.SYNOPSIS
    Turns off the account of someone who has left.
.DESCRIPTION
    Saves a list of the account's groups, disables it, then removes it from them.
    Each run saves a new file, so an earlier list is never overwritten.
    The account is not deleted, so it can be turned back on.
.EXAMPLE
    .\disable-user.ps1 -Username mia.test -WhatIf
.EXAMPLE
    .\disable-user.ps1 -Username mia.test
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Username,
    [string]$BackupFolder = '.'
)

$ErrorActionPreference = 'Stop'

$user = Get-ADUser -Identity $Username -Properties MemberOf
$groups = @($user.MemberOf)

if ($PSCmdlet.ShouldProcess($Username, "Disable account and remove from $($groups.Count) group(s)")) {
    $backup = Join-Path $BackupFolder "$Username-groups-$(Get-Date -Format 'yyyyMMdd-HHmmss-fff').txt"
    Set-Content -Path $backup -Value $groups

    Disable-ADAccount -Identity $Username

    foreach ($group in $groups) {
        Remove-ADGroupMember -Identity $group -Members $Username -Confirm:$false
    }

    Write-Output "$Username is disabled. Old groups are saved in $backup"
}
