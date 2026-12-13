# Arcade v0.8 validation

December 10, 2026. Native acceptance below describes the original v0.8
cartridge before Santa/400 was added. It used disposable B10 OS/400 V1R1M0
and D02 OS/400 V2R1M0 Solstice guests, with TAP02 and TAP01 respectively.

The Santa/400 update was built on V1R1M0 and the new tape structure and
embedded source were verified. Installation and playback of the combined
Santa/400 cartridge are pending owner acceptance. For that check, restore
and run the installer, enter 15 in Arcade, and use F3 to return. Try
15 followed by F1 to open the animation's help.

## Release checklist

- [x] Native OPM compilation on V1R1 and scripted rebuild from the tagged
  v0.7 runtime input.
- [x] Guided fresh installation on V1R1 and V2R1, with no compiler
  invocation on the receiving jobs.
- [x] Guided in-place upgrade from v0.7, unattended reruns, restore of
  a deliberately removed application program, and wrong-volume handling.
- [x] Save-library creation, reuse, collision handling, skipping setup,
  validation of record lengths, and recovery after a library goes missing.
- [x] Independent preferences and data authority on two ordinary V1R1 user
  profiles at security level 30. Reopened after sign-on and repair.
- [x] All 12 titles, all 15 playable games and worlds, option-specific
  F1 help, F6, F3, option 90, the qualified command and the unqualified
  command with GAMES on the library list.
- [x] V2R1 extended menu routes, launch and return, enable, decline,
  enable again, remove, and re-enable. V1R1 extended menu supports
  the original release's nine IBM task options.
- [x] Eight rendered captures of the native 5250 buffers. The V1R1
  monochrome console was also used for launcher, gameplay and setup.
- [x] Compile-member and restore-list checks, six host game smoke cases,
  four Rochester world checks, Adventure state checks and Z-machine
  paging, save and three-story smoke checks.
- [x] Reproduced Wander's five source and world payloads from the
  included preferred editable source.
- [ ] Physical machine, physical drive and compiler-free guest acceptance.
  The available native test guests had the COBOL compiler command.

## Original cartridge

The 7,458,116-byte original release cartridge was
installed from a read-only copy on both native releases. Its seven
native save files match the separately tested payloads byte for byte.
The eighth file extracts to the original 210-file source archive.
The archive excludes local test logs, and the native save header
contains a neutral build serial.

[Current decompressed cartridge checksum](../SHA256SUMS.txt)

## Saved-game observations

These cases created saves on the native v0.7 recipient before the upgrade.
The installer retained the personal libraries and the two shared
application save files.

| Game | State reopened under v0.8 |
| --- | --- |
| Rochester | Restored the workshop room and used LOOK there. |
| Zork I | Restored the session after taking the leaflet and confirmed it in inventory. |
| Adventure/400 | Restored the named save and confirmed the brass lantern in inventory. |
| Wander | Started in CASTLE, restored the existing A3 slot by name, and returned to the Aldebaran III spaceport with the saved inventory. |

An unrelated object in GAMES and a sentinel in a library that occupied the
first suggested name both survived the upgrade. A ZSAVE with the correct
member names and an incorrect record length was rejected. At security
level 30 an ordinary profile could create its own libraries and persist
settings while direct access to GAMECFG/PLAYERS was denied.

## System menu findings

V1R1 and V2R1 exposed QSYS/MAIN as an IBM-owned *MENU. The QSYS object
inventory showed MAIN as a menu and no matching MAIN or QMAIN display
and message files. CHGMNU rejected changes to the original and a native
duplicate on both releases. The extension uses a display file and
message file created for Arcade, and gives users a route back to
QSYS/MAIN. Initial menu assignments remain under operator control.

## Owner acceptance

1. On an isolated copy of the target system, mount the verified
   cartridge and run the quick start. Confirm the correct tape device,
   terminal layout and standalone command.
2. Sign on as a normal player. Use F6 with a personal save library
   already in use, retry after a missing-library message, and sign
   back in to check preferences.
3. On a v0.7 copy with known saves, upgrade and resume all four
   save-enabled games. Exercise the extended menu's option 12 and
   verify returning to the calling menu.
