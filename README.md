# IT support home lab

**Hakan Uzel** · Entry-level IT support, Melbourne · Microsoft Azure Fundamentals (AZ-900) · [LinkedIn](https://www.linkedin.com/in/hakan-uzel-a68a19376/)

I built a small office network at home to practise IT support, and I write up what I fix. This is self-directed work, not a paid IT job.

## Short on time? Read these three

| Example | Problem | Outcome |
| --- | --- | --- |
| [Websites won't load](write-ups.md#ticket-15-connected-but-websites-wont-load) | A PC was connected, but no websites opened | Used three network tests to find a DNS fault, and fixed it over a remote session |
| [BitLocker won't turn on](write-ups.md#ticket-16-bitlocker-wont-turn-on) | Drive encryption failed with a TPM error | Turned on the virtual machine's TPM, encrypted the drive and backed up the recovery key |
| [Noisy PC](real-fixes.md#fix-a-noisy-desktop-pc) | A constant hum from my own desktop | Tested one part at a time, found the fan and fixed it in the BIOS for $0 |

## Skills, and where to see them

| Skill | What I did | Proof |
| --- | --- | --- |
| Active Directory | Built a domain, created users and groups, reset passwords, unlocked accounts | [Screenshots](write-ups.md#building-an-active-directory-network), [write-up](admin-projects.md#a1-unlock-a-locked-account) |
| Windows 11 | Domain join, BitLocker, updates, printing, sound and slow PCs | [Screenshots](write-ups.md#ticket-16-bitlocker-wont-turn-on), [tickets](tickets.md#windows) |
| Networking | Traced faults with `ipconfig`, `ping` and `nslookup`, and fixed DNS and gateway settings | [Screenshots](write-ups.md#ticket-15-connected-but-websites-wont-load), [tickets](tickets.md#network) |
| Remote support | Diagnosed and fixed a PC over AnyDesk | [Screenshots](write-ups.md#ticket-15-connected-but-websites-wont-load) |
| File access | Set up a shared folder, permissions and a mapped drive | [Screenshots](write-ups.md#building-an-active-directory-network), [write-up](admin-projects.md#a5-control-folder-access-with-groups) |
| Microsoft 365 | Managed users and licences, and set up a shared mailbox | [Write-up](admin-projects.md#a7-manage-microsoft-365-users-and-mailboxes) |
| Intune | Enrolled a Windows 11 device and checked it | [Write-up](admin-projects.md#a8-enrol-a-windows-device-in-intune) |
| Group Policy | Created and linked a policy, and fixed error 1129 | [Write-up](admin-projects.md#a4-fix-group-policy-error-1129) |
| PowerShell | Created accounts and checked them with commands | [Write-up](admin-projects.md#a2-create-users-with-powershell) |
| Clear notes | Wrote step-by-step guides, including when to escalate | [Guides](guides.md) |

## The lab

![Diagram of the lab: a Windows Server 2022 machine and a Windows 11 machine on one virtual network](images/lab-diagram.svg)

## Everything else

| Section | What it is |
| --- | --- |
| [4 real fixes](real-fixes.md) | Real problems on my own PCs and home network |
| [8 admin projects](admin-projects.md) | Active Directory, PowerShell, Group Policy, Microsoft 365 and Intune |
| [19 practice tickets](tickets.md) | Common support requests, worked through in my lab |
| [How I'd handle it](support-scenarios.md) | My approach to seven support scenarios |
| [Admin guides](admin-guides.md) | Steps for common admin jobs, with scripts |
| [Script tests](tests/README.md) | [![Checks](https://github.com/hakanuz72/it-homelab/actions/workflows/checks.yml/badge.svg)](https://github.com/hakanuz72/it-homelab/actions/workflows/checks.yml) Run by themselves on every change |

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
