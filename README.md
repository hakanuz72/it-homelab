# IT home lab

[![Checks](https://github.com/hakanuz72/it-homelab/actions/workflows/checks.yml/badge.svg)](https://github.com/hakanuz72/it-homelab/actions/workflows/checks.yml)

**Hakan Uzel** · Entry-level IT support, Melbourne · Microsoft Azure Fundamentals (AZ-900) · [LinkedIn](https://www.linkedin.com/in/hakan-uzel-a68a19376/)

I built a small office network at home to practise IT support, and I write up what I fix. This is self-directed work, not a paid IT job.

## Start here

| Example | What it shows |
| --- | --- |
| [Real fix: a noisy PC, fixed for $0](real-fixes.md#fix-a-noisy-desktop-pc) | Testing one thing at a time, BIOS settings, avoiding an unneeded purchase |
| [Building an Active Directory network](#building-an-active-directory-network) | Users, groups, password resets, domain join, shared drives |
| [Ticket 15: connected, but websites won't load](#ticket-15-connected-but-websites-wont-load) | Remote support, network tests, finding the cause |
| [Ticket 16: BitLocker won't turn on](#ticket-16-bitlocker-wont-turn-on) | Reading an error, fixing the cause, protecting the recovery key |

## What's in this portfolio

| Section | What it is |
| --- | --- |
| [4 real fixes](real-fixes.md) | Real problems on my own PCs and home network |
| [8 admin projects](admin-projects.md) | Active Directory, PowerShell, Group Policy, Microsoft 365 and Intune |
| [19 practice tickets](tickets.md) | Common support requests, worked through in my lab |
| [How I'd handle it](support-scenarios.md) | My approach to seven support scenarios |
| [Troubleshooting guides](guides.md) and [admin guides](admin-guides.md) | Short steps for common jobs, with scripts |
| [7 lab modules](labs/README.md) | Reference designs, diagrams and scripts by topic |
| [Script tests](tests/README.md) | Checks that run by themselves on every change |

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

**Worth knowing:** automatic DNS brings the internet back, but a computer on a domain also needs a DNS server that knows the domain. [Project A4](admin-projects.md#a4-fix-group-policy-error-1129) covers that fault.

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

## Lab modules

Each module page keeps my documented experience apart from a reference design that explains the topic.

| No. | Module | Tools in the reference design |
| --- | --- | --- |
| 1 | [Service desk](labs/1-service-desk.md) | Jira Service Management |
| 2 | [Firewall and networks](labs/2-firewall-and-networks.md) | OPNsense, DHCP, DNS, PowerShell |
| 3 | [Linux and alerts](labs/3-linux-and-alerts.md) | Ubuntu, Docker, nginx, Uptime Kuma, Bash |
| 4 | [Microsoft 365 and Intune](labs/4-microsoft-365-and-intune.md) | Entra ID, Intune, Conditional Access, Exchange Online |
| 5 | [Joiners and leavers](labs/5-joiners-and-leavers.md) | PowerShell, Active Directory, Microsoft Graph |
| 6 | [AI ticket sorter](labs/6-ai-ticket-sorter.md) | Python, Jira API, a local AI model |
| 7 | [Multi-incident day](labs/7-multi-incident-day.md) | Priorities, security response, practice faults |

All seven are marked previously completed (self-reported). Some original evidence is unavailable, and [the module index](labs/README.md) shows what is documented for each one.
