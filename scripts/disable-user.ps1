<#
.SYNOPSIS
    Turns off the account of someone who has left.
.DESCRIPTION
    Disables the account, saves a list of its groups, then removes it from them.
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
    Disable-ADAccount -Identity $Username

    $backup = Join-Path $BackupFolder "$Username-groups.txt"
    $groups | Set-Content -Path $backup

    foreach ($group in $groups) {
        Remove-ADGroupMember -Identity $group -Members $Username -Confirm:$false
    }

    Write-Output "$Username is disabled. Old groups are saved in $backup"
}
