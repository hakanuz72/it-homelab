<#
.SYNOPSIS
    Checks that the firewall lets the right traffic through and stops the rest.
.DESCRIPTION
    Run it on the Windows 11 client: once on the staff network, once on the guest
    network. It only tries to open connections. It changes nothing.
    "Blocked" means nothing answered. A service that is switched off looks the same
    as one the firewall blocks, so check from the server network that it is running.
.EXAMPLE
    .\Test-Segmentation.ps1 -Network Staff
.EXAMPLE
    .\Test-Segmentation.ps1 -Network Guest
#>
[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Staff', 'Guest')][string]$Network)

$dc = '192.168.56.10'
$linux = '192.168.56.30'
$firewall = if ($Network -eq 'Staff') { '10.10.20.1' } else { '10.10.30.1' }
$staff = $Network -eq 'Staff'

$tests = @(
    @{ What = 'Domain controller, DNS';            Address = $dc;       Port = 53;   Allowed = $staff }
    @{ What = 'Domain controller, Kerberos';       Address = $dc;       Port = 88;   Allowed = $staff }
    @{ What = 'Domain controller, LDAP';           Address = $dc;       Port = 389;  Allowed = $staff }
    @{ What = 'Domain controller, file shares';    Address = $dc;       Port = 445;  Allowed = $staff }
    @{ What = 'Domain controller, Remote Desktop'; Address = $dc;       Port = 3389; Allowed = $false }
    @{ What = 'Linux server, intranet page';       Address = $linux;    Port = 80;   Allowed = $staff }
    @{ What = 'Linux server, SSH';                 Address = $linux;    Port = 22;   Allowed = $false }
    @{ What = 'Linux server, monitoring';          Address = $linux;    Port = 3001; Allowed = $false }
    @{ What = 'Firewall admin page';               Address = $firewall; Port = 443;  Allowed = $false }
    @{ What = 'Internet, by address';              Address = '1.1.1.1'; Port = 443;  Allowed = $true }
    @{ What = 'Internet, by name';                 Address = 'www.example.com'; Port = 443; Allowed = $true }
)

$results = foreach ($test in $tests) {
    $client = New-Object System.Net.Sockets.TcpClient
    try { $open = $client.ConnectAsync($test.Address, $test.Port).Wait(3000) -and $client.Connected }
    catch { $open = $false }
    finally { $client.Dispose() }

    [pscustomobject]@{
        Test     = $test.What
        Target   = "$($test.Address):$($test.Port)"
        Expected = if ($test.Allowed) { 'Open' } else { 'Blocked' }
        Actual   = if ($open) { 'Open' } else { 'Blocked' }
        Result   = if ($open -eq $test.Allowed) { 'PASS' } else { 'FAIL' }
    }
}
$results
