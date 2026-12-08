             PGM        PARM(&WORLD)
/* WANDERCL - processing program of the WANDER command.          */
/* Puts WANDER on the library list for the WORLDS, WSAVE and     */
/* WANDERD files, then runs the game on the world named.         */
             DCL        VAR(&WORLD) TYPE(*CHAR) LEN(10)
             ADDLIBLE   LIB(WANDER)
             MONMSG     MSGID(CPF2103)
             CALL       PGM(WANDER/WANDER) PARM(&WORLD)
             ENDPGM
