# A small stand-in for Active Directory, held in memory. It lets the scripts run
# for real without a domain. It covers only the commands these scripts use.
$global:FakeUsers = @{}
$global:FakeGroups = @{}
$global:FakeFailures = @{}      # command name -> message: fail once, then work

function global:Reset-FakeAD {
    param([string[]]$Groups = @())
    $global:FakeUsers = @{}
    $global:FakeGroups = @{}
    $global:FakeFailures = @{}
    foreach ($group in $Groups) { $global:FakeGroups[$group] = $true }
}
function global:Invoke-FakeFailure {
    param([string]$Command)
    if ($global:FakeFailures[$Command]) {
        $message = $global:FakeFailures[$Command]
        $global:FakeFailures.Remove($Command)
        throw $message
    }
}
function global:Find-FakeUser {
    param([string]$Identity)
    if (-not $global:FakeUsers[$Identity]) { throw "Cannot find an object with identity: '$Identity'" }
    $global:FakeUsers[$Identity]
}
function global:Get-ADUser {
    param($Identity, $Filter, $LDAPFilter, $SearchBase, $SearchScope, $Properties)
    if ($SearchBase) { return $global:FakeUsers.Values | Where-Object DistinguishedName -eq $SearchBase }
    if ($Filter) {
        # Like the real thing, refuse a filter with a stray quote in it.
        if ($Filter -notmatch "^SamAccountName -eq '((?:[^']|'')*)'$") { throw "Error parsing query: '$Filter'" }
        return $global:FakeUsers[$Matches[1].Replace("''", "'")]
    }
    Find-FakeUser $Identity
}
function global:New-ADUser {
    param($Name, $DisplayName, $GivenName, $Surname, $SamAccountName, $UserPrincipalName, $Department,
        $Title, $Description, $Path, $AccountPassword, $ChangePasswordAtLogon, $Enabled)
    Invoke-FakeFailure 'New-ADUser'
    $global:FakeUsers[$SamAccountName] = [pscustomobject]@{
        SamAccountName = $SamAccountName; Name = $Name; Description = $Description; Enabled = $Enabled
        MemberOf = @(); DistinguishedName = "CN=$Name,$Path"; tokenGroups = @('S-1-5-21-1-2-3-513')
        ChangePasswordAtLogon = $ChangePasswordAtLogon
    }
}
function global:Add-ADGroupMember {
    param($Identity, $Members)
    Invoke-FakeFailure 'Add-ADGroupMember'
    if (-not $global:FakeGroups[$Identity]) { throw "Cannot find an object with identity: '$Identity'" }
    $user = Find-FakeUser $Members
    $user.MemberOf = @($user.MemberOf) + $Identity
}
function global:Remove-ADGroupMember {
    [CmdletBinding(SupportsShouldProcess)]
    param($Identity, $Members)
    if ($Identity -eq $global:FakeFailures['RemoveFrom']) { $global:FakeFailures.Remove('RemoveFrom'); throw 'The server is busy' }
    $user = Find-FakeUser $Members
    $user.MemberOf = @($user.MemberOf | Where-Object { $_ -ne $Identity })
}
function global:Disable-ADAccount { param($Identity) (Find-FakeUser $Identity).Enabled = $false }
function global:Enable-ADAccount { param($Identity) (Find-FakeUser $Identity).Enabled = $true }
function global:Set-ADAccountPassword { param($Identity, [switch]$Reset, $NewPassword) $null = Find-FakeUser $Identity }
function global:Set-ADUser {
    param($Identity, $Description, $Clear)
    (Find-FakeUser $Identity).Description = $(if ($Clear) { $null } else { $Description })
}
function global:Move-ADObject {
    param($Identity, $TargetPath)
    $user = $global:FakeUsers.Values | Where-Object DistinguishedName -eq $Identity
    $user.DistinguishedName = "CN=$($user.Name),$TargetPath"
}
function global:Read-Host { param($Prompt, [switch]$AsSecureString) ConvertTo-SecureString 'Test-only-1!' -AsPlainText -Force }
function global:Get-CimInstance {
    param($ClassName)
    switch ($ClassName) {
        'Win32_ComputerSystem' { [pscustomobject]@{ Manufacturer = 'Test'; Model = 'Model 1'; TotalPhysicalMemory = 16GB } }
        'Win32_BIOS' { [pscustomobject]@{ SerialNumber = 'To be filled by O.E.M.' } }
        'Win32_OperatingSystem' { [pscustomobject]@{ Caption = 'Windows 11 Pro' } }
    }
}
