# Tests

[Back to the main page](../README.md) · [Lab modules](../labs/README.md)

These run by themselves on GitHub each time something changes. They can also be run by hand.

| Command | What it checks |
| --- | --- |
| `.\tests\test-powershell.ps1` | The account and equipment scripts, against a stand-in for Active Directory |
| `./tests/test-linux.sh` | Backup, restore and disk check, against a stand-in for Docker |
| `python -m unittest discover tests` | The ticket sorter, against stand-ins for Jira and the AI model |
| `python tests/check_links.py` | Every link between pages |

**On GitHub only:** the web page and monitoring containers are started for real, then backed up and restored.

**What passing doesn't prove:** a stand-in answers the way I expect the real system to. The scripts still need a first run in the lab, starting with `-WhatIf` and a snapshot.
