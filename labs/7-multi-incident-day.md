# Module 7: Multi-incident day

[← AI ticket sorter](6-ai-ticket-sorter.md) · [All modules](README.md) · [Main page](../README.md)

Several problems arrive at once. This page is about what to do first, and why.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Unavailable for the original session |
| Scripts on this page | Some of the practice faults were run on a stand-in. The Windows script was only checked for errors |

## Documented experience

- The [19 practice tickets](../tickets.md) and [4 real fixes](../real-fixes.md) each cover one problem at a time.
- The original session's list of faults, order and times are unavailable, so none are given here.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## Deciding the order

![Order for four problems that arrive together](../images/labs/incident-order.svg)

**Who is affected, and is it getting worse?** Those two questions matter more than who is asking. More examples are on [How I'd handle it](../support-scenarios.md).

## Worked example: a password typed into a fake page

> "Got an email saying my Microsoft password expires today, so I put it in. The page went blank. Probably nothing."

1. **Phone the person.** Their mailbox may be in someone else's hands. Thank them for reporting it.
2. **Tell the security team or manager.** In a real company, this happens at the start.
3. **Reset the password** where the account is controlled.
4. **End open sessions.** A new password alone may not remove someone who is already in.
5. **Look for what was left behind:** new sign-in methods, inbox rules that hide or forward mail, and unusual sign-ins.
6. **Find who else got the email**, and warn them.
7. **Write a timeline** with exact times.

## Practice tools

These break one thing at random and don't say what, which makes for realistic practice. Both refuse to run on anything except a VirtualBox virtual machine.

| Script | Possible faults |
| --- | --- |
| [Start-MysteryFault.ps1](windows/Start-MysteryFault.ps1) | Wrong DNS, print spooler off, bad hosts entry, bad proxy, wrong clock |
| [mystery.sh](linux-server/scripts/mystery.sh) | Website stopped, bad settings, full disk, jobs off, wrong DNS, wrong file permissions |

```powershell
.\Start-MysteryFault.ps1           # break something
.\Start-MysteryFault.ps1 -Reveal   # say what it was
.\Start-MysteryFault.ps1 -Undo     # put it back
```

## Marking a practice session

| Question | 0 | 1 | 2 |
| --- | --- | --- | --- |
| Did everyone get a first reply within 10 minutes? | Nobody | Some | All |
| Was the order right, with reasons written down? | No | Partly | Yes |
| Was the cause found? | No | It went away | Proven |
| Was one thing changed at a time? | No | Mostly | Yes |
| Is there proof each fix worked? | No | Some | All |
| Could a stranger follow the notes? | No | Roughly | Yes |

## Review after an incident

1. What happened, and who was affected
2. Timeline
3. The real cause
4. What went well, and what slowed things down
5. Two or three changes, each with a name and a date

---

[← AI ticket sorter](6-ai-ticket-sorter.md) · [All modules](README.md) · [Main page](../README.md)
