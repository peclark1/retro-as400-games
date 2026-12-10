# OS/400 installation — v0.7

## Before installing

For the original runtime tape and the source tape, fresh installation is required. For the new installer tape, choose fresh installation or explicit destructive replacement below. Before a fresh installation, confirm that `GAMES`, `ADVENT`, `ZMAC400`, `WANDER` and `ROCH400` are absent, for example with `CHKOBJ OBJ(QSYS/GAMES) OBJTYPE(*LIB)` for each name. Do not restore over existing game libraries or personal saves.

You need a 5250 session, sufficient authority to restore or create objects, and a compatible tape device. The downloaded `.tap` files are standard-labeled SIMH tape images, not OS/400 save files. Present the image to OS/400 using your tape-image hardware or emulator, or transfer it to compatible physical tape using a tool that preserves tape records, labels and filemarks. Verify the downloaded image against [SHA256SUMS.txt](SHA256SUMS.txt) and use read-only media wherever supported.

### Choose your tape device

**`TAPDEV` is a placeholder in every command below.** Replace it with the actual OS/400 tape device name on your system, such as `TAP01`, `TAP02` or a locally assigned name. Check the device descriptions on your AS/400 (for example, enter `WRKDEVD` and locate your tape device), or ask your system administrator. Ensure the correct tape device is available before starting.

For example, if your drive is named `TAP01`, use `DEV(TAP01)`, `FROMDEV(TAP01)` and `PARM('TAP01')`. The SCSI ID or tape-image filename is not the OS/400 device name. The volume identifiers and sequence numbers in the commands are specific to the supplied media and should not be changed.

## New precompiled installer tape (publication pending)

The new `as400-games-v07-reinstall.tap` image is not yet available in this public repository. If you already have a verified copy, mount it read-only, volume `GM07IN`. Otherwise use the original runtime or source tape below. The expected SHA-256 of the new installer is `588116befa8370d1f9b5c9329b464a4b05500f39afa1e65db04663c5eb98933a`. This tape supports fresh installation and explicit destructive replacement. It contains the installer library `RETROINST` followed by the five application libraries.

For a fresh install, verify all six libraries are absent, then run:

```cl
RSTLIB SAVLIB(RETROINST) DEV(TAPDEV) VOL(GM07IN) SEQNBR(1) ENDOPT(*REWIND)
CALL PGM(RETROINST/INSTALL) PARM('TAPDEV')
```

Wait for `RETRO AS/400 GAMES INSTALL COMPLETE`, then:

```cl
CALL PGM(GAMES/GAMES7)
```

No compiler invocation is required. INSTALL refuses to restore if any application library already exists.

### Update an existing installer library

If RETROINST is already installed, exit all installer jobs and back up any custom content. If RETROINST is your current library, use `CHGCURLIB CURLIB(QGPL)`; if it is on your user library list, remove it with `RMVLIBLE LIB(RETROINST)`. Check `DSPLIBL` first. Delete only the old installer library, then restore the new one:

```cl
DLTLIB LIB(RETROINST)
RSTLIB SAVLIB(RETROINST) DEV(TAP02) VOL(GM07IN) SEQNBR(1) ENDOPT(*REWIND)
CHKOBJ OBJ(RETROINST/REPLACE) OBJTYPE(*PGM)
```

These examples assume TAP02; substitute your actual device consistently. If deletion, restore or verification fails, stop and inspect the job log. Updating RETROINST alone does not delete the game libraries or their saves. If RETROINST is absent, omit DLTLIB.

### Tape device troubleshooting

**Use the same device in RSTLIB and the installer CALL.** For example, after restoring from `DEV(TAP02)`, use `PARM('TAP02')` for INSTALL or `PARM('TAP02' 'ERASE')` for REPLACE, not TAP01. Keep the same verified GM07IN image mounted read-only. If REPLACE reports `Check tape: GAMES` followed by `REPLACE STOPPED. SEE JOB LOG.`, check the device name, mounted image and job log. A failure at this initial tape check occurs before game-library deletion. Once corrected, rerun the appropriate installer call (with verified backups for REPLACE); there is no need to restore RETROINST again if it was successfully restored and verified. Do not launch GAMES7 until installation completes successfully.

### Replace an existing installation (destructive)

