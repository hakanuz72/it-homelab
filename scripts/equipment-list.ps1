<#
.SYNOPSIS
    Adds this computer to an equipment list (CSV file), or updates its row.
.DESCRIPTION
    Each computer has one row. Running it again refreshes that row and keeps the
    location, person and status unless you give new ones. Extra columns are kept.
.EXAMPLE
    .\equipment-list.ps1 -CsvPath .\equipment.csv -Location 'Office'
#>
[CmdletBinding()]
param(
    [string]$CsvPath = '.\equipment.csv',
    [string]$Location = '',
    [string]$AssignedTo = '',
    [ValidateSet('In use', 'Spare', 'In repair', 'Retired')][string]$Status
)

$ErrorActionPreference = 'Stop'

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
    Status     = if ($Status) { $Status } else { 'In use' }
    Checked    = Get-Date -Format 'yyyy-MM-dd'
}

$rows = @(if (Test-Path $CsvPath) { Import-Csv -Path $CsvPath })
# Match on name and serial together. Many home-built PCs share a placeholder serial.
$isThisPc = { $_.Name -eq $record.Name -and $_.Serial -eq $record.Serial }
$old = $rows | Where-Object $isThisPc | Select-Object -Last 1
$columns = @($record.PSObject.Properties.Name)

if ($old) {
    foreach ($field in 'Location', 'AssignedTo', 'Status') {
        if (-not $PSBoundParameters.ContainsKey($field) -and $old.$field) { $record.$field = $old.$field }
    }
}
if ($rows) {
    foreach ($extra in $rows[0].PSObject.Properties.Name | Where-Object { $_ -notin $columns }) {
        $columns += $extra
        $record | Add-Member -NotePropertyName $extra -NotePropertyValue "$($old.$extra)"
    }
}

@($rows | Where-Object { -not (& $isThisPc) }) + $record |
    Select-Object -Property $columns |
    Export-Csv -Path $CsvPath -NoTypeInformation
$record
