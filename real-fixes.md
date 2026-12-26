# Real fixes on my own PCs

[Back to the main page](README.md)

These four were real problems on my own computers and home network in December 2026, not practice tickets.

| Fix | Area | Result |
| --- | --- | --- |
| [A: noisy desktop PC](#fix-a-noisy-desktop-pc) | Hardware | Fixed for $0 |
| [B: internet slower than expected](#fix-b-internet-slower-than-expected) | Network | Cause found |
| [C: old remote access app wouldn't uninstall](#fix-c-old-remote-access-app-wouldnt-uninstall) | Windows | Fixed |
| [D: memory test wouldn't start](#fix-d-memory-test-wouldnt-start) | Hardware | Tested another way |

## Fix A: noisy desktop PC

**Problem:** my desktop PC had a constant hum, and the processor fan was loud.

**Checks**

| Test | What happened | What it told me |
| --- | --- | --- |
| Pressed on the case near the rear fan | No real change | Not loose screws or case vibration |
| Stopped the rear fan for a moment | The hum went away | The rear fan was the cause |
| Brought it back up slowly | Hummed at 6.0V and above, quiet at 4.8V | It only hummed at higher speeds |

**Fix:** changed the fan settings in the BIOS.

| | Before | After |
| --- | --- | --- |
| Rear fan | 7.20V, humming | 4.92V, no hum |
| Processor fan | About 1,620 to 1,740 RPM | About 1,110 RPM |
| Cost | | $0 |

**Result:** the hum stopped and I didn't need to buy a new fan. If it comes back, the fan is wearing out and should be replaced.

## Fix B: internet slower than expected

**Problem:** my wired PC got about 400 Mbps, but other parts of the house got about 900.

**Checks**

- The PC's cable connection was 1 Gbps with no errors.
- `ping` to the router and the internet lost 0 of 50 packets.
- The router took about 4 ms to reply. That is slow for a cable, so something in between was not wired.
- Followed the path: the PC was wired to a mesh unit, but that unit connected to the next one over Wi-Fi.

**Tests**

| Change | Speed |
| --- | --- |
| 160 MHz Wi-Fi channel | About 400 Mbps |
| 80 MHz Wi-Fi channel | About 330 Mbps |
| Connecting through the upstairs unit instead | About 130 Mbps |

**Result:** the Wi-Fi link between the mesh units was the limit, not the PC. I kept the fastest settings. A network cable to that unit is the proper fix, and I've left it for later.

## Fix C: old remote access app wouldn't uninstall

**Problem:** a very old copy of Chrome Remote Desktop would not uninstall or update.

**Fix**

1. Backed up the registry entries first, so the change could be undone.
2. Removed the old installer entries that were blocking it.

**Result:** the problem was fixed. I kept the backup in case anything else was affected.

## Fix D: memory test wouldn't start

**Problem:** I wanted to test the memory in an older PC before using it all day, but MemTest86 would not start.

**Cause:** the PC starts in the older Legacy BIOS mode, and that version of MemTest86 needs UEFI.

**Fix:** used OCCT instead, which runs inside Windows.

**Result:** the memory and graphics memory tests finished with no errors. A test inside Windows can't check all of the memory, so a full test from a USB stick is still worth doing.
