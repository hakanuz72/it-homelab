# Admin guides and scripts

[Back to the main page](README.md)

Step-by-step guides for common support jobs. These are procedures. For work I have completed, see my [admin projects](admin-projects.md) and [tickets](tickets.md).

| Guide | Tools |
| --- | --- |
| [Unlock a locked account](#unlock-a-locked-account) | Active Directory, Event Viewer |
| [Add new starters from a spreadsheet](#add-new-starters-from-a-spreadsheet) | PowerShell |
| [Turn off a leaver's account](#turn-off-a-leavers-account) | PowerShell |
| [Apply a Group Policy setting](#apply-a-group-policy-setting) | Group Policy |
| [Fix Group Policy error 1129](#fix-group-policy-error-1129) | DNS, Group Policy |
| [Give one group access to a folder](#give-one-group-access-to-a-folder) | NTFS permissions |
| [Keep an equipment list](#keep-an-equipment-list) | PowerShell |
| [Set up a Microsoft 365 user and shared mailbox](#set-up-a-microsoft-365-user-and-shared-mailbox) | Microsoft 365 admin centre |
| [Enrol a Windows 11 PC in Intune](#enrol-a-windows-11-pc-in-intune) | Intune, Entra ID |

## Unlock a locked account

1. Confirm who the person is, using the organisation's identity check.
2. Check the account is locked: `Search-ADAccount -LockedOut`
3. Find the cause before unlocking. On the domain controller, open the Security log and look for **Event ID 4740**. It names the computer that caused the lockout.
4. Check that computer for an old saved password, mapped drive or scheduled task.
5. Unlock the account: `Unlock-ADAccount -Identity username`

**Check it worked:** the person can sign in, and no new 4740 events appear.

**Escalate if:** it keeps locking, or the lockouts come from a computer nobody recognises.

## Add new starters from a spreadsheet

1. Fill in a copy of [users-example.csv](scripts/users-example.csv).
2. Do a practice run that changes nothing: `.\add-users.ps1 -CsvPath .\users.csv -WhatIf`
3. Run it for real: `.\add-users.ps1 -CsvPath .\users.csv`
4. Read the results. Anyone who already has an account is skipped, and any row that didn't work says why.

**Check it worked:** the new users are in the right folder and group, and are asked for a new password at first sign-in.

**Script:** [add-users.ps1](scripts/add-users.ps1)

## Turn off a leaver's account

1. Confirm the request and the leaving date with the manager or HR.
2. Do a practice run: `.\disable-user.ps1 -Username username -WhatIf`
3. Run it for real. It saves a list of the account's groups, disables it, then removes it from them.

The account is disabled, not deleted, so its files and mail are not lost.

**Script:** [disable-user.ps1](scripts/disable-user.ps1)

## Apply a Group Policy setting

Example: stop students opening Control Panel.

1. Open **Group Policy Management** and right-click the folder (OU) that holds the students.
2. Choose **Create a GPO in this domain, and Link it here**, and give it a clear name.
3. Edit it: **User Configuration > Policies > Administrative Templates > Control Panel**.
4. Turn on **Prohibit access to Control Panel and PC settings**.
5. On a test PC, sign in as a student and run `gpupdate /force`.

**Check it worked:** `gpresult /r` lists the policy, a student is blocked and a staff account is not.

## Fix Group Policy error 1129

This error means the PC could not reach a domain controller.

1. Test the connection to the server: `ping` its address.
2. Test DNS: `nslookup hakanlab.local`
3. Test finding a domain controller: `nltest /dsgetdc:hakanlab.local`
4. If the ping works but the other two fail, check the PC's DNS setting. It should point to the domain controller.
5. Correct it, then run `gpupdate /force`.

**Check it worked:** the update finishes without an error and no new 1129 events appear.

## Give one group access to a folder

1. Create a security group for the people who need access. Avoid adding people one at a time.
2. Open the folder's **Properties > Security > Advanced**.
3. Turn off inheritance, choosing to convert the existing permissions.
4. Remove **Users**. Keep **SYSTEM** and **Administrators**.
5. Add the group with the least access it needs, such as **Read & execute**.

**Check it worked:** a group member can open the folder, and someone outside the group cannot.

## Keep an equipment list

1. Run `.\equipment-list.ps1 -CsvPath .\equipment.csv -Location "Office"` on each Windows computer.
2. Add who uses it with `-AssignedTo`, and its status with `-Status`: In use, Spare, In repair or Retired.
3. Run it again whenever a device is moved, repaired or retired. It updates that computer's row instead of adding another.

**Script:** [equipment-list.ps1](scripts/equipment-list.ps1)

## Set up a Microsoft 365 user and shared mailbox

**New user**

1. In the Microsoft 365 admin centre, go to **Users > Active users > Add a user**.
2. Enter their details and assign a licence.
3. Add them to the groups they need.
4. Check multi-factor authentication (MFA) is required for them.

**Shared mailbox**

1. Go to **Teams & groups > Shared mailboxes > Add a shared mailbox**.
2. Enter a name and email address.
3. Add the people who need to read and reply.
4. Block sign-in on the mailbox's own account, so nobody can log in to it directly.

**Check it worked:** the user can sign in, and the shared mailbox appears in Outlook for its members.

## Enrol a Windows 11 PC in Intune

1. Check the user has an Intune licence.
2. On the PC, go to **Settings > Accounts > Access work or school > Connect**.
3. To join the PC to the organisation, choose **Join this device to Microsoft Entra ID**, then sign in with the work account.
4. In the Intune admin centre, go to **Devices > All devices**.

**Check it worked:** the PC is in the list, and shows as compliant once its policies apply.

**Common problem:** joining Entra ID needs Windows Pro, Enterprise or Education. Windows Home can't do it.
