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
- Real screenshots are on the [main page](../README.md) and the [practice tickets](../tickets.md).

## How far the scripts have been tested

None of the scripts has been run on a live network yet. Take a snapshot first.

| Script | Tested how |
| --- | --- |
| Starter, leaver, restore and directory setup | Run against a stand-in for Active Directory |
| Disk check, backup and restore | Run against a stand-in for Docker and the monitoring server |
| Ticket sorter | Run against stand-ins for Jira and the AI model |
| Linux practice faults | Four of six run on a stand-in |
| Linux setup, firewall test, Windows practice faults | Checked for errors only |
