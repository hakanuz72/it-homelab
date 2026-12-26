# Module 1: Service desk

[All modules](README.md) · [Main page](../README.md) · [Firewall and networks →](2-firewall-and-networks.md)

How a small IT help desk takes in, sorts, fixes and closes requests.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Unavailable for the original ticket system |
| Scripts on this page | None |

## Documented experience

- [19 practice tickets](../tickets.md) covering Windows, networking, Active Directory, backup and PowerShell. Several include screenshots.
- [4 real fixes](../real-fixes.md) on my own PCs and home network, written up the same way.
- [Troubleshooting guides](../guides.md) for internet, printer and Windows Update faults.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## Ticket flow

![Ticket flow from new to closed](../images/labs/service-desk-flow.svg)

## The portal

People report symptoms, not causes, so each form uses the words they would use.

![Illustration of a help desk portal, not a screenshot](../images/labs/service-desk-portal.svg)

## Configuration

**Priority comes from two facts:** how many people are affected, and how badly their work is stopped.

| | Work has stopped | Work is harder | A question or a wish |
| --- | --- | --- | --- |
| **Many people** | High | High | Low |
| **One person** | Medium | Medium or Low | Low |
| **Security risk** | High | High | High |

**Example time targets**, counted in business hours and paused while waiting for the customer:

| | High | Medium | Low |
| --- | --- | --- | --- |
| First reply | 1 hour | 4 hours | 1 working day |
| Fix or plan | 8 hours | 2 working days | 5 working days |

**Example queue** for open tickets that nobody has taken yet, in Jira's search language:

```
project = HELP AND statusCategory != Done AND assignee is EMPTY ORDER BY priority DESC, created ASC
```

**Words that matter**

| Term | Meaning |
| --- | --- |
| Incident | Something is broken |
| Service request | Someone needs something new |
| Problem | The hidden cause behind repeated incidents |
| Change | A planned alteration, with a way to undo it |

## Troubleshooting examples

### Customers can't find the form for a lost phone

| Step | What to look at |
| --- | --- |
| Symptom | A lost phone was logged as a broken mouse |
| Check 1 | Open the portal as a customer, not as an admin |
| Check 2 | Find the form in the settings. It exists |
| Check 3 | Look at its portal group. It has none, so customers can't see it |
| Fix | Add it to a group and use plain words, such as "lost phone" |
| Proof | A customer account can find it and log a ticket |

### A ticket is overdue before anyone starts work

| Step | What to look at |
| --- | --- |
| Symptom | A ticket logged on Friday evening is late by Saturday |
| Check 1 | Work out the business hours by hand |
| Check 2 | Compare that with the timer's calendar and time zone |
| Likely cause | The timer is counting nights and weekends |
| Fix | Use a Monday to Friday calendar in Melbourne time |
| Proof | A new ticket gets a due time in business hours |

## What a good closing note looks like

> Account was locked by repeated wrong passwords. The lockout event on the domain controller named the user's old phone, which still had last month's password saved. Unlocked the account and updated the phone. No new lockout after ten minutes, and the user confirmed sign-in works.

*Example only.* The [ticket notes template](templates/ticket-notes-template.md) has the headings.

---

[All modules](README.md) · [Main page](../README.md) · [Firewall and networks →](2-firewall-and-networks.md)
