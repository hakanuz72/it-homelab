# Module 5: Joiners and leavers

[← Microsoft 365 and Intune](4-microsoft-365-and-intune.md) · [All modules](README.md) · [Main page](../README.md) · [AI ticket sorter →](6-ai-ticket-sorter.md)

PowerShell that creates accounts for new starters and safely closes them for leavers.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Partial. One write-up, no screenshots or saved output |
| Scripts on this page | [Automatic tests](../tests/README.md) against a stand-in for Active Directory. Not run on a live domain |

## Documented experience

- [A2: create users with PowerShell](../admin-projects.md#a2-create-users-with-powershell). I created domain accounts with `New-ADUser` and checked them with `Get-ADUser`.
- [Tickets 9 to 12](../tickets.md#ticket-9-new-starter-needs-an-account): new starter accounts, sign-in problems, and department and folder access.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## How it works

![New starter and leaver script steps](../images/labs/joiners-leavers-flow.svg)

## The scripts

| Script | What it does |
| --- | --- |
| [Initialize-LabDirectory.ps1](windows/Initialize-LabDirectory.ps1) | Creates the folders and groups the others need |
| [New-LabStarter.ps1](windows/New-LabStarter.ps1) | Creates accounts from a CSV file |
| [Disable-LabLeaver.ps1](windows/Disable-LabLeaver.ps1) | Closes an account without deleting it |
| [Restore-LabLeaver.ps1](windows/Restore-LabLeaver.ps1) | Undoes the local part of that |
| [groups.psd1](windows/groups.psd1) | Which groups each department gets |

**Always preview first.** `-WhatIf` shows what would happen and changes nothing:

```powershell
.\New-LabStarter.ps1 -CsvPath .\starters.csv -WhatIf
.\Disable-LabLeaver.ps1 -Username mei.chen -Ticket HELP-40 -WhatIf
```

**Finding a free username.** The script keeps adding a number until nobody has the name:

```powershell
while ($name -in $Taken -or (Get-ADUser -Filter "SamAccountName -eq '$name'")) {
    $name = "$base$number"
    $number++
}
```

**Safety built in**

- One bad row is rejected with a reason, and the rest carry on.
- Passwords are random, shown once and never logged.
- The leaver script refuses to touch a domain administrator, even one who gets the rights through a group inside a group.
- Accents are handled, so José Muñoz becomes `jose.munoz`. A name it can't turn into a username is rejected.
- If the mailbox step fails, it stops before removing the licence.

## Output from a test

This is what the starter script returned when it was run against a **stand-in for Active Directory**, using [a file with deliberate mistakes](windows/starters-with-mistakes.csv). Another Priya Nair already had an account.

| Person | Username | Result |
| --- | --- | --- |
| Priya Nair | priya.nair2 | Created |
| Sam | | Rejected: first or last name is empty |
| Alex Rivera | | Rejected: unknown department 'Finanse' |
| Jo Papadopoulos-Fitzgerald | jo.papadopoulos-fi | Created |

## Troubleshooting examples

### The script won't start

| Step | What to look at |
| --- | --- |
| Symptom | "Cannot be loaded. The file is not digitally signed" |
| Check 1 | `Get-ExecutionPolicy -List` shows RemoteSigned |
| Check 2 | Windows has marked the file as downloaded |
| Fix | Read the script, then `Unblock-File` for that one file |
| Avoid | Turning off the protection for the whole computer |

### It works on the server but not on an admin's PC

| Step | What to look at |
| --- | --- |
| Symptom | "Unable to find a default server with Active Directory Web Services running" |
| Check 1 | Normal sign-in works, so the domain is reachable |
| Check 2 | `Test-NetConnection 192.168.56.10 -Port 9389` fails |
| Cause | The firewall blocks the port these tools use |
| Fix | Allow port 9389 from the IT computer only, not from every staff PC |
| Proof | The command works on the IT computer and still fails elsewhere |

### A leaver's shared mailbox disappears

| Step | What to look at |
| --- | --- |
| Symptom | A manager had access yesterday. Today the mailbox is gone |
| Check 1 | The cloud account is under Deleted users |
| Check 2 | The Leavers folder isn't on the list that Cloud Sync covers |
| Cause | Moving the account out of the synced folders removed it from the cloud |
| Fix | Add the folder back, then sync or restore the user |
| Proof | The mailbox opens again |

## References

- [Microsoft: revoke a user's access](https://learn.microsoft.com/en-us/entra/identity/users/users-revoke-access)
- [Microsoft: convert a mailbox to a shared mailbox](https://learn.microsoft.com/microsoft-365/admin/email/convert-user-mailbox-to-shared-mailbox)

---

[← Microsoft 365 and Intune](4-microsoft-365-and-intune.md) · [All modules](README.md) · [Main page](../README.md) · [AI ticket sorter →](6-ai-ticket-sorter.md)
