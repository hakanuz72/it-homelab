# Module 2: Firewall and networks

[← Service desk](1-service-desk.md) · [All modules](README.md) · [Main page](../README.md) · [Linux and alerts →](3-linux-and-alerts.md)

A firewall that keeps staff, servers and guests apart, with a test to prove it.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Unavailable for the original firewall |
| Scripts on this page | Checked for errors, not run on a live network |

## Documented experience

- [Ticket 15](../write-ups.md#ticket-15-connected-but-websites-wont-load): found and fixed a DNS fault remotely, with screenshots.
- [Group Policy error 1129](../admin-projects.md#a4-fix-group-policy-error-1129): traced a domain fault to the client's DNS setting.
- [Internet slower than expected](../real-fixes.md#fix-b-internet-slower-than-expected): a real fault on my home network.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## Network plan

![Staff, server and guest networks joined by one firewall](../images/labs/network-plan.svg)

| Network | Range | Gateway | Addresses from | DNS server |
| --- | --- | --- | --- | --- |
| Servers | 192.168.56.0/24 | 192.168.56.1 | Fixed | Domain controller |
| Staff | 10.10.20.0/24 | 10.10.20.1 | DHCP, .100 to .199 | Domain controller |
| Guests | 10.10.30.0/24 | 10.10.30.1 | DHCP, .100 to .199 | Firewall |

**Why staff use the domain controller for DNS:** only that server knows where the domain is. A public DNS server gives them the internet, but not sign-in or shared drives.

## Configuration

The design uses OPNsense in VirtualBox, with one adapter for the internet and three internal networks.

**Aliases** give addresses and ports a readable name:

| Name | Contents |
| --- | --- |
| `PRIVATE_NETS` | 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 |
| `SRV_DC` | 192.168.56.10 |
| `SRV_LINUX` | 192.168.56.30 |
| `PORTS_AD` | 53, 88, 123, 135, 389, 445, 464, 636, 3268, 3269, 49152:65535 |

**Staff rules, in order**

| # | Action | To | Port | Why |
| --- | --- | --- | --- | --- |
| 1 | Pass | `SRV_DC` | `PORTS_AD` | Sign-in, DNS, Group Policy, file shares |
| 2 | Pass | `SRV_DC` | Ping | Basic testing |
| 3 | Pass | `SRV_LINUX` | 80 | Intranet page |
| 4 | Block, log | `PRIVATE_NETS` | Any | Nothing else inside |
| 5 | Pass | Any | Any | Internet |

**Guest rules, in order**

![Illustration of the guest firewall rules, not a screenshot](../images/labs/guest-rules.svg)

A guest trying to open a shared folder on port 445 skips rule 1, matches rule 2 and is blocked. Rule 4 is never read.

## Testing it

[Test-Segmentation.ps1](windows/Test-Segmentation.ps1) tries 11 connections and compares each with what should happen. It changes nothing.

```powershell
.\Test-Segmentation.ps1 -Network Staff | Format-Table -AutoSize
.\Test-Segmentation.ps1 -Network Guest | Format-Table -AutoSize
```

**What should happen:**

| Target | Staff | Guest |
| --- | --- | --- |
| Domain controller: DNS, sign-in, files | Open | Blocked |
| Domain controller: Remote Desktop | Blocked | Blocked |
| Linux server: intranet page | Open | Blocked |
| Linux server: SSH and monitoring | Blocked | Blocked |
| Firewall admin page | Blocked | Blocked |
| Internet | Open | Open |

**"Blocked" only means nothing answered.** A service that is switched off looks the same as one the firewall stops. Check from the server network first that Remote Desktop, SSH and monitoring are running.

## Troubleshooting examples

### No network at all

| Step | What to look at |
| --- | --- |
| Symptom | "My computer says no internet" |
| Check 1 | `ipconfig /all` shows an address starting with 169.254 |
| What it means | The PC asked for an address and nobody answered |
| Check 2 | Is the DHCP range for that network switched on, and is it full? |
| Fix | Correct the range, then run `ipconfig /renew` |
| Proof | The PC gets an address in the right range |

### Internet works, but nothing internal does

| Step | What to look at |
| --- | --- |
| Symptom | Websites open. Shared drives and the intranet don't |
| Check 1 | `Test-NetConnection 192.168.56.10 -Port 445` succeeds, so the path is fine |
| Check 2 | `Resolve-DnsName hakanlab.local` fails, so it is DNS |
| Check 3 | `ipconfig /all` shows a public DNS server |
| Fix | Give staff the domain controller as their DNS server through DHCP |
| Proof | The name resolves and the drive opens |

### Guests can reach the server

| Step | What to look at |
| --- | --- |
| Symptom | None. Nobody complains about having too much access |
| Check 1 | Run the guest test. Lines that should be blocked are open |
| Check 2 | Read the rules from the top. "Pass to anywhere" sits above the block |
| Fix | Move the block above the pass, then clear old connections |
| Proof | The guest test passes in full |

## References

- [OPNsense: firewall rules](https://docs.opnsense.org/manual/firewall.html)
- [OPNsense: DHCP and DNS](https://docs.opnsense.org/manual/dnsmasq.html)
- [Microsoft: ports used by Active Directory](https://learn.microsoft.com/en-us/troubleshoot/windows-server/identity/config-firewall-for-ad-domains-and-trusts)

---

[← Service desk](1-service-desk.md) · [All modules](README.md) · [Main page](../README.md) · [Linux and alerts →](3-linux-and-alerts.md)
