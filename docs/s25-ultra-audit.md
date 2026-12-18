# Galaxy S25 Ultra (SM-S938B) — read-only audit

This fork contains a profile file named
`app/assets/99491-profiles/S938BXXSEDZL1.profile`, matching the firmware
identifier supplied by the device owner:

- Model: `SM-S938B`
- Firmware/build identifier: `S938BXXSEDZL1`
- Android: `17`
- One UI: `9.0`
- Kernel reported by owner: `6.6.127-android15-8-p51d15ae-abogkiS938BXXSEDZL1-4k`
- SELinux: `Enforcing`
- CSC: `THL`

## What this establishes

The repository has a profile file whose filename matches the supplied firmware
identifier. The CI workflow checks that the file exists and that the read-only
audit script parses.

## What this does not establish

A matching filename is not proof that a kernel module, patch, boot image, or
privilege-management path is compatible. This audit deliberately does not run
kernel code, attempt privilege escalation, patch boot images, or write to the
device.

## Run a read-only audit

With Android Platform Tools installed and USB debugging authorized:

```bash
bash scripts/audit-s25ultra.sh
```

Optionally select a device:

```bash
ANDROID_SERIAL=DEVICE_SERIAL bash scripts/audit-s25ultra.sh
```

The script reads Android build properties, kernel release, and SELinux mode
through ADB. It does not change device state.
