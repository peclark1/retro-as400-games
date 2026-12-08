             PGM PARM(&SAVELIB)
             DCL VAR(&SAVELIB) TYPE(*CHAR) LEN(10)
             MONMSG MSGID(CPF0000 MCH0000) EXEC(GOTO +
               CMDLBL(FAILED))
             CRTLIB LIB(&SAVELIB) TEXT('Personal Rochester saves')
             CRTPF FILE(&SAVELIB/RCHSAVE) RCDLEN(128) +
               SIZE(*NOMAX)
             SNDPGMMSG MSG('ROCHESTER SAVE LIBRARY READY')
             RETURN
 FAILED:     SNDPGMMSG MSG('SAVE SETUP STOPPED. SEE JOB LOG.')
             ENDPGM
