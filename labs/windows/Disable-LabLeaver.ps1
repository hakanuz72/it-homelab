<#
.SYNOPSIS
    Closes the account of someone who has left. Nothing is deleted.
.DESCRIPTION
    Order matters, so the script does the steps like this:
      1. Save the list of groups, so the change can be undone.
      2. Disable the account and change its password twice.
      3. If -Cloud: end Microsoft 365 sessions and turn the mailbox into a shared one.
      4. Remove the groups. One of them gives the Microsoft 365 licence, so this
         must come after the mailbox step.
      5. Label the account and move it to the Leavers folder.
    If the cloud step fails, the script stops before it removes the licence.
.EXAMPLE
    .\Disable-LabLeaver.ps1 -Username priya.nair -Ticket HELP-40 -WhatIf
.EXAMPLE
    Connect-MgGraph -Scopes 'User.RevokeSessions.All'
    Connect-ExchangeOnline
    .\Disable-LabLeaver.ps1 -Username priya.nair -Ticket HELP-40 -Cloud -CloudUserName priya.nair@yourname.onmicrosoft.com
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][string]$Username,
    [Parameter(Mandatory)][string]$Ticket,
    [string]$LeaversPath = 'OU=Leavers,DC=hakanlab,DC=local',
    [string]$RecordFolder = (Join-Path $PSScriptRoot 'leavers'),
    [switch]$Cloud,
    [string]$CloudUserName
)

$ErrorActionPreference = 'Stop'

if ($Cloud -and -not $CloudUserName) { throw 'Give -CloudUserName as well when you use -Cloud.' }

$user = Get-ADUser -Identity $Username -Properties MemberOf, Description
if ($user.DistinguishedName -like "*$LeaversPath") { throw "$Username is already in the Leavers folder." }

# Stops a tired admin from locking out an administrator with a typing mistake.
# tokenGroups lists every group, including groups inside groups. The numbers are
# Domain, Schema and Enterprise Admins, and the built-in Administrators group.
$token = Get-ADUser -LDAPFilter '(objectClass=user)' -SearchBase $user.DistinguishedName -SearchScope Base -Properties tokenGroups
$allGroups = @($token.tokenGroups | ForEach-Object { "$_" })
if (-not $allGroups) { throw "Could not check whether $Username is an administrator, so nothing was changed." }
if ($allGroups -match '^S-1-5-21-.+-(512|518|519)$|^S-1-5-32-544$') {
    throw "$Username is an administrator. Do this one by hand, with a second person."
}

$groups = @($user.MemberOf)
if (-not $PSCmdlet.ShouldProcess($Username, "Disable, remove from $($groups.Count) group(s) and move to Leavers")) { return }

$steps = New-Object System.Collections.Generic.List[string]

if (-not (Test-Path $RecordFolder)) { New-Item -ItemType Directory -Path $RecordFolder | Out-Null }
$record = Join-Path $RecordFolder "$Username-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
[pscustomobject]@{
    Username       = $Username
    Ticket         = $Ticket
    Time           = Get-Date -Format 's'
    By             = $env:USERNAME
    OldLocation    = $user.DistinguishedName
    OldDescription = $user.Description
    Groups         = $groups
} | ConvertTo-Json | Set-Content -Path $record
$steps.Add("Saved old groups to $record")

Disable-ADAccount -Identity $Username
$steps.Add('Account disabled')

foreach ($round in 1, 2) {
    $random = [Guid]::NewGuid().ToString() + 'aA1!'
    Set-ADAccountPassword -Identity $Username -Reset -NewPassword (ConvertTo-SecureString $random -AsPlainText -Force)
}
$steps.Add('Password changed twice')

if ($Cloud) {
    Revoke-MgUserSignInSession -UserId $CloudUserName | Out-Null
    $steps.Add('Microsoft 365 sessions ended')
    Set-Mailbox -Identity $CloudUserName -Type Shared
    $mailbox = Get-Mailbox -Identity $CloudUserName
    if ($mailbox.RecipientTypeDetails -ne 'SharedMailbox') {
        throw 'The mailbox is not a shared mailbox yet, so the licence was left alone. Check it, then finish by hand.'
    }
    $steps.Add('Mailbox changed to a shared mailbox')
}

foreach ($group in $groups) {
    Remove-ADGroupMember -Identity $group -Members $Username -Confirm:$false
}
$steps.Add("Removed from $($groups.Count) group(s)")

Set-ADUser -Identity $Username -Description "Left $(Get-Date -Format 'yyyy-MM-dd'), ticket $Ticket"
Move-ADObject -Identity $user.DistinguishedName -TargetPath $LeaversPath
$steps.Add('Labelled and moved to Leavers')

# Prove it, instead of assuming it.
$after = Get-ADUser -Identity $Username -Properties MemberOf
[pscustomobject]@{
    Username   = $Username
    Ticket     = $Ticket
    Enabled    = $after.Enabled
    GroupsLeft = @($after.MemberOf).Count
    Location   = $after.DistinguishedName
    Steps      = $steps -join '; '
}
