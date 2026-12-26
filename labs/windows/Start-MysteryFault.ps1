<#
.SYNOPSIS
    Breaks ONE thing at random on the practice Windows 11 client.
.DESCRIPTION
    Run in PowerShell as administrator. It refuses to run on anything that is not
    a VirtualBox virtual machine, so it cannot harm your real PC.
.EXAMPLE
    .\Start-MysteryFault.ps1
.EXAMPLE
    .\Start-MysteryFault.ps1 -Reveal
.EXAMPLE
    .\Start-MysteryFault.ps1 -Undo
#>
[CmdletBinding(DefaultParameterSetName = 'Start')]
param(
    [Parameter(ParameterSetName = 'Reveal')][switch]$Reveal,
    [Parameter(ParameterSetName = 'Undo')][switch]$Undo
)

$ErrorActionPreference = 'Stop'

if ((Get-CimInstance Win32_ComputerSystem).Model -ne 'VirtualBox') {
    throw 'This is not a VirtualBox virtual machine, so nothing was changed.'
}

$stateFile = Join-Path $env:ProgramData 'lab-mystery.json'
$hosts = Join-Path $env:SystemRoot 'System32\drivers\etc\hosts'
$proxyKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'

$faults = @{
    WrongDns  = @{
        Text  = 'The network card uses 8.8.8.8 for DNS, so it cannot find the domain.'
        Break = { Set-DnsClientServerAddress -InterfaceIndex $nic -ServerAddresses '8.8.8.8' }
        Undo  = {
            if ($state.OldDns) { Set-DnsClientServerAddress -InterfaceIndex $nic -ServerAddresses @($state.OldDns) }
            else { Set-DnsClientServerAddress -InterfaceIndex $nic -ResetServerAddresses }
        }
    }
    Spooler   = @{
        Text  = 'The Print Spooler service is stopped and disabled.'
        Break = { Stop-Service Spooler -Force; Set-Service Spooler -StartupType Disabled }
        Undo  = { Set-Service Spooler -StartupType Automatic; Start-Service Spooler }
    }
    HostsFile = @{
        Text  = 'The hosts file sends intranet.hakanlab.local to 127.0.0.1.'
        Break = { Add-Content -Path $hosts -Value "`r`n127.0.0.1 intranet.hakanlab.local # lab" }
        Undo  = { Set-Content -Path $hosts -Value @(Get-Content $hosts | Where-Object { $_ -notmatch '# lab$' }) }
    }
    Proxy     = @{
        Text  = 'A proxy server that does not exist (192.168.56.99) is turned on for this user.'
        Break = { Set-ItemProperty $proxyKey -Name ProxyServer -Value '192.168.56.99:8080'; Set-ItemProperty $proxyKey -Name ProxyEnable -Value 1 }
        Undo  = {
            Set-ItemProperty $proxyKey -Name ProxyEnable -Value ([int]$state.OldProxyOn)
            if ($state.OldProxy) { Set-ItemProperty $proxyKey -Name ProxyServer -Value $state.OldProxy }
            else { Remove-ItemProperty $proxyKey -Name ProxyServer -ErrorAction SilentlyContinue }
        }
    }
    Clock     = @{
        Text  = 'The clock is 20 minutes fast and time sync is off, so Kerberos sign-in fails.'
        Break = { Stop-Service W32Time -Force; Set-Service W32Time -StartupType Disabled; Set-Date (Get-Date).AddMinutes(20) | Out-Null }
        Undo  = { Set-Service W32Time -StartupType Manual; Start-Service W32Time; w32tm /resync /force | Out-Null }
    }
}

$state = if (Test-Path $stateFile) { Get-Content $stateFile -Raw | ConvertFrom-Json }

if ($Reveal -or $Undo) {
    if (-not $state) { throw 'No mystery fault is running.' }
    $nic = $state.Nic
    "Started $($state.Started)"
    $faults[$state.Fault].Text
    if ($Undo) {
        & $faults[$state.Fault].Undo
        Remove-Item $stateFile
        'Put back.'
    }
    return
}

if ($state) { throw 'One is already running. Use -Reveal or -Undo first.' }
$card = Get-NetAdapter -Physical | Where-Object Status -eq 'Up' | Select-Object -First 1
if (-not $card) { throw 'No network card is connected, so nothing was changed.' }
$nic = $card.ifIndex
$pick = $faults.Keys | Get-Random

# Remember the settings from before, so -Undo puts back what was there. A domain
# computer often has its DNS server typed in by hand. NameServer holds only that.
$dnsKey = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$($card.InterfaceGuid)"
$proxy = Get-ItemProperty $proxyKey
@{
    Fault      = $pick
    Nic        = $nic
    Started    = Get-Date -Format 's'
    OldDns     = @("$((Get-ItemProperty $dnsKey).NameServer)" -split '[, ]+' | Where-Object { $_ })
    OldProxy   = $proxy.ProxyServer
    OldProxyOn = [int]$proxy.ProxyEnable
} | ConvertTo-Json | Set-Content $stateFile
& $faults[$pick].Break
'Something is now broken. Start your clock and open a ticket.'
