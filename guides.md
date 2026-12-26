# Troubleshooting guides

[Back to the main page](README.md)

Three short guides I wrote from my practice tickets.

## No internet

**Use when:** the PC is connected to Wi-Fi or Ethernet, but websites won't open.

1. Check whether other devices have internet.
2. Open Command Prompt and run `ipconfig`.
3. Run `ping 8.8.8.8` to test the connection.
4. Run `ping google.com`, then `nslookup google.com`, to test DNS.
5. Check the DNS settings.
6. Restart the network adapter if needed.

**Escalate if:** several devices are affected, or it still fails after the DNS and adapter checks.

## Printer not printing

**Use when:** a print job is sent but nothing comes out.

1. Check the right printer is set as default.
2. Check the printer is online.
3. Open the print queue and remove stuck jobs.
4. Remove the printer and add it again if needed.
5. Restart the Print Spooler service if needed.

**Escalate if:** it looks like a hardware fault, or the printer stays offline after being set up again.

## Windows Update failed

**Use when:** an update won't install or gets stuck.

1. Restart the PC.
2. Open Windows Update again.
3. Run the Windows Update troubleshooter.
4. Check there is enough free storage.
5. Try the update again.

**Escalate if:** the same error keeps coming back, or updates still fail after these steps.
