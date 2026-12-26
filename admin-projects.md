# Admin projects

[Back to the main page](README.md)

Eight Windows and Microsoft 365 admin projects I have completed myself. Each one covers the setup, the commands or settings, how to test it and the closing note. Names and values in the command blocks are examples.

| No. | Project | Tools | Status |
| --- | --- | --- | --- |
| [A1](#a1-unlock-a-locked-account) | Unlock a locked account | Active Directory Users and Computers | Resolved |
| [A2](#a2-create-users-with-powershell) | Create users with PowerShell | PowerShell, Active Directory | Completed |
| [A3](#a3-create-and-link-a-group-policy) | Create and link a Group Policy | Group Policy Management Console | Completed |
| [A4](#a4-fix-group-policy-error-1129) | Fix Group Policy error 1129 | DNS, Group Policy | Resolved |
| [A5](#a5-control-folder-access-with-groups) | Control folder access with groups | NTFS permissions, security groups | Completed |
| [A6](#a6-build-an-it-equipment-register) | Build an IT equipment register | Asset records | Completed |
| [A7](#a7-manage-microsoft-365-users-and-mailboxes) | Manage Microsoft 365 users and mailboxes | Microsoft 365 admin centre | Completed |
| [A8](#a8-enrol-a-windows-device-in-intune) | Enrol a Windows device in Intune | Microsoft Intune | Completed |

## A1: unlock a locked account

**Request:** a user was locked out of their domain account.

**What I did**

1. Opened Active Directory Users and Computers (ADUC) and found the user.
2. Opened the account's **Properties > Account** tab.
3. Selected **Unlock account** and applied the change.

**Pass criteria**

- The account no longer shows as locked.
- The user can sign in with their existing password.

**PowerShell equivalent**

```powershell
Search-ADAccount -LockedOut
Unlock-ADAccount -Identity mia.test
```

**If it locks again:** look for Event ID 4740 in the domain controller's Security log. It names the computer sending the wrong password.

> **Closing note:** Account was locked. Unlocked in ADUC and access restored.

## A2: create users with PowerShell

**Request:** create domain user accounts without adding each one by hand.

**What I did**

1. Created the accounts with `New-ADUser`.
2. Used `Get-ADUser` to confirm they existed and check their properties.

**Commands**

```powershell
$password = Read-Host "First password" -AsSecureString

New-ADUser -Name "Mia Test" `
    -SamAccountName "mia.test" `
    -UserPrincipalName "mia.test@hakanlab.local" `
    -AccountPassword $password `
    -ChangePasswordAtLogon $true `
    -Enabled $true

Get-ADUser -Identity "mia.test" -Properties EmailAddress, MemberOf
```

**Pass criteria**

- `Get-ADUser` returns the account with the right name and logon.
- `Enabled` shows as `True`.

**If it fails:** the usual causes are a password that doesn't meet the domain rules, or a logon name that already exists.

> **Closing note:** Accounts created with New-ADUser. Existence and properties confirmed with Get-ADUser.

**Bulk version:** [add-users.ps1](scripts/add-users.ps1) reads a whole spreadsheet.

## A3: create and link a Group Policy

**Request:** apply a setting to everyone in one part of the domain.

**What I did**

1. Created a Group Policy Object (GPO) in the Group Policy Management Console.
2. Linked it to an organisational unit (OU).
3. Ran `gpupdate /force` to apply it.
4. Ran `gpresult /r` to confirm it had applied.

**Commands**

```
gpupdate /force
gpresult /r
```

**Pass criteria**

- `gpresult /r` lists the policy under applied Group Policy Objects.
- The setting works for accounts in the OU and not for accounts outside it.

**If it doesn't apply:** check that the user or computer is in the linked OU, that the link is enabled, and that nothing is filtering the policy out.

> **Closing note:** GPO created and linked to the OU. Applied with gpupdate and confirmed with gpresult.

## A4: fix Group Policy error 1129

**Problem:** Group Policy failed to process on a Windows 11 client with Event ID 1129, which means it could not contact a domain controller. [Ticket 19](tickets.md#ticket-19-group-policy-error-1129) records the first stage, where I found the error but had not fixed it yet.

**Cause:** the client's DNS settings were wrong, so it could not reach the domain properly.

**What I did**

1. Checked the connection to the domain controller and whether DNS could find the domain.
2. Changed the client's preferred DNS server to the address of the Windows Server 2022 domain controller.
3. Ran `gpupdate /force` to confirm Group Policy processed successfully.

**Commands for these checks**

```
ping 192.168.56.10
nslookup hakanlab.local
nltest /dsgetdc:hakanlab.local
gpupdate /force
```

**Pass criteria**

- The client can find and contact the domain controller.
- `gpupdate /force` finishes without an error.
- No new 1129 events appear in the System log.

**Why DNS matters here:** a domain computer uses DNS to find its domain controller. If it asks a DNS server that doesn't know the domain, it can have internet access and still fail to get its policies.

> **Closing note:** Cause was the client's DNS setting. Pointed preferred DNS to the domain controller. Domain connection restored and Group Policy processing confirmed with gpupdate.

## A5: control folder access with groups

**Request:** let approved people open a folder, and keep everyone else out.

**What I did**

1. Used an Active Directory security group for the people who needed access.
2. Gave that group **Read & execute** in the folder's NTFS permissions.
3. Tested with accounts in different groups.

**Permissions**

| Who | Access |
| --- | --- |
| Approved security group | Read & execute |
| Accounts outside the group | None |

**Pass criteria**

- An account in the group can open files but cannot change them.
- An account outside the group is refused.

**If the result is wrong:** check inherited permissions and the share permissions. The user also needs to sign out and in again after being added to a group.

> **Closing note:** Read & execute granted through a security group. Tested with accounts in different groups.

## A6: build an IT equipment register

**Request:** keep one reliable record of IT equipment.

**What I did:** created a structured register with these fields.

| Field | Why it matters |
| --- | --- |
| Device hostname | Matches the record to the device on the network |
| Manufacturer and model | Needed for parts, drivers and warranty |
| Serial number | Identifies the exact device |
| Operating system | Shows what needs updating |
| Hardware specifications | Helps decide what to upgrade or replace |
| Asset status | Shows if it is in use, spare, in repair or retired |

**Pass criteria**

- Every device has one record, and no serial number appears twice.
- A random device can be matched to its record.

> **Closing note:** Register created with hostname, make, model, serial number, operating system, specifications and status.

**Script:** [equipment-list.ps1](scripts/equipment-list.ps1) collects most of these details from a Windows computer.

## A7: manage Microsoft 365 users and mailboxes

**Setup:** a Microsoft 365 trial tenant for my home lab.

**Request:** manage users and licences, and set up a shared IT support inbox that several people can use without sharing a password.

**What I did**

1. Managed user accounts and assigned licences in the Microsoft 365 admin centre.
2. Created a shared mailbox to act as an IT support inbox.
3. Gave the user two permissions in the Exchange admin centre.

| Permission | What it allows |
| --- | --- |
| Full Access | Open and manage the mailbox |
| Send As | Send email from the shared address |

**How I checked it worked:** I opened Outlook as the assigned user, opened the shared mailbox, then sent and received test emails.

**If it fails:** check that both permissions are there. Someone with only Full Access can read the mailbox but can't send from its address.

> **Closing note:** Accounts managed and licences assigned. Shared mailbox created, access given, and sending and receiving tested in Outlook.

*Written up afterwards from memory. The original screenshots are unavailable.*

## A8: enrol a Windows device in Intune

**Setup:** a Windows 11 virtual machine, not my main PC.

**Request:** bring a Windows device under central management.

**What I did**

1. On the virtual machine, opened **Settings > Accounts > Access work or school** and connected my Microsoft 365 work account.
2. In the Intune admin centre, opened **Devices > Windows** and found the device.

**How I checked it worked**

- In Intune: the device name, operating system, compliance status and last check-in time.
- In Windows: the work account showed as connected.

**What I learned:** Intune decides whether a device is compliant. That alone doesn't block anyone. A Conditional Access policy in Entra ID decides whether a non-compliant device can open email.

> **Closing note:** Device enrolled. Management and check-in confirmed in Intune, and the work account confirmed in Windows.

*Written up afterwards from memory. The original screenshots are unavailable.*
