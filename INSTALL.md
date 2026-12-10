# OS/400 installation — v0.7

## Before installing

Both tapes are fresh-install distributions. Confirm that `GAMES`, `ADVENT`, `ZMAC400`, `WANDER` and `ROCH400` are absent, for example with `CHKOBJ OBJ(QSYS/GAMES) OBJTYPE(*LIB)` for each name. Do not restore over existing game libraries or personal saves.

You need a 5250 session, sufficient authority to restore or create objects, and a compatible tape device. The downloaded `.tap` files are standard-labeled SIMH tape images, not OS/400 save files. Present the image to OS/400 using your tape-image hardware or emulator, or transfer it to compatible physical tape using a tool that preserves tape records, labels and filemarks. Verify the downloaded image against [SHA256SUMS.txt](SHA256SUMS.txt) and use read-only media wherever supported.

### Choose your tape device

**`TAPDEV` is a placeholder in every command below.** Replace it with the actual OS/400 tape device name on your system, such as `TAP01`, `TAP02` or a locally assigned name. Check the device descriptions on your AS/400 (for example, enter `WRKDEVD` and locate your tape device), or ask your system administrator. Ensure the correct tape device is available before starting.

For example, if your drive is named `TAP01`, use `DEV(TAP01)`, `FROMDEV(TAP01)` and `PARM('TAP01')`. The SCSI ID or tape-image filename is not the OS/400 device name. The volume identifiers and sequence numbers in the commands are specific to the supplied media and should not be changed.

## Ready-to-play runtime tape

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
