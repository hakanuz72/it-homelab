<#
.SYNOPSIS
    Adds this computer's details to an equipment list (CSV file).
.EXAMPLE
    .\equipment-list.ps1 -CsvPath .\equipment.csv -Location 'Office'
#>
[CmdletBinding()]
param(
    [string]$CsvPath = '.\equipment.csv',
    [string]$Location = '',
    [string]$AssignedTo = ''
)

$computer = Get-CimInstance -ClassName Win32_ComputerSystem
$bios = Get-CimInstance -ClassName Win32_BIOS
$windows = Get-CimInstance -ClassName Win32_OperatingSystem

$record = [pscustomobject]@{
    Name       = $env:COMPUTERNAME
    Maker      = $computer.Manufacturer
    Model      = $computer.Model
    Serial     = $bios.SerialNumber
    Windows    = $windows.Caption
    MemoryGB   = [math]::Round($computer.TotalPhysicalMemory / 1GB)
    Location   = $Location
    AssignedTo = $AssignedTo
    Checked    = Get-Date -Format 'yyyy-MM-dd'
}

$record | Export-Csv -Path $CsvPath -Append -NoTypeInformation
$record
