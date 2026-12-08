             PGM        PARM(&GAME &SEED)
/* ADVENTCL - processing program of the ADVENTURE command.       */
/* Puts ADVENT on the library list, gives the player a member of */
/* ADVENT/ASAVE named after the user profile (the player's own   */
/* saved games) and runs the game, resuming GAME if one is named. */
             DCL        VAR(&GAME) TYPE(*CHAR) LEN(20)
             DCL        VAR(&SEED) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             ADDLIBLE   LIB(ADVENT)
             MONMSG     MSGID(CPF2103)
             RTVJOBA    USER(&USER)
             CHKOBJ     OBJ(ADVENT/ASAVE) OBJTYPE(*FILE) MBR(&USER)
             MONMSG     MSGID(CPF9815) EXEC(GOTO CMDLBL(NEWMBR))
             GOTO       CMDLBL(PLAY)
 NEWMBR:     ADDPFM     FILE(ADVENT/ASAVE) MBR(&USER) +
                          TEXT('Adventure saved games')
 PLAY:       OVRDBF     FILE(ASAVE) TOFILE(ADVENT/ASAVE) MBR(&USER)
             OVRDBF     FILE(CAVEDB) TOFILE(ADVENT/CAVEDB) +
                          MBR(CAVEDB)
             CALL       PGM(ADVENT/ADVENT) PARM(&GAME &SEED)
             DLTOVR     FILE(ASAVE)
             DLTOVR     FILE(CAVEDB)
             ENDPGM
