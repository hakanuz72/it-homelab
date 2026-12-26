# Lab modules

[Back to the main page](../README.md)

Seven topics from running IT in a small office. Each page keeps two things apart:

- **Documented experience:** work I did, with links to where it is written up.
- **Reference design:** diagrams, settings, scripts and worked examples that explain the topic. These were written in December 2026.

| No. | Module | Reference design covers | Documented experience |
| --- | --- | --- | --- |
| 1 | [Service desk](1-service-desk.md) | Ticket flow, priorities and queues | Tickets and fixes in this repository |
| 2 | [Firewall and networks](2-firewall-and-networks.md) | Separate staff, server and guest networks | DNS faults, with screenshots |
| 3 | [Linux and alerts](3-linux-and-alerts.md) | Web server, monitoring, backup and rebuild | None in this repository |
| 4 | [Microsoft 365 and Intune](4-microsoft-365-and-intune.md) | Accounts, licences, devices and access rules | Two write-ups from memory |
| 5 | [Joiners and leavers](5-joiners-and-leavers.md) | PowerShell for starters and leavers | One write-up, four practice tickets |
| 6 | [AI ticket sorter](6-ai-ticket-sorter.md) | Local AI suggestions with human approval | None for the sorter itself |
| 7 | [Multi-incident day](7-multi-incident-day.md) | Handling several problems at once | Single-problem tickets only |

## Status

All seven are marked **previously completed (self-reported)**. That refers to earlier home lab work on these topics, not to the designs on these pages. Where the original evidence is unavailable, the page says so.

## Pictures

- Diagrams show how the design fits together.
- Pictures with a yellow bar are illustrations. They are redrawn to explain a screen and are not screenshots.
- Real screenshots are on the [write-ups page](../write-ups.md) and the [practice tickets](../tickets.md).

## How far the scripts have been tested

None of the scripts has been run on a live network yet. Take a snapshot first. The [tests](../tests/README.md) run on GitHub with every change.

| Script | Tested how |
| --- | --- |
| Starter, leaver and restore | Automatic tests against a stand-in for Active Directory |
| Backup and restore | Automatic tests against stand-ins, and with the real containers on GitHub |
| Disk check | Automatic tests against a stand-in for the monitoring server |
| Ticket sorter | Automatic tests against stand-ins for Jira and the AI model |
| Directory setup | Run by hand against a stand-in for Active Directory |
| Linux practice faults | Four of six run by hand on a stand-in |
| Linux setup, firewall test, Windows practice faults | Checked for errors only |
