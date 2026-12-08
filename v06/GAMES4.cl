             PGM
             DCLF FILE(GAMES/GAMES42D) RCDFMT(GMENU)
             DCL VAR(&STORY) TYPE(*CHAR) LEN(10)
             ADDLIBLE LIB(GAMES)
             MONMSG MSGID(CPF2103)
             ADDLIBLE LIB(ADVENT)
             MONMSG MSGID(CPF2103)
             ADDLIBLE LIB(ZMAC400)
             MONMSG MSGID(CPF2103)
             CHGVAR VAR(&MSGTXT) VALUE(' ')
             CHGVAR VAR(&SAVELIB) VALUE(' ')
             CHGVAR VAR(&WORLD) VALUE('A3')
 LOOP:       CHGVAR VAR(&OPT) VALUE(' ')
             SNDRCVF RCDFMT(GMENU)
             IF COND(&IN03 *EQ '1') THEN(GOTO CMDLBL(DONE))
             IF COND(&OPT *EQ '90') THEN(GOTO CMDLBL(DONE))
             CHGVAR VAR(&MSGTXT) VALUE(' ')
             IF COND(&OPT *EQ '1') THEN(DO)
               CALL PGM(GAMES/TICTAC2)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '2') THEN(DO)
               CALL PGM(GAMES/STREK2)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '3') THEN(DO)
               CALL PGM(GAMES/ROCH2)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '4') THEN(DO)
               CALL PGM(GAMES/HANGMAN)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '5') THEN(DO)
               CALL PGM(GAMES/BLACKJACK)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '6') THEN(DO)
               CALL PGM(GAMES/LUNAR)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '7') THEN(DO)
               CALL PGM(GAMES/WUMPUS)
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '8') THEN(DO)
               CALL PGM(ADVENT/ADVENTCL) PARM(' ' ' ')
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&OPT *EQ '12') THEN(GOTO CMDLBL(NEWLIB))
             IF COND(&OPT *EQ '13') THEN(GOTO CMDLBL(PLAYW))
             CHGVAR VAR(&STORY) VALUE(' ')
             IF COND(&OPT *EQ '9') THEN(CHGVAR +
               VAR(&STORY) VALUE('ZORK1'))
             IF COND(&OPT *EQ '10') THEN(CHGVAR +
               VAR(&STORY) VALUE('ZORK2'))
             IF COND(&OPT *EQ '11') THEN(CHGVAR +
               VAR(&STORY) VALUE('ZORK3'))
             IF COND(&STORY *EQ ' ') THEN(DO)
               CHGVAR VAR(&MSGTXT) VALUE('ENTER 1-13 OR 90')
               GOTO CMDLBL(LOOP)
             ENDDO
             IF COND(&SAVELIB *EQ ' ') THEN(GOTO CMDLBL(NOSAVE))
             CHKOBJ OBJ(&SAVELIB/ZSAVE) OBJTYPE(*FILE) +
               MBR(&STORY)
             MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(NOSAVE))
             CALL PGM(ZMAC400/ZPLAY) PARM(&STORY &SAVELIB)
             GOTO CMDLBL(LOOP)
 NOSAVE:     CHGVAR VAR(&MSGTXT) VALUE('ENTER YOUR ZORK SAVE +
               LIBRARY OR USE OPTION 12')
             GOTO CMDLBL(LOOP)
 NEWLIB:     IF COND(&SAVELIB *EQ ' ') THEN(DO)
               CHGVAR VAR(&MSGTXT) VALUE('ENTER NEW LIBRARY NAME +
                 IN ZORK SAVE LIBRARY FIELD')
               GOTO CMDLBL(LOOP)
             ENDDO
             CHKOBJ OBJ(QSYS/&SAVELIB) OBJTYPE(*LIB)
             MONMSG MSGID(CPF9801) EXEC(GOTO CMDLBL(CREATE))
             MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(SAVEFAIL))
             CHGVAR VAR(&MSGTXT) VALUE('LIBRARY ALREADY EXISTS. +
               NO CHANGES MADE.')
             GOTO CMDLBL(LOOP)
 CREATE:     CALL PGM(GAMES/NEWSAVES) PARM(&SAVELIB)
             MONMSG MSGID(CPF0000 MCH0000) EXEC(GOTO +
               CMDLBL(SAVEFAIL))
             CHKOBJ OBJ(&SAVELIB/ZSAVE) OBJTYPE(*FILE) MBR(ZORK1)
             MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(SAVEFAIL))
             CHKOBJ OBJ(&SAVELIB/ZSAVE) OBJTYPE(*FILE) MBR(ZORK2)
             MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(SAVEFAIL))
             CHKOBJ OBJ(&SAVELIB/ZSAVE) OBJTYPE(*FILE) MBR(ZORK3)
             MONMSG MSGID(CPF0000) EXEC(GOTO CMDLBL(SAVEFAIL))
             CHGVAR VAR(&MSGTXT) VALUE('SAVE LIBRARY READY. +
               SELECT ZORK 9, 10 OR 11.')
             GOTO CMDLBL(LOOP)
 SAVEFAIL:   CHGVAR VAR(&MSGTXT) VALUE('SAVE SETUP FAILED. +
               SEE JOB LOG. NO DATA DELETED.')
             GOTO CMDLBL(LOOP)
 PLAYW:      IF COND(&WORLD *EQ ' ') THEN(CHGVAR +
               VAR(&WORLD) VALUE('A3'))
             IF COND((&WORLD *NE 'A3') *AND +
               (&WORLD *NE 'CASTLE') *AND +
               (&WORLD *NE 'LIBRARY') *AND +
               (&WORLD *NE 'TUT')) THEN(DO)
               CHGVAR VAR(&MSGTXT) VALUE('WORLD MUST BE A3, +
                 CASTLE, LIBRARY OR TUT.')
               GOTO CMDLBL(LOOP)
             ENDDO
             CALL PGM(WANDER/WANDERCL) PARM(&WORLD)
             GOTO CMDLBL(LOOP)
 DONE:       ENDPGM
