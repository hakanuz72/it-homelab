<#
.SYNOPSIS
    Runs the Active Directory and equipment scripts against a stand-in.
.EXAMPLE
    .\tests\test-powershell.ps1
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$simple = Join-Path $root 'scripts'
$labs = Join-Path (Join-Path $root 'labs') 'windows'
. (Join-Path $PSScriptRoot 'fake-ad.ps1')

$work = Join-Path ([IO.Path]::GetTempPath()) "lab-tests-$([Guid]::NewGuid())"
New-Item -ItemType Directory -Path $work | Out-Null
$script:failed = 0
$script:count = 0

function Test-That {
    param([string]$What, $Actual, $Expected)
    $script:count++
    if ("$Actual" -ceq "$Expected") { "ok    $What" }
    else { $script:failed++; "FAIL  $What`n        expected: $Expected`n        actual:   $Actual" }
}
function Save-Csv {
    param([string]$Name, [string[]]$Lines)
    $path = Join-Path $work $Name
    [IO.File]::WriteAllLines($path, $Lines, (New-Object Text.UTF8Encoding $true))
    $path
}
function Get-Failure {
    param([scriptblock]$Code)
    try { & $Code | Out-Null; 'no error' } catch { $_.Exception.Message }
}

try {
    "`nadd-users.ps1"
    $csv = Save-Csv 'users.csv' 'FirstName,LastName,Username', 'Mia,Test,mia.test', "Tom,O'Brien,tom.o'brien", 'No,Name,', 'Ava,Test,ava.test'
    Reset-FakeAD -Groups 'Students'
    & "$simple/add-users.ps1" -CsvPath $csv -WhatIf | Out-Null
    Test-That '-WhatIf creates nobody' $FakeUsers.Count 0
    $result = & "$simple/add-users.ps1" -CsvPath $csv
    Test-That 'an apostrophe or blank username does not stop the run' ($result.Status -join '|') 'Created|Created|Rejected: no username|Created'
    Test-That 'a second run skips people who exist' (& "$simple/add-users.ps1" -CsvPath $csv)[0].Status 'Skipped: already exists'
    Reset-FakeAD
    $result = & "$simple/add-users.ps1" -CsvPath $csv
    Test-That 'a missing group is reported, not hidden' ($result[0].Status -like 'Created, but not added to Students*') $true

    "`ndisable-user.ps1"
    Reset-FakeAD -Groups 'G1', 'G2'
    New-ADUser -Name 'Mia Test' -SamAccountName 'mia.test' -Path 'OU=Students' -Enabled $true
    $FakeUsers['mia.test'].MemberOf = @('G1', 'G2')
    $FakeFailures['RemoveFrom'] = 'G2'
    Test-That 'stops when the server fails half way' (Get-Failure { & "$simple/disable-user.ps1" -Username mia.test -BackupFolder $work }) 'The server is busy'
    Start-Sleep -Milliseconds 5
    & "$simple/disable-user.ps1" -Username mia.test -BackupFolder $work | Out-Null
    $first = Get-ChildItem $work -Filter 'mia.test-groups-*.txt' | Sort-Object Name | Select-Object -First 1
    Test-That 'a second run keeps the first full group list' ((Get-Content $first.FullName) -join ',') 'G1,G2'
    Test-That 'the account is disabled with no groups' "$($FakeUsers['mia.test'].Enabled),$($FakeUsers['mia.test'].MemberOf.Count)" 'False,0'

    "`nequipment-list.ps1"
    $env:COMPUTERNAME = 'PC-01'
    $list = Join-Path $work 'equipment.csv'
    & "$simple/equipment-list.ps1" -CsvPath $list -Location 'Office' -AssignedTo 'Mia' | Out-Null
    $rows = @(Import-Csv $list | Select-Object *, @{ n = 'Notes'; e = { 'Loose hinge' } })
    $rows | Export-Csv $list -NoTypeInformation
    & "$simple/equipment-list.ps1" -CsvPath $list -Status 'In repair' | Out-Null
    $rows = @(Import-Csv $list)
    Test-That 'the same PC keeps one row' $rows.Count 1
    Test-That 'location, person and extra columns are kept' "$($rows[0].Location),$($rows[0].AssignedTo),$($rows[0].Notes),$($rows[0].Status)" 'Office,Mia,Loose hinge,In repair'
    $env:COMPUTERNAME = 'PC-02'
    & "$simple/equipment-list.ps1" -CsvPath $list | Out-Null
    Test-That 'another PC with the same placeholder serial gets its own row' @(Import-Csv $list).Count 2

    "`nNew-LabStarter.ps1"
    $all = 'SG-Staff', 'SG-M365-Staff', 'SG-Sales', 'SG-Finance', 'SG-Warehouse', 'SG-IT'
    $log = Join-Path $work 'starter-log.csv'
    Reset-FakeAD -Groups $all
    New-ADUser -Name 'Priya Nair' -SamAccountName 'priya.nair' -Path 'OU=Staff' -Enabled $true
    $result = & "$labs/New-LabStarter.ps1" -CsvPath "$labs/starters-with-mistakes.csv" -LogPath $log
    Test-That 'the example in module 5 is accurate' (($result | ForEach-Object { "$($_.Username):$($_.Status)" }) -join '|') "priya.nair2:Created|:Rejected: first or last name is empty|:Rejected: unknown department 'Finanse'|jo.papadopoulos-fi:Created"
    Test-That 'passwords are 16 characters' $result[0].Password.Length 16
    Test-That 'passwords are not in the log' ((Get-Content $log -Raw).Contains($result[0].Password)) $false
    # Built from character codes, because Windows PowerShell can misread accents in a script.
    $jose = "Jos$([char]0xE9),Mu$([char]0xF1)oz"
    $isik = "I$([char]0x15F)$([char]0x131)k,Ilk"
    $li = "$([char]0x674E),$([char]0x660E)"
    $csv = Save-Csv 'names.csv' 'FirstName,LastName,Department,JobTitle,Ticket', "$jose,Sales,A,H-1", "$isik,Sales,A,H-2", "$li,Sales,A,H-3"
    foreach ($culture in 'en-AU', 'tr-TR') {
        $before = [Threading.Thread]::CurrentThread.CurrentCulture
        try {
            [Threading.Thread]::CurrentThread.CurrentCulture = $culture
            Reset-FakeAD -Groups $all
            $result = & "$labs/New-LabStarter.ps1" -CsvPath $csv -LogPath $log
        }
        finally { [Threading.Thread]::CurrentThread.CurrentCulture = $before }
        Test-That "accented names work on $culture Windows" ($result.Username -join '|') 'jose.munoz|isik.ilk|'
    }
    Test-That 'a name with no usable letters is rejected' ($result[2].Status -like 'Rejected: cannot make a username*') $true

    "`nDisable-LabLeaver.ps1 and Restore-LabLeaver.ps1"
    Reset-FakeAD -Groups $all
    New-ADUser -Name 'Mei Chen' -SamAccountName 'mei.chen' -Path 'OU=Staff,DC=hakanlab,DC=local' -Description 'Store' -Enabled $true
    $FakeUsers['mei.chen'].MemberOf = @('SG-Staff', 'SG-Warehouse')
    $leave = { & "$labs/Disable-LabLeaver.ps1" -Username mei.chen -Ticket HELP-40 -RecordFolder $work -Confirm:$false }
    $normal = $FakeUsers['mei.chen'].tokenGroups
    $FakeUsers['mei.chen'].tokenGroups = @('S-1-5-21-1-2-3-513', 'S-1-5-21-1-2-3-512')
    Test-That 'refuses an admin through a group inside a group' ((Get-Failure $leave) -like '*is an administrator*') $true
    $FakeUsers['mei.chen'].tokenGroups = @()
    Test-That 'refuses when it cannot check for admin rights' ((Get-Failure $leave) -like 'Could not check*') $true
    Test-That 'a refusal changes nothing' "$($FakeUsers['mei.chen'].Enabled),$($FakeUsers['mei.chen'].MemberOf.Count)" 'True,2'
    $FakeUsers['mei.chen'].tokenGroups = $normal
    $done = & $leave
    Test-That 'the leaver is disabled, has no groups and is moved' "$($done.Enabled),$($done.GroupsLeft),$($done.Location)" 'False,0,CN=Mei Chen,OU=Leavers,DC=hakanlab,DC=local'
    $FakeGroups.Remove('SG-Staff')
    $record = Get-ChildItem $work -Filter 'mei.chen-*.json' | Select-Object -First 1
    & "$labs/Restore-LabLeaver.ps1" -RecordPath $record.FullName -WarningAction SilentlyContinue | Out-Null
    $mei = $FakeUsers['mei.chen']
    Test-That 'restore carries on past a deleted group' "$($mei.Enabled),$($mei.MemberOf -join '+'),$($mei.Description),$($mei.DistinguishedName)" 'True,SG-Warehouse,Store,CN=Mei Chen,OU=Staff,DC=hakanlab,DC=local'
}
finally { Remove-Item $work -Recurse -Force }

"`n$($script:count - $script:failed) of $($script:count) passed"
if ($script:failed) { exit 1 }
