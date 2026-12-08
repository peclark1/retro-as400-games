             PGM PARM(&SAVELIB)
             DCL VAR(&SAVELIB) TYPE(*CHAR) LEN(10)
             DCL VAR(&STEP) TYPE(*CHAR) LEN(60)
             MONMSG MSGID(CPF0000 MCH0000) EXEC(GOTO +
               CMDLBL(FAILED))
             CHGVAR VAR(&STEP) VALUE('Create new save library')
             CRTLIB LIB(&SAVELIB) TEXT('Personal Zork saves')
             CHGVAR VAR(&STEP) VALUE('Create ZSAVE file')
             CRTPF FILE(&SAVELIB/ZSAVE) RCDLEN(80) +
               MAXMBRS(*NOMAX) SIZE(*NOMAX)
             CHGVAR VAR(&STEP) VALUE('Create story save members')
             ADDPFM FILE(&SAVELIB/ZSAVE) MBR(ZORK1)
             ADDPFM FILE(&SAVELIB/ZSAVE) MBR(ZORK2)
             ADDPFM FILE(&SAVELIB/ZSAVE) MBR(ZORK3)
             SNDPGMMSG MSG('ZORK SAVE LIBRARY READY')
             RETURN
 FAILED:     SNDPGMMSG MSG(&STEP)
             SNDPGMMSG MSG('SAVE SETUP STOPPED. SEE JOB LOG.')
             ENDPGM