**Back up and verify all existing game libraries and saved games first. Exit all game sessions.** Replacement deletes GAMES, ADVENT, ZMAC400, WANDER and ROCH400, including Adventure/400 and Wander saves stored in those libraries. Separately named Zork and Rochester personal save libraries are not deleted. There is no automatic backup or rollback.

Mount the new installer tape (not the original runtime tape). If an older RETROINST library exists, follow the installer-update procedure above; otherwise restore RETROINST using the fresh-install RSTLIB command. Confirm the replacement program is available with `CHKOBJ OBJ(RETROINST/REPLACE) OBJTYPE(*PGM)`. If the installer library cannot be restored, resolve the job-log diagnostics before proceeding.

Only after verifying backups and the mounted image, enter:

```cl
CALL PGM(RETROINST/REPLACE) PARM('TAPDEV' 'ERASE')
```

REPLACE verifies the volume and five file labels, removes game-library entries from the current job's library list, changes the current library if necessary, deletes the old application libraries, and runs INSTALL. It accepts a partially installed system. The ERASE parameter is mandatory. If another job holds a lock or an authority error occurs, the program stops. **OS/400 may already have deleted some objects or libraries before reporting an error.** Inspect the detailed job log and recover from backup as needed. Do not assume a failed replacement left all old data intact.

Wait for `RETRO AS/400 GAMES REPLACE COMPLETE`, then call `GAMES/GAMES7` as shown above. Fresh and replacement installation passed native V1R1 and V2R1 tests; all 15 game/world launch and return checks passed on V1R1. Physical hardware and a system without compilers installed remain untested.

## Original runtime tape (manual fresh installation)

Mount [the compiled runtime tape](media/as400-games-v07-runtime.tap), volume `GM07RT`, on your chosen tape device. Enter the following commands individually, replacing `TAPDEV` as described above:

```cl
RSTLIB SAVLIB(GAMES) DEV(TAPDEV) VOL(GM07RT) SEQNBR(1) ENDOPT(*REWIND)
RSTLIB SAVLIB(ADVENT) DEV(TAPDEV) VOL(GM07RT) SEQNBR(2) ENDOPT(*REWIND)
RSTLIB SAVLIB(ZMAC400) DEV(TAPDEV) VOL(GM07RT) SEQNBR(3) ENDOPT(*REWIND)
RSTLIB SAVLIB(WANDER) DEV(TAPDEV) VOL(GM07RT) SEQNBR(4) ENDOPT(*REWIND)
RSTLIB SAVLIB(ROCH400) DEV(TAPDEV) VOL(GM07RT) SEQNBR(5) ENDOPT(*REWIND)
CALL PGM(GAMES/GAMES7)
```

The tape contains 64 objects including the five library objects, 250 data blocks and 6,147,912 bytes. No compiler invocation is required. Runtime restore and launch were verified on V1R1 under QSECOFR; compiler-free systems and ordinary profile authorities still need independent testing.

## Source tape

Mount [the complete source tape](media/as400-games-v07-fresh.tap) on your chosen tape device. This option requires native OPM COBOL/400 and CL/DDS creation facilities. Run these commands in one interactive job (`CALL QCMD` opens Command Entry). Replace `TAPDEV` in both the `CPYFRMTAP` command and the installer parameter:

```cl
CRTSRCPF FILE(QTEMP/GM7BOOT) RCDLEN(92)
ADDPFM FILE(QTEMP/GM7BOOT) MBR(GM7INST)
CPYFRMTAP QSYSTAP QTEMP/GM7BOOT FROMSEQNBR(1) FROMLABEL(GM7INST) TOMBR(GM7INST) FROMDEV(TAPDEV) FROMREELS(*SL) MBROPT(*REPLACE) NBRRCDS(549)
CRTCLPGM PGM(QTEMP/GM7INST) SRCFILE(QTEMP/GM7BOOT)
CALL PGM(QTEMP/GM7INST) PARM('TAPDEV')
```

Wait for GAMES7 V0.7 INSTALL COMPLETE, then CALL PGM(GAMES/GAMES7). If installation fails, inspect the job log and retain partial objects for diagnosis. Do not delete existing data to force a retry.

The source image has 45 labeled files, 42,667 logical records and 3,440,688 bytes.
