# All 19 practice tickets

[Back to the main page](README.md)

These are practice tickets from my home lab and my own PC. An **incident** is something broken. A **request** is someone needing something.

| No. | Ticket | Area | Type |
| --- | --- | --- | --- |
| [1](#ticket-1-slow-pc) | Slow PC | Windows | Incident |
| [2](#ticket-2-windows-update-stuck) | Windows Update stuck | Windows | Incident |
| [3](#ticket-3-no-sound) | No sound | Windows | Incident |
| [4](#ticket-4-printer-not-printing) | Printer not printing | Printer | Incident |
| [5](#ticket-5-access-denied-to-a-folder) | Access denied to a folder | Permissions | Incident |
| [6](#ticket-6-websites-not-loading) | Websites not loading | Network | Incident |
| [7](#ticket-7-network-connection-test) | Network connection test | Network | Request |
| [8](#ticket-8-connected-but-no-internet) | Connected but no internet | Network | Incident |
| [9](#ticket-9-new-starter-needs-an-account) | New starter needs an account | Active Directory | Request |
| [10](#ticket-10-user-cant-log-in) | User can't log in | Active Directory | Incident |
| [11](#ticket-11-user-needs-department-access) | User needs department access | Active Directory | Request |
| [12](#ticket-12-user-needs-a-shared-folder) | User needs a shared folder | Active Directory | Request |
| [13](#ticket-13-new-computer-needs-to-join-the-domain) | New computer needs to join the domain | Active Directory | Request |
| [14](#ticket-14-shared-folder-as-a-network-drive) | Shared folder as a network drive | Active Directory | Request |
| [15](write-ups.md#ticket-15-connected-but-websites-wont-load) | ⭐ Connected, but websites won't load | Remote support | Incident |
| [16](write-ups.md#ticket-16-bitlocker-wont-turn-on) | ⭐ BitLocker won't turn on | Encryption | Incident |
| [17](#ticket-17-restore-a-deleted-file) | Restore a deleted file | Backup | Request |
| [18](#ticket-18-collect-system-details-with-powershell) | Collect system details with PowerShell | PowerShell | Request |
| [19](#ticket-19-group-policy-error-1129) | Group Policy error 1129 | Event Viewer | Incident |

⭐ Full write-up with screenshots.

## Windows

### Ticket 1: slow PC

- **Checked:** Task Manager, startup apps and disk space.
- **Fixed:** turned off startup apps that weren't needed, cleared storage and restarted.
- **Result:** the PC started faster.

### Ticket 2: Windows Update stuck

- **Checked:** the Windows Update page and its error.
- **Fixed:** ran the Windows Update troubleshooter, restarted and tried again.
- **Result:** the update finished.

### Ticket 3: no sound

- **Checked:** output device, volume and mute, then ran the audio troubleshooter.
- **Fixed:** selected the correct output device.
- **Result:** sound played.

### Ticket 4: printer not printing

- **Checked:** default printer, print queue and connection.
- **Fixed:** cleared the stuck queue, added the printer again and checked its settings.
- **Result:** the queue was clear and the steps became a [printer guide](guides.md#printer-not-printing).

### Ticket 5: access denied to a folder

- **Checked:** the folder's security settings and current permissions.
- **Fixed:** updated the permissions on the test folder.
- **Result:** the folder opened.

## Network

### Ticket 6: websites not loading

- **Checked:** network connection, browser and DNS settings.
- **Fixed:** corrected the DNS settings.
- **Result:** websites loaded.

### Ticket 7: network connection test

- **Checked:** `ipconfig` for the address, `ping` for the connection, `nslookup` for DNS and `tracert` for the route.
- **Fixed:** nothing needed fixing.
- **Result:** confirmed the connection and DNS were working.

![Command Prompt showing ipconfig and two successful ping tests](images/network-tests.png)

### Ticket 8: connected but no internet

- **Checked:** manual IP settings and the default gateway.
- **Fixed:** corrected the gateway.
- **Result:** the internet worked again.

## Active Directory

### Ticket 9: new starter needs an account

- **Checked:** the username format and the right department group.
- **Done:** created the account, set a first password and added the user to the group.
- **Result:** the account showed in Active Directory.

### Ticket 10: user can't log in

- **Checked:** the account existed, and its status.
- **Fixed:** reset the password. Active Directory can also make the user choose a new one at next sign-in.
- **Result:** the password was updated.

### Ticket 11: user needs department access

- **Checked:** the user's account and which group gives the access.
- **Done:** added the user to that security group.
- **Result:** the new membership showed in Active Directory.

### Ticket 12: user needs a shared folder

- **Checked:** the folder's permissions and the user's groups.
- **Done:** updated the user's access.
- **Result:** the user could open the folder.

### Ticket 13: new computer needs to join the domain

- **Checked:** the computer could reach the server, and the domain name was right.
- **Done:** joined the Windows 11 computer to the domain and restarted it.
- **Result:** a domain user could sign in.

### Ticket 14: shared folder as a network drive

- **Checked:** the computer was on the domain, the folder existed, and the path and permissions were right.
- **Done:** opened the folder over the network and mapped it.
- **Result:** the folder showed in This PC as Z:.

## Backup, PowerShell and Event Viewer

### Ticket 17: restore a deleted file

- **Checked:** File History had no local backup drive to use.
- **Done:** pointed File History at a network folder, backed up a test file, deleted it, then restored it.
- **Result:** the file came back to its original folder with its text intact.

### Ticket 18: collect system details with PowerShell

- **Done:** used `whoami`, `hostname`, `Get-ComputerInfo`, `systeminfo`, `Get-NetIPAddress` and `Get-Service`.
- **Result:** collected the account, computer name, Windows version, network address and service status. Nothing was changed.

### Ticket 19: Group Policy error 1129

- **Checked:** the System log in Event Viewer, filtered to warnings and errors.
- **Found:** Event ID 1129. Group Policy failed because the computer could not contact a domain controller.
- **Result:** found the likely cause, a connection problem between the computer and the domain. I did not make a repair in this ticket.
- **Update:** later fixed. See [project A4](admin-projects.md#a4-fix-group-policy-error-1129).
