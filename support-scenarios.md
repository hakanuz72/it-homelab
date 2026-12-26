# How I'd handle it

[Back to the main page](README.md)

*These are practice scenarios. They show how I would approach a problem. They are not incidents I have worked on.*

| Scenario | Topic |
| --- | --- |
| [The same printer fault keeps coming back](#the-same-printer-fault-keeps-coming-back) | Finding the cause |
| [A shared folder won't open by name](#a-shared-folder-wont-open-by-name) | Network |
| [A Linux service is down after every reboot](#a-linux-service-is-down-after-every-reboot) | Linux |
| [Someone who has left can still read email](#someone-who-has-left-can-still-read-email) | Microsoft 365 |
| [New phone, can't approve sign-ins](#new-phone-cant-approve-sign-ins) | Microsoft 365 |
| [Three problems at 9 am](#three-problems-at-9-am) | Priorities |
| [Should an AI tool answer tickets by itself?](#should-an-ai-tool-answer-tickets-by-itself) | AI |

## The same printer fault keeps coming back

**Situation:** eight tickets this month, and a restart fixes it each time.

Restarting is only a temporary fix, so I'd raise a problem record and look for the cause. I'd check the print spooler, the drivers and the event logs.

## A shared folder won't open by name

**Situation:** the server answers a ping by its address, but the shared folder won't open by name.

1. Check DNS: `nslookup servername`. Does the name lead to the right address?
2. Check file sharing: `Test-NetConnection servername -Port 445`. Is that port blocked?

## A Linux service is down after every reboot

**Situation:** it works when it is started by hand.

1. Check whether it is set to start by itself: `systemctl is-enabled servicename`
2. Read the log from this boot: `journalctl -b -u servicename`
3. If it wasn't enabled, enable it, then reboot to prove that it starts.

## Someone who has left can still read email

**Situation:** their account was disabled ten minutes ago.

Disabling an account doesn't always end sessions that are already open. I'd block sign-in in Entra ID, revoke the active sessions, and check whether company data needs to be removed from their managed phone.

## New phone, can't approve sign-ins

**Situation:** the approval request goes to a phone they have already traded in.

1. Log a ticket and confirm who they are, following the company's process, before changing anything.
2. Ask whether they have another sign-in method that still works.
3. Check the sign-in logs. If anything looks suspicious, escalate to the security team.
4. Remove the old Authenticator registration, or require them to register again. Use a Temporary Access Pass if policy allows it.
5. Help them set up Authenticator on the new phone.
6. Have them sign in and open Outlook to prove it works.
7. Suggest a second approved method, then write up the ticket and close it.

## Three problems at 9 am

**Situation:** ten remote staff can't connect to the VPN, the CEO can't print, and someone clicked a strange link.

1. **The link**, because it could be an active security incident.
2. **The VPN**, because it stops ten people from working.
3. **The printer**, because it affects one person.

I'd reply to all three straight away, and delegate where I can.

## Should an AI tool answer tickets by itself?

Not without a person checking. Even at 90% accuracy, the other 10% could include serious security incidents. It could also give wrong instructions, expose sensitive information, or be manipulated by text inside a ticket.
