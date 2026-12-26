# IT home lab

**Hakan Uzel** · Entry-level IT support, Melbourne · Microsoft Azure Fundamentals (AZ-900) · [LinkedIn](https://www.linkedin.com/in/hakan-uzel-a68a19376/)

I built a small office network at home to practise IT support. This site has **19 practice tickets**, **8 admin projects** and **4 real fixes** from my own computers and home network. It is self-directed work, not a paid IT job.

## Start with these four

| Example | What it shows |
| --- | --- |
| [Real fix: a noisy PC, fixed for $0](real-fixes.md#fix-a-noisy-desktop-pc) | Testing one thing at a time, BIOS settings, avoiding an unneeded purchase |
| [Building an Active Directory network](#building-an-active-directory-network) | Users, groups, password resets, domain join, shared drives |
| [Ticket 15: connected, but websites won't load](#ticket-15-connected-but-websites-wont-load) | Remote support, network tests, finding the cause |
| [Ticket 16: BitLocker won't turn on](#ticket-16-bitlocker-wont-turn-on) | Reading an error, fixing the cause, protecting the recovery key |

**More:** [8 admin projects: Active Directory, PowerShell, Microsoft 365 and Intune](admin-projects.md) · [all 4 real fixes](real-fixes.md) · [all 19 practice tickets](tickets.md) · [troubleshooting guides](guides.md) · [admin guides and PowerShell scripts](admin-guides.md)

## The lab

![Diagram of the lab: a Windows Server 2022 machine and a Windows 11 machine on one virtual network](images/lab-diagram.svg)

## Building an Active Directory network

**Goal:** set up the kind of network a small office uses, then do everyday support tasks on it.

1. Set up Windows Server 2022 as the domain controller for `hakanlab.local`, with DNS.
2. Created user accounts and security groups.
3. Reset passwords and checked account status.
4. Joined the Windows 11 computer to the domain and signed in with a domain account.
5. Shared a folder, set who could open it, and mapped it as the Z: drive.

**Result:** a domain user could sign in on the Windows 11 computer and open the shared folder.

**Test users in Active Directory**

![Active Directory Users and Computers showing the test users and groups](images/active-directory-users.png)

**Windows 11 computer joined to the domain**

![Windows settings showing the computer is a member of hakanlab.local](images/domain-join.png)

**Shared folder permissions**

![Security tab of the shared folder showing read access for a test user](images/shared-folder-permissions.png)

**Shared folder mapped as Z:**

![Map Network Drive window with the shared folder set as drive Z](images/mapped-drive.png)

## Ticket 15: connected, but websites won't load

**Problem:** the PC showed a network connection, but no websites would open.

![Browser showing You're not connected, with DNS set manually to 10.10.10.10](images/dns-before.png)

**Checks**, done remotely using AnyDesk:

| Test | Result | What it told me |
| --- | --- | --- |
| `ping 8.8.8.8` | Replied, 0% loss | The internet connection was working |
| `ping google.com` | Could not find host | Names were not being turned into addresses |
| `nslookup google.com` | Timed out | DNS was the problem |

![Command Prompt showing the three tests](images/dns-test.png)

**Cause:** DNS had been set manually to 10.10.10.10, and lookups were timing out.

**Fix:** set DNS back to automatic (DHCP), then ran the tests again.

![Network settings showing DNS set to Automatic (DHCP)](images/dns-after.png)

**Result:** websites loaded again.

![Google loading in the browser through the remote session](images/websites-loading.png)

## Ticket 16: BitLocker won't turn on

**Problem:** BitLocker would not turn on for the Windows 11 virtual machine. The error said there was no compatible TPM, the security chip BitLocker uses.

**Checks**

- Confirmed BitLocker was available for the C: drive.
- Read the TPM error and reviewed the BitLocker policy settings.
- Checked the virtual machine's settings in VirtualBox.

**Fix**

1. Turned on TPM 2.0 in the virtual machine's settings.
2. Ran the BitLocker setup again.
3. Saved the recovery key somewhere outside the encrypted drive.
4. Ran the system check and finished the encryption.

**Result:** BitLocker showed as on for the C: drive, and the recovery key was backed up.

![BitLocker Drive Encryption showing C: BitLocker on](images/bitlocker-on.png)
