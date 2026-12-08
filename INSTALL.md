# OS/400 installation — v0.7

## Before installing

Both tapes are fresh-install distributions. Confirm GAMES, ADVENT, ZMAC400, WANDER and ROCH400 are absent, for example with `CHKOBJ OBJ(QSYS/GAMES) OBJTYPE(*LIB)` for each name. Do not restore over existing game libraries or personal saves. Use a compatible tape device, authority to restore or create objects and a 5250 session. Substitute your actual device for TAP02. Verify the downloaded image against SHA256SUMS.txt and mount read-only.

## Ready-to-play runtime tape

Mount media/as400-games-v07-runtime.tap, volume GM07RT, and enter:

```cl
RSTLIB SAVLIB(GAMES) DEV(TAP02) VOL(GM07RT) SEQNBR(1) ENDOPT(*REWIND)
RSTLIB SAVLIB(ADVENT) DEV(TAP02) VOL(GM07RT) SEQNBR(2) ENDOPT(*REWIND)
RSTLIB SAVLIB(ZMAC400) DEV(TAP02) VOL(GM07RT) SEQNBR(3) ENDOPT(*REWIND)
RSTLIB SAVLIB(WANDER) DEV(TAP02) VOL(GM07RT) SEQNBR(4) ENDOPT(*REWIND)
RSTLIB SAVLIB(ROCH400) DEV(TAP02) VOL(GM07RT) SEQNBR(5) ENDOPT(*REWIND)
CALL PGM(GAMES/GAMES7)
```

The tape contains 64 objects including the five library objects, 250 data blocks and 6,147,912 bytes. No compiler invocation is required. Runtime restore and launch were verified on V1R1 under QSECOFR; compiler-free systems and ordinary profile authorities still need independent testing.

## Source tape

Mount media/as400-games-v07-fresh.tap. Requires native OPM COBOL/400, CL and DDS creation facilities. Run these commands in one interactive job (CALL QCMD opens Command Entry):

```cl
CRTSRCPF FILE(QTEMP/GM7BOOT) RCDLEN(92)
ADDPFM FILE(QTEMP/GM7BOOT) MBR(GM7INST)
CPYFRMTAP QSYSTAP QTEMP/GM7BOOT FROMSEQNBR(1) FROMLABEL(GM7INST) TOMBR(GM7INST) FROMDEV(TAP02) FROMREELS(*SL) MBROPT(*REPLACE) NBRRCDS(549)
CRTCLPGM PGM(QTEMP/GM7INST) SRCFILE(QTEMP/GM7BOOT)
CALL PGM(QTEMP/GM7INST) PARM('TAP02')
```

Wait for GAMES7 V0.7 INSTALL COMPLETE, then CALL PGM(GAMES/GAMES7). If installation fails, inspect the job log and retain partial objects for diagnosis. Do not delete existing data to force a retry.

The source image has 45 labeled files, 42,667 logical records and 3,440,688 bytes.
