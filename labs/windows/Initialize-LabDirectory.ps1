<#
.SYNOPSIS
    Creates the folders (OUs) and groups the starter and leaver scripts need.
.DESCRIPTION
    Safe to run more than once. Anything that already exists is left alone.
.EXAMPLE
    .\Initialize-LabDirectory.ps1 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$DomainDN = 'DC=hakanlab,DC=local',
    [string]$GroupFile = (Join-Path $PSScriptRoot 'groups.psd1')
)

$ErrorActionPreference = 'Stop'

foreach ($name in 'Staff', 'Leavers', 'Groups') {
    if (Get-ADOrganizationalUnit -Filter "Name -eq '$name'" -SearchBase $DomainDN -SearchScope OneLevel) {
        "OU $name already exists"
    }
    elseif ($PSCmdlet.ShouldProcess("OU=$name,$DomainDN", 'Create OU')) {
        New-ADOrganizationalUnit -Name $name -Path $DomainDN
        "OU $name created"
    }
}

$map = Import-PowerShellDataFile -Path $GroupFile
$groups = @($map.Everyone) + @($map.Department.Values | ForEach-Object { $_ }) | Sort-Object -Unique
foreach ($name in $groups) {
    if (Get-ADGroup -Filter "Name -eq '$name'") {
        "Group $name already exists"
    }
    elseif ($PSCmdlet.ShouldProcess($name, 'Create security group')) {
        New-ADGroup -Name $name -SamAccountName $name -GroupScope Global -GroupCategory Security -Path "OU=Groups,$DomainDN"
        "Group $name created"
    }
}
