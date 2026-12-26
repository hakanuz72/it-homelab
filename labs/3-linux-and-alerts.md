# Module 3: Linux and alerts

[← Firewall and networks](2-firewall-and-networks.md) · [All modules](README.md) · [Main page](../README.md) · [Microsoft 365 and Intune →](4-microsoft-365-and-intune.md)

A Linux server that runs a small website, watches the network and can be rebuilt from files.

| Status | |
| --- | --- |
| Practical completion | Previously completed (self-reported) |
| Original evidence | Unavailable |
| Scripts on this page | Disk check, backup and restore have [automatic tests](../tests/README.md). Part of the practice-fault script was run on a stand-in. The setup script was only checked for errors |

## Documented experience

There is no documented Linux work in this repository yet. The original evidence is unavailable, so this page makes no claims about it.

---

> **Everything below is a reference design with worked examples.** It was written in December 2026 to explain the topic. It isn't a record of the original work, and the scenarios are examples, not incidents I handled.

## How it fits together

![Linux server with web page, monitoring, heartbeats and phone alerts](../images/labs/linux-monitoring.svg)

**Two kinds of check.** Monitoring asks the website "are you up?" every minute. A nightly job works the other way: it sends "I ran". If that message doesn't arrive, silence raises the alarm.

![Illustration of the monitor list, not a screenshot](../images/labs/monitoring-list.svg)

## Configuration

| File | What it does |
| --- | --- |
| [setup.sh](linux-server/setup.sh) | Builds the server from a fresh Ubuntu install, in six steps |
| [compose.yaml](linux-server/compose.yaml) | Lists the two containers: nginx and Uptime Kuma |
| [nginx/default.conf](linux-server/nginx/default.conf) | Web server settings, with a `/health` page |
| [check-disk.sh](linux-server/scripts/check-disk.sh) | Reports disk use, and warns at 85% |
| [backup.sh](linux-server/scripts/backup.sh) | Backs up, checks the file opens, keeps the newest seven |
| [restore.sh](linux-server/scripts/restore.sh) | Checks a backup, keeps a copy of what is there now, then puts the backup back |
| [mystery.sh](linux-server/scripts/mystery.sh) | Breaks one thing at random on a practice virtual machine |
| [systemd/](linux-server/systemd) | Runs the disk check every five minutes and the backup nightly |

**To build it:**

```bash
git clone https://github.com/hakanuz72/it-homelab.git
cd it-homelab/labs/linux-server
sudo bash setup.sh
```

**Design choices**

- **Stops at the first error.** `set -euo pipefail` prevents a half-finished setup from looking complete.
- **Safe to run twice.** It creates the settings file only if there isn't one.
- **A failed backup cleans up.** It removes the half-written file, restarts monitoring and stays silent, so the missing message raises the alarm.
- **Tests itself.** It finishes by asking for the `/health` page.
- **No secrets in Git.** The real settings file is ignored. Only [an example](linux-server/lab.env.example) is stored.

## Troubleshooting examples

### The website keeps restarting

| Step | What to look at |
| --- | --- |
| Symptom | The monitor is red and the page won't load |
| Check 1 | `docker compose ps -a` shows the container restarting over and over |
| Check 2 | `docker compose logs --tail 20 intranet` shows a settings error |
| Likely cause | A missing semicolon in `default.conf` |
| Fix | Restore the good copy from Git and restart the container |
| Proof | `curl http://localhost/health` answers `ok` |

With a semicolon missing on line 2, nginx reports this:

```
[emerg] invalid parameter "server_name" in default.conf:3
```

It blames line 3, but the mistake is on the line above.

### The disk is nearly full

| Step | What to look at |
| --- | --- |
| Symptom | An alert says the disk has passed 85% |
| Check 1 | `df -h` confirms it |
| Check 2 | `sudo du -xh --max-depth=1 /var` shows which folder is big. Repeat inside it |
| Check 3 | `sudo lsof filename` shows whether a program still uses the file |
| Fix | Remove or rotate the file, once you know what it is |
| Proof | `df -h` drops, and the next heartbeat is green |

### A blocked port is still open

| Step | What to look at |
| --- | --- |
| Symptom | A scan finds port 8088 open, although the server's firewall doesn't allow it |
| Check 1 | `sudo ss -tlnp` shows Docker listening on every address |
| Likely cause | Docker sends container traffic past the `ufw` rules |
| Fix | Publish it to the server only: `-p 127.0.0.1:8088:80` |
| Proof | The port is closed from another machine and open on the server itself |

## Getting the server back

1. Install Ubuntu with the same name and address.
2. Run `setup.sh`.
3. Copy the latest backup across and run `restore.sh`.
4. Check that the website opens, the monitors are green and a test alert reaches the phone.

Two numbers describe a recovery: **how long it took**, and **how much was lost** since the last backup. A nightly backup can lose up to a day.

## References

- [Docker: install on Ubuntu](https://docs.docker.com/engine/install/ubuntu/)
- [Docker: how it works with firewalls](https://docs.docker.com/engine/network/packet-filtering-firewalls/)

---

[← Firewall and networks](2-firewall-and-networks.md) · [All modules](README.md) · [Main page](../README.md) · [Microsoft 365 and Intune →](4-microsoft-365-and-intune.md)
