<#
.SYNOPSIS
    Undoes Disable-LabLeaver.ps1 on the local domain, using its saved record.
.DESCRIPTION
    Puts the groups and location back and enables the account. The person needs
    a new password, which you set yourself. Microsoft 365 changes are not undone.
.EXAMPLE
    .\Restore-LabLeaver.ps1 -RecordPath .\leavers\priya.nair-20270110-101500.json
#>
[CmdletBinding(SupportsShouldProcess)]
param([Parameter(Mandatory)][string]$RecordPath)

$ErrorActionPreference = 'Stop'

$record = Get-Content -Path $RecordPath -Raw | ConvertFrom-Json
if (-not $PSCmdlet.ShouldProcess($record.Username, "Restore to $(@($record.Groups).Count) group(s) and enable")) { return }

$password = Read-Host 'New first password' -AsSecureString
Set-ADAccountPassword -Identity $record.Username -Reset -NewPassword $password
foreach ($group in $record.Groups) {
    # A group may have been deleted since. Say so, and carry on with the rest.
    try { Add-ADGroupMember -Identity $group -Members $record.Username }
    catch { Write-Warning "Not added to ${group}: $($_.Exception.Message)" }
}

if ($record.OldDescription) { Set-ADUser -Identity $record.Username -Description $record.OldDescription }
else { Set-ADUser -Identity $record.Username -Clear Description }

$user = Get-ADUser -Identity $record.Username
$oldFolder = $record.OldLocation -replace '^CN=(?:\\.|[^,\\])+,', ''
Move-ADObject -Identity $user.DistinguishedName -TargetPath $oldFolder
Enable-ADAccount -Identity $record.Username
"$($record.Username) is enabled again in $oldFolder"
