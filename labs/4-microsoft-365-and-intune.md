# Module 4: Microsoft 365 and Intune

[← Linux and alerts](3-linux-and-alerts.md) · [All modules](README.md) · [Main page](../README.md) · [Joiners and leavers →](5-joiners-and-leavers.md)

One login for the office network and the cloud, and laptops managed from the cloud.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Partial. My own write-ups are below. The original screenshots are unavailable |
| Scripts on this page | None |

## Documented experience

- [A7: Microsoft 365 users and mailboxes](../admin-projects.md#a7-manage-microsoft-365-users-and-mailboxes). In a trial tenant, I managed users and licences, and set up a shared mailbox with Full Access and Send As.
- [A8: a Windows device in Intune](../admin-projects.md#a8-enrol-a-windows-device-in-intune). I enrolled a Windows 11 virtual machine and checked it in Intune and in Windows.

Both were written up afterwards from memory. Domain sync, Autopilot and Conditional Access rules appear only in the reference design below.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## How the parts connect

![How accounts, device compliance and Conditional Access connect](../images/labs/microsoft-365-chain.svg)

**The key point:** Intune only gives a verdict on the device. Conditional Access reads that verdict and decides whether to let someone in. A non-compliant device isn't blocked by itself.

## Configuration

**Copying accounts to the cloud.** Cloud Sync covers only the folders you list:

```
OU=Staff,DC=hakanlab,DC=local
OU=Leavers,DC=hakanlab,DC=local
OU=Groups,DC=hakanlab,DC=local
```

Administrator accounts sit outside these folders, so they never reach the cloud.

**Compliance policy**

| Setting | Value |
| --- | --- |
| Firewall | Required |
| Antivirus | Required |
| Minimum Windows version | 10.0.26100 (Windows 11, 24H2) |
| Devices with no policy | Treated as not compliant |

**Conditional Access rules**

| Rule | Who | What it does |
| --- | --- | --- |
| CA01 | Everyone | Asks for a second proof |
| CA02 | Everyone | Blocks old sign-in methods that can't ask for one |
| CA03 | Pilot group, Windows only | Needs a compliant device for Microsoft 365 |

Two emergency accounts are left out of all three rules, so one bad rule can't lock out every admin. Each new rule starts in report-only mode.

**Checking an enrolled device**

![Illustration of the device fields to check, not a screenshot](../images/labs/intune-device-fields.svg)

On the device itself, `dsregcmd /status` shows how it is connected. `AzureAdJoined : YES` means joined, and `WorkplaceJoined : YES` means registered.

## Troubleshooting examples

### A new starter's password works in the office but not at home

| Step | What to look at |
| --- | --- |
| Symptom | Windows accepts the password. Microsoft 365 refuses it |
| Check 1 | The account exists in Entra ID, so copying works |
| Check 2 | Compare with someone who can sign in. This account must change its password at next sign-in |
| Cause | A password marked for change isn't copied until the person changes it |
| Fix | Set a new temporary password without that setting |
| Proof | They can sign in from home a few minutes later |

### Signed in, but no mailbox

| Step | What to look at |
| --- | --- |
| Symptom | Sign-in works, but there is no Outlook |
| Check 1 | Look at the licences. There are none |
| Check 2 | Licences come from a group. The person isn't in it |
| Fix | Add them to the group in Active Directory, not a one-off licence |
| Proof | The licence appears, then the mailbox |

### Several laptops lose email at once

| Step | What to look at |
| --- | --- |
| Symptom | Two people on work laptops are refused, and both worked yesterday |
| Check 1 | The sign-in log shows CA03 refused them: device not compliant |
| Check 2 | In Intune, only "minimum Windows version" fails |
| Check 3 | The audit log shows that number was changed today |
| Fix | Correct the number and sync one device |
| Proof | The device is compliant, and email opens |

## References

- [Microsoft: Cloud Sync questions and answers](https://learn.microsoft.com/en-us/entra/identity/hybrid/cloud-sync/reference-cloud-sync-faq)
- [Microsoft: emergency access accounts](https://learn.microsoft.com/en-us/entra/identity/role-based-access-control/security-emergency-access)
- [Microsoft: Windows compliance settings](https://learn.microsoft.com/en-us/intune/device-security/compliance/ref-windows-settings)

---

[← Linux and alerts](3-linux-and-alerts.md) · [All modules](README.md) · [Main page](../README.md) · [Joiners and leavers →](5-joiners-and-leavers.md)
