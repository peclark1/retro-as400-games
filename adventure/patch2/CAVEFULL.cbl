       IDENTIFICATION DIVISION.
       PROGRAM-ID. CAVEFULL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CORE-FILE ASSIGN TO DATABASE-CAVEALL
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS IO-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  CORE-FILE LABEL RECORDS ARE STANDARD.
       01  CORE-RECORD.
           02 SOURCE-PREFIX        PIC X(12).
           02 REC-TYPE             PIC X.
           02 A-N                  PIC 9(4).
           02 B-N                  PIC 9(4).
           02 C-N                  PIC 9(4).
           02 D-N                  PIC 9(4).
           02 PAYLOAD              PIC X(63).
       WORKING-STORAGE SECTION.
       01 EV-01                    PIC X.
       01 EV-02                    PIC X.
       01 EV-03                    PIC X.
       01 EV-04                    PIC X.
       01 EV-05                    PIC X.
       01 EV-06                    PIC X.
       01 EV-07                    PIC X.
       01 EV-08                    PIC X.
       01 EV-09                    PIC X.
       01 EV-10                    PIC X.
       01 EV-11                    PIC X.
       01 EV-12                    PIC X.
       01 EV-13                    PIC X.
       01 EV-14                    PIC X.
       01 EV-15                    PIC X.
       01 EV-16                    PIC X.
       01 EV-17                    PIC X.
       01 EV-18                    PIC X.
       01 IO-STATUS                PIC XX.
       01 BAD-DATA                 PIC X.
       01 TOTAL-N                  PIC 9(4).
       01 TCOUNT                   PIC 9(4).
       01 VCOUNT                   PIC 9(4).
       01 DCOUNT                   PIC 9(4).
       01 MCOUNT                   PIC 9(4).
       01 OCOUNT                   PIC 9(4).
       01 FCOUNT                   PIC 9(4).
       01 TRAVEL-TABLE.
          02 TRAVEL-ENTRY OCCURS 741 TIMES.
             03 T-ROOM             PIC 9(4).
             03 T-VERB             PIC 9(4).
             03 T-COND             PIC 9(4).
             03 T-DEST             PIC 9(4).
       01 VOCAB-TABLE.
          02 VOCAB-ENTRY OCCURS 299 TIMES.
             03 V-CODE             PIC 9(4).
             03 V-WORD             PIC X(5).
       01 DESC-TABLE.
          02 DESC-ENTRY OCCURS 464 TIMES.
             03 D-KEY              PIC 9(4).
             03 D-TEXT             PIC X(63).
       01 MSG-TABLE.
          02 MSG-ENTRY OCCURS 470 TIMES.
             03 M-KEY              PIC 9(4).
             03 M-TEXT             PIC X(63).
       01 CLOCK-ONE                PIC S99.
       01 CLOCK-TWO                PIC 99.
       01 PANIC-FLAG               PIC X.
       01 CLOSE-JUST               PIC X.
       01 HINT-QUERY               PIC 9.
       01 HINT-N                   PIC 9.
       01 HINT-I                   PIC 99.
       01 HINT-POWER               PIC 9(4).
       01 HINT-OK                  PIC X.
       01 HINT-EDIT                PIC 99.
       01 QUIT-QUERY               PIC X.
       01 LAMP-WARN                PIC X.
       01 SHORT-COUNT              PIC 9(4).
       01 RANK-COUNT               PIC 99.
       01 SHORT-TABLE.
          02 SHORT-ENTRY OCCURS 65 TIMES.
             03 SHORT-KEY          PIC 9(4).
             03 SHORT-TEXT         PIC X(63).
       01 RANK-TABLE.
          02 RANK-ENTRY OCCURS 10 TIMES.
             03 RANK-KEY           PIC 9(4).
             03 RANK-TEXT          PIC X(63).
       01 RANK-LIMIT               PIC 9(4).
       01 VISIT-TABLE.
          02 VISITS                PIC 9(6) OCCURS 140 TIMES.
       01 BRIEF-LIMIT              PIC 9(5).
       01 LONG-FLAG                PIC X.
       01 HINT-TABLE.
          02 HINT-ENTRY OCCURS 9 TIMES.
             03 HINT-TURNS         PIC 9(4).
             03 HINT-THRESH        PIC 9(4).
             03 HINT-PRICE         PIC 99.
             03 HINT-OFFER         PIC 9(4).
             03 HINT-MSG           PIC 9(4).
             03 HINT-TAKEN         PIC X.
       01 DWARF-TABLE.
          02 DWARF-ENTRY OCCURS 6 TIMES.
             03 DW-LOC             PIC 9(4).
             03 DW-OLD             PIC 9(4).
             03 DW-SEEN            PIC X.
       01 DW-STAGE                 PIC 99.
       01 DW-N                     PIC 9.
       01 DW-COUNT                 PIC 9.
       01 DW-ATTACK                PIC 9.
       01 DW-HITS                  PIC 9.
       01 KNIFE-ROOM               PIC 9(4).
       01 DW-KILLS                 PIC 9.
       01 DW-PICK                  PIC 9.
       01 PATH-TABLE.
          02 PATH-ROOM             PIC 9(4) OCCURS 19 TIMES.
       01 PATH-N                   PIC 99.
       01 PATH-PICK                PIC 99.
       01 PATH-LAST                PIC 9(4).
       01 PATH-CAND                PIC 9(4).
       01 PATH-I                   PIC 9(4).
       01 SAFE-ROOM                PIC X.
       01 TEST-ROOM                PIC 9(4).
       01 RANDOM-N                 PIC 9(4).
       01 PIRATE-HAS               PIC X.
       01 PIRATE-HERE              PIC X.
       01 PIRATE-EXEMPT            PIC X.
       01 UNFOUND-N                PIC 99.
       01 DEATH-ROOM               PIC 9(4).
       01 DEATH-QUERY              PIC X.
       01 DARK-BEFORE              PIC X.
       01 DARK-NOW                 PIC X.
       01 SCORE-N                  PIC S9(4).
       01 SCORE-EDIT               PIC +9999.
       01 SCORE-WEIGHT             PIC 99.
       01 DEATH-N                  PIC 9.
       01 EXPLORED-FLAG            PIC X.
       01 CLOSING-FLAG             PIC X.
       01 CLOSED-FLAG              PIC X.
       01 BONUS-N                  PIC 999.
       01 HINT-COST                PIC 99.
       01 GAVEUP-FLAG              PIC X.
       01 SCORING-FLAG             PIC X.
       01 END-FLAG                 PIC X.
       01 MAGIC-N                  PIC 9.
       01 MAGIC-STEP               PIC 9.
       01 DRAGON-QUERY             PIC X.
       01 LIQ-N                    PIC 99.
       01 ROOM-LIQ                 PIC 99.
       01 LAMP-LEFT                PIC S9(4).
       01 TURN-N                   PIC 9(6).
       01 PCOUNT                   PIC 9(4).
       01 P-TABLE.
          02 P-ENTRY OCCURS 154 TIMES.
             03 P-OBJ              PIC 9(4).
             03 P-STATE            PIC 9(4).
             03 P-TEXT             PIC X(63).
       01 P-N                      PIC 9(4).
       01 P-S                      PIC 9(4).
       01 X-N                      PIC 9(4).
       01 HOLD-N                   PIC 99.
       01 SECOND-N                 PIC 9(4).
       01 SWAP-N                   PIC 9(4).
       01 WANT-TYPE                PIC 9.
       01 VOC-TYPE                 PIC 9(4).
       01 PREV-LOC                 PIC 9(4).
       01 START-LOC                PIC 9(4).
       01 OBJECT-TABLE.
          02 OBJECT-ENTRY OCCURS 99 TIMES.
             03 O-PLACE            PIC S9(4).
             03 O-FIXED            PIC S9(4).
             03 O-PROP             PIC S9(4).
       01 ROOM-TABLE.
          02 ROOM-FLAGS            PIC 9(4) OCCURS 140 TIMES.
       01 I                        PIC 9(4).
       01 J                        PIC 9(4).
       01 K                        PIC 9(4).
       01 LOC-N                    PIC 9(4).
       01 MOTION                   PIC 9(4).
       01 DEST-N                   PIC 9(4).
       01 COND-N                   PIC 9(4).
       01 COND-OBJ                 PIC 9(4).
       01 COND-CLASS               PIC 9(4).
       01 MSG-N                    PIC 9(4).
       01 QUOT-N                   PIC 9(6).
       01 WORK-N                   PIC 9(6).
       01 REM-N                    PIC 9(4).
       01 SEED-N                   PIC 9(4) VALUE 137.
       01 FOUND-N                  PIC 9(4).
       01 VERB-N                   PIC 9(4).
       01 OBJECT-N                 PIC 9(4).
       01 ACCEPTED-FLAG            PIC X.
       01 MATCH-FLAG               PIC X.
       01 QUIT-FLAG                PIC X.
       01 MOVED-FLAG               PIC X.
       01 HOPS                     PIC 99.
       01 INPUT-TEXT               PIC X(80).
       01 INPUT-CHARS REDEFINES INPUT-TEXT.
          02 INPUT-CHAR            PIC X OCCURS 80 TIMES.
       01 UPPER-TEXT               PIC X(26)
           VALUE 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
       01 UPPER-TABLE REDEFINES UPPER-TEXT.
          02 UPPER-CHAR            PIC X OCCURS 26 TIMES.
       01 LOWER-TEXT               PIC X(26)
           VALUE 'abcdefghijklmnopqrstuvwxyz'.
       01 LOWER-TABLE REDEFINES LOWER-TEXT.
          02 LOWER-CHAR            PIC X OCCURS 26 TIMES.
       01 WORD-ONE                 PIC X(5).
       01 WORD-TWO                 PIC X(5).
       01 TOKEN-TEXT               PIC X(5).
       01 TOKEN-TABLE REDEFINES TOKEN-TEXT.
          02 TOKEN-CHAR            PIC X OCCURS 5 TIMES.
       01 TOKEN-N                  PIC 9.
       01 INPUT-POS                PIC 99.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM LOAD-CORE.
           DISPLAY 'ADVENTURE/400 ENGINE TEST'.
           DISPLAY 'HISTORICAL PORT - NATIVE VALIDATION PENDING'.
           DISPLAY 'OBJECTS, EARLY PUZZLES, DIRECTIONS, LOOK, QUIT'.
           DISPLAY 'TAKE/DROP, OPEN/LOCK, ON/OFF, WAVE, INVENTORY'.
           MOVE SPACE TO QUIT-FLAG.
           MOVE ZERO TO PREV-LOC TURN-N DEATH-N BONUS-N
               HINT-COST MAGIC-N.
           MOVE SPACE TO EXPLORED-FLAG CLOSING-FLAG CLOSED-FLAG
               GAVEUP-FLAG SCORING-FLAG END-FLAG DRAGON-QUERY.
           MOVE 330 TO LAMP-LEFT.
           PERFORM INIT-DWARVES.
           MOVE SPACE TO DEATH-QUERY PANIC-FLAG CLOSE-JUST
               QUIT-QUERY LAMP-WARN.
           MOVE 30 TO CLOCK-ONE.
           MOVE 50 TO CLOCK-TWO.
           MOVE 5 TO BRIEF-LIMIT.
           PERFORM INIT-HINTS.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 140
               MOVE ZERO TO VISITS(K) END-PERFORM.
           MOVE 3 TO HINT-N.
           MOVE 3 TO HINT-QUERY.
           MOVE 65 TO MSG-N PERFORM SHOW-MESSAGE.
           MOVE 1 TO LOC-N.
           PERFORM COMMAND-TURN THRU COMMAND-END
               UNTIL QUIT-FLAG = 'Y'.
           PERFORM REPORT-SCORE.
           PERFORM REPORT-RANK.
           STOP RUN.
       LOAD-CORE.
           MOVE ZERO TO TOTAL-N TCOUNT VCOUNT DCOUNT MCOUNT
               OCOUNT FCOUNT PCOUNT SHORT-COUNT RANK-COUNT.
           MOVE SPACE TO BAD-DATA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 99
               MOVE ZERO TO O-PLACE(I) O-FIXED(I) O-PROP(I)
           END-PERFORM.
           PERFORM VARYING I FROM 50 BY 1 UNTIL I > 64
               MOVE -1 TO O-PROP(I)
           END-PERFORM.
           OPEN INPUT CORE-FILE.
           IF IO-STATUS NOT = '00'
               DISPLAY 'CORE OPEN ERROR ' IO-STATUS
               STOP RUN.
           PERFORM READ-CORE THRU READ-END UNTIL IO-STATUS NOT = '00'
               OR BAD-DATA = 'Y'.
           IF IO-STATUS NOT = '10' OR BAD-DATA = 'Y'
               OR TCOUNT NOT = 741 OR VCOUNT NOT = 299
               OR DCOUNT NOT = 464 OR MCOUNT NOT = 470
               OR OCOUNT NOT = 55 OR FCOUNT NOT = 140
               OR PCOUNT NOT = 154
               OR SHORT-COUNT NOT = 65 OR RANK-COUNT NOT = 10
               DISPLAY 'CORE DATA ERROR ' IO-STATUS
               DISPLAY 'RECORDS LOADED ' TOTAL-N
               CLOSE CORE-FILE
               STOP RUN.
           CLOSE CORE-FILE.
           DISPLAY 'CORE RECORDS LOADED ' TOTAL-N.
       READ-CORE.
           READ CORE-FILE AT END CONTINUE.
           IF IO-STATUS NOT = '00' GO TO READ-END.
           IF A-N IS NOT NUMERIC OR B-N IS NOT NUMERIC
               OR C-N IS NOT NUMERIC OR D-N IS NOT NUMERIC
               MOVE 'Y' TO BAD-DATA
               GO TO READ-END.
           ADD 1 TO TOTAL-N.
           MOVE "N" TO EV-01
           IF EV-01 = "N" AND
               (REC-TYPE = 'T')
               MOVE "Y" TO EV-01
                   IF TCOUNT >= 741 OR A-N < 1 OR A-N > 140
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO TCOUNT
                       MOVE A-N TO T-ROOM(TCOUNT)
                       MOVE B-N TO T-VERB(TCOUNT)
                       MOVE C-N TO T-COND(TCOUNT)
                       MOVE D-N TO T-DEST(TCOUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'V')
               MOVE "Y" TO EV-01
                   IF VCOUNT >= 299
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO VCOUNT
                       MOVE A-N TO V-CODE(VCOUNT)
                       MOVE PAYLOAD TO V-WORD(VCOUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'D')
               MOVE "Y" TO EV-01
                   IF DCOUNT >= 464
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO DCOUNT
                       MOVE A-N TO D-KEY(DCOUNT)
                       MOVE PAYLOAD TO D-TEXT(DCOUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'M')
               MOVE "Y" TO EV-01
                   IF MCOUNT >= 470
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO MCOUNT
                       MOVE A-N TO M-KEY(MCOUNT)
                       MOVE PAYLOAD TO M-TEXT(MCOUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'O')
               MOVE "Y" TO EV-01
                   IF A-N < 1 OR A-N > 99 OR OCOUNT >= 55
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO OCOUNT
                       MOVE B-N TO O-PLACE(A-N)
                       IF C-N = 9999
                           MOVE -1 TO O-FIXED(A-N)
                       ELSE
                           MOVE C-N TO O-FIXED(A-N)
                       END-IF
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'S')
               MOVE "Y" TO EV-01
                   IF SHORT-COUNT >= 65
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO SHORT-COUNT
                       MOVE A-N TO SHORT-KEY(SHORT-COUNT)
                       MOVE PAYLOAD TO SHORT-TEXT(SHORT-COUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'R')
               MOVE "Y" TO EV-01
                   IF RANK-COUNT >= 10
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO RANK-COUNT
                       MOVE A-N TO RANK-KEY(RANK-COUNT)
                       MOVE PAYLOAD TO RANK-TEXT(RANK-COUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'P')
               MOVE "Y" TO EV-01
                   IF PCOUNT >= 154 OR A-N < 1 OR A-N > 99
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO PCOUNT
                       MOVE A-N TO P-OBJ(PCOUNT)
                       MOVE B-N TO P-STATE(PCOUNT)
                       MOVE PAYLOAD TO P-TEXT(PCOUNT)
                   END-IF
           END-IF
           IF EV-01 = "N" AND
               (REC-TYPE = 'F')
               MOVE "Y" TO EV-01
                   IF A-N < 1 OR A-N > 140 OR FCOUNT >= 140
                       MOVE 'Y' TO BAD-DATA
                   ELSE
                       ADD 1 TO FCOUNT
                       MOVE B-N TO ROOM-FLAGS(A-N)
                   END-IF
           END-IF
           IF EV-01 = "N"
               MOVE "Y" TO EV-01
               MOVE 'Y' TO BAD-DATA
           END-IF.
       READ-END.
           EXIT.
       SHOW-ROOM.
           DISPLAY 'LOCATION ' LOC-N.
           DIVIDE ROOM-FLAGS(LOC-N) BY 2 GIVING QUOT-N
               REMAINDER REM-N.
           IF REM-N = ZERO AND ROOM-FLAGS(LOC-N) NOT = 2
               IF O-PROP(2) NOT = 1 OR
                   (O-PLACE(2) NOT = -1 AND
                    O-PLACE(2) NOT = LOC-N)
                   MOVE 16 TO MSG-N
                   PERFORM SHOW-MESSAGE
                   GO TO ROOM-END
               END-IF
           END-IF.
           MOVE 'Y' TO LONG-FLAG.
           DIVIDE VISITS(LOC-N) BY BRIEF-LIMIT GIVING WORK-N
               REMAINDER REM-N.
           IF REM-N NOT = ZERO
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > SHORT-COUNT
                   IF SHORT-KEY(I) = LOC-N
                       DISPLAY SHORT-TEXT(I)
                       MOVE 'N' TO LONG-FLAG END-IF
               END-PERFORM
           END-IF.
           IF LONG-FLAG = 'Y'
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > DCOUNT
                   IF D-KEY(I) = LOC-N
                       DISPLAY D-TEXT(I) END-IF
               END-PERFORM
           END-IF.
           ADD 1 TO VISITS(LOC-N).
           PERFORM VARYING X-N FROM 1 BY 1 UNTIL X-N > 99
               IF O-PLACE(X-N) = LOC-N OR
                   O-FIXED(X-N) = LOC-N
                   IF NOT (X-N = 7 AND O-PLACE(50) = -1)
                       AND NOT (CLOSED-FLAG = 'Y' AND
                                O-PROP(X-N) < ZERO)
                       IF O-PROP(X-N) < ZERO
                           MOVE ZERO TO O-PROP(X-N)
                           IF X-N = 62 OR X-N = 64
                               MOVE 1 TO O-PROP(X-N)
                           END-IF
                       END-IF
                       MOVE X-N TO P-N
                       MOVE O-PROP(X-N) TO P-S
                       IF X-N = 7 AND O-FIXED(7) = LOC-N
                           MOVE 1 TO P-S END-IF
                       PERFORM SHOW-OBJECT
                   END-IF
               END-IF
           END-PERFORM.
       ROOM-END.
           EXIT.
       SHOW-MESSAGE.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > MCOUNT
               IF M-KEY(J) = MSG-N DISPLAY M-TEXT(J) END-IF
           END-PERFORM.
       SHOW-OBJECT.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > PCOUNT
               IF P-OBJ(J) = P-N AND P-STATE(J) = P-S
                   DISPLAY P-TEXT(J)
               END-IF
           END-PERFORM.
       COMMAND-TURN.
           DISPLAY 'COMMAND:'.
           ACCEPT INPUT-TEXT.

           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 80
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 26
                   IF INPUT-CHAR(I) = LOWER-CHAR(J)
                       MOVE UPPER-CHAR(J) TO INPUT-CHAR(I)
                   END-IF
               END-PERFORM
           END-PERFORM.
           MOVE 1 TO INPUT-POS.
           PERFORM GET-TOKEN THRU TOKEN-END.
           MOVE TOKEN-TEXT TO WORD-ONE.
           PERFORM GET-TOKEN THRU TOKEN-END.
           MOVE TOKEN-TEXT TO WORD-TWO.
           IF HINT-QUERY NOT = ZERO
               PERFORM HINT-ANSWER
               GO TO COMMAND-END.
           IF QUIT-QUERY = 'Y'
               PERFORM QUIT-ANSWER
               GO TO COMMAND-END.
           IF DEATH-QUERY = 'Y'
               PERFORM DEATH-ANSWER
               GO TO COMMAND-END.
           IF DRAGON-QUERY = 'Y'
               MOVE SPACE TO DRAGON-QUERY
               IF WORD-ONE = 'Y' OR WORD-ONE = 'YES'
                   PERFORM DEFEAT-DRAGON
                   GO TO COMMAND-END
               END-IF
               IF WORD-ONE = 'N' OR WORD-ONE = 'NO'
                   GO TO COMMAND-END END-IF
           END-IF.
           ADD 1 TO TURN-N.
           PERFORM CLOSING-TICK.
           IF CLOSE-JUST = 'Y' GO TO COMMAND-END END-IF.
           PERFORM LAMP-TICK.
           IF QUIT-FLAG = 'Y' GO TO COMMAND-END END-IF.
           IF CLOSED-FLAG = 'Y' PERFORM REVEAL-CARRIED END-IF.
           MOVE 9 TO WANT-TYPE.
           MOVE WORD-ONE TO TOKEN-TEXT.
           PERFORM LOOKUP-WORD.
           MOVE FOUND-N TO VERB-N.
           MOVE WORD-TWO TO TOKEN-TEXT.
           PERFORM LOOKUP-WORD.
           MOVE FOUND-N TO SECOND-N.
           IF VERB-N = 3 AND SECOND-N > ZERO AND
               SECOND-N < 1000
               MOVE SECOND-N TO VERB-N
               MOVE ZERO TO SECOND-N
           END-IF.
           IF VERB-N >= 1000 AND VERB-N < 2000
               AND SECOND-N >= 2000 AND SECOND-N < 3000
               MOVE VERB-N TO SWAP-N
               MOVE SECOND-N TO VERB-N
               MOVE SWAP-N TO SECOND-N
               MOVE WORD-ONE TO TOKEN-TEXT
           ELSE
               MOVE WORD-TWO TO TOKEN-TEXT
           END-IF.
           MOVE 1 TO WANT-TYPE.
           PERFORM LOOKUP-WORD.
           MOVE FOUND-N TO OBJECT-N.
           IF OBJECT-N >= 1000 AND OBJECT-N < 2000
               SUBTRACT 1000 FROM OBJECT-N
           ELSE
               MOVE ZERO TO OBJECT-N
           END-IF.
           IF WORD-ONE = 'WATER' AND WORD-TWO = 'PLANT'
               MOVE 2013 TO VERB-N MOVE 21 TO OBJECT-N END-IF.
           IF WORD-ONE = 'OIL' AND WORD-TWO = 'DOOR'
               MOVE 2013 TO VERB-N MOVE 22 TO OBJECT-N END-IF.
           IF VERB-N = 2003 AND
               (SECOND-N = 62 OR SECOND-N = 65)
               MOVE SECOND-N TO VERB-N END-IF.
           IF OBJECT-N = 5 AND O-PLACE(5) NOT = -1
               AND O-PLACE(5) NOT = LOC-N
               AND (O-PLACE(6) = LOC-N OR O-PLACE(6) = -1)
               MOVE 6 TO OBJECT-N END-IF.
           IF VERB-N NOT = 2025 MOVE ZERO TO MAGIC-N END-IF.
           MOVE "N" TO EV-02
           IF EV-02 = "N" AND
               (VERB-N = 2018)
               MOVE "Y" TO EV-02
                   MOVE 'Y' TO QUIT-QUERY
                   MOVE 22 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2023)
               MOVE "Y" TO EV-02
               PERFORM BLAST-ACTION
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2029)
               MOVE "Y" TO EV-02
               PERFORM WAKE-ACTION
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2026)
               MOVE "Y" TO EV-02
                   MOVE 10000 TO BRIEF-LIMIT
                   MOVE 156 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2024)
               MOVE "Y" TO EV-02
                   MOVE 'Y' TO SCORING-FLAG
                   PERFORM REPORT-SCORE
                   MOVE SPACE TO SCORING-FLAG
                   MOVE 'Y' TO QUIT-QUERY
                   MOVE 143 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2025)
               MOVE "Y" TO EV-02
               PERFORM MAGIC-EGGS
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2012)
               MOVE "Y" TO EV-02
               PERFORM KILL-OBJECT
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2017)
               MOVE "Y" TO EV-02
               PERFORM THROW-OBJECT THRU THROW-END
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2021)
               MOVE "Y" TO EV-02
               PERFORM FEED-OBJECT
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2027)
               MOVE "Y" TO EV-02
               PERFORM READ-OBJECT
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 57)
               MOVE "Y" TO EV-02
                   MOVE ZERO TO VISITS(LOC-N)
                   PERFORM DWARF-TURN THRU DWARF-END
                   IF DEATH-QUERY NOT = 'Y' AND
                       QUIT-FLAG NOT = 'Y'
                       PERFORM SHOW-ROOM THRU ROOM-END END-IF
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 67)
               MOVE "Y" TO EV-02
                   IF LOC-N < 8 MOVE 57 TO MSG-N
                   ELSE MOVE 58 TO MSG-N END-IF
                   PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2020)
               MOVE "Y" TO EV-02
               PERFORM SHOW-INVENTORY
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2001)
               MOVE "Y" TO EV-02
               PERFORM TAKE-OBJECT THRU TAKE-END
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2002)
               MOVE "Y" TO EV-02
               PERFORM DROP-OBJECT THRU DROP-END
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2004 OR VERB-N = 2006)
               MOVE "Y" TO EV-02
                   PERFORM OPEN-ACTION
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2007 OR VERB-N = 2008)
               MOVE "Y" TO EV-02
                   PERFORM LAMP-ACTION
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2009)
               MOVE "Y" TO EV-02
               PERFORM WAVE-ROD
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2013)
               MOVE "Y" TO EV-02
               PERFORM POUR-LIQ THRU POUR-END
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2014)
               MOVE "Y" TO EV-02
               PERFORM EAT-FOOD
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2015)
               MOVE "Y" TO EV-02
               PERFORM DRINK-LIQ
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2022)
               MOVE "Y" TO EV-02
               PERFORM FILL-LIQ THRU FILL-END
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2028)
               MOVE "Y" TO EV-02
               PERFORM BREAK-ACTION
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 8)
               MOVE "Y" TO EV-02
               PERFORM GO-BACK
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 2005)
               MOVE "Y" TO EV-02
                   MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = 21)
               MOVE "Y" TO EV-02
               CONTINUE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N > 0 AND VERB-N < 1000)
               MOVE "Y" TO EV-02
                   MOVE VERB-N TO MOTION
                   PERFORM TRAVEL-TURN
           END-IF
           IF EV-02 = "N" AND
               (VERB-N >= 3000)
               MOVE "Y" TO EV-02
                   COMPUTE MSG-N = VERB-N - 3000
                   PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N" AND
               (VERB-N = ZERO)
               MOVE "Y" TO EV-02
                   MOVE 60 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-02 = "N"
               MOVE "Y" TO EV-02
               DISPLAY 'ACTION NOT YET IMPLEMENTED.'
           END-IF.
           IF QUIT-FLAG NOT = 'Y' AND DEATH-QUERY NOT = 'Y'
               AND QUIT-QUERY NOT = 'Y' AND HINT-QUERY = ZERO
               AND DRAGON-QUERY NOT = 'Y'
               PERFORM CHECK-HINTS END-IF.
       COMMAND-END.
           EXIT.
       GET-TOKEN.
           MOVE SPACE TO TOKEN-TEXT.
           MOVE ZERO TO TOKEN-N.
           PERFORM UNTIL INPUT-POS > 80
               IF INPUT-CHAR(INPUT-POS) NOT = SPACE
                   GO TO TOKEN-START
               END-IF
               ADD 1 TO INPUT-POS
           END-PERFORM.
       TOKEN-START.
           PERFORM UNTIL INPUT-POS > 80
               IF INPUT-CHAR(INPUT-POS) = SPACE
                   GO TO TOKEN-END
               END-IF
               IF TOKEN-N < 5
                   ADD 1 TO TOKEN-N
                   MOVE INPUT-CHAR(INPUT-POS)
                       TO TOKEN-CHAR(TOKEN-N)
               END-IF
               ADD 1 TO INPUT-POS
           END-PERFORM.
       TOKEN-END.
           EXIT.
       LOOKUP-WORD.
           MOVE ZERO TO FOUND-N.
           IF TOKEN-TEXT NOT = SPACE
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > VCOUNT
                   OR FOUND-N NOT = ZERO
                   IF V-WORD(I) = TOKEN-TEXT
                       DIVIDE V-CODE(I) BY 1000
                           GIVING VOC-TYPE REMAINDER REM-N
                       IF WANT-TYPE = 9 OR WANT-TYPE = VOC-TYPE
                           MOVE V-CODE(I) TO FOUND-N
                       END-IF
                   END-IF
               END-PERFORM
           END-IF.
       GO-BACK.
           MOVE ZERO TO MOTION.
           IF PREV-LOC NOT = ZERO AND PREV-LOC NOT = LOC-N
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > TCOUNT
                   OR MOTION NOT = ZERO
                   IF T-ROOM(I) = LOC-N AND T-DEST(I) = PREV-LOC
                       MOVE T-VERB(I) TO MOTION
                   END-IF
               END-PERFORM
           END-IF.
           IF MOTION = ZERO
               IF PREV-LOC = ZERO OR PREV-LOC = LOC-N
                   MOVE 91 TO MSG-N
               ELSE MOVE 140 TO MSG-N END-IF
               PERFORM SHOW-MESSAGE
           ELSE PERFORM TRAVEL-TURN END-IF.
       TRAVEL-TURN.
           MOVE LOC-N TO START-LOC.
           PERFORM TEST-DARK.
           MOVE DARK-NOW TO DARK-BEFORE.
           MOVE ZERO TO HOPS.
           PERFORM MOVE-ONCE THRU MOVE-END.
           PERFORM UNTIL MOVED-FLAG NOT = 'Y' OR HOPS >= 20
               OR DEATH-QUERY = 'Y' OR QUIT-FLAG = 'Y'
               IF ROOM-FLAGS(LOC-N) NOT = 2
                   MOVE 'N' TO MOVED-FLAG
               ELSE
                   PERFORM SHOW-ROOM THRU ROOM-END
                   ADD 1 TO HOPS
                   MOVE 1 TO MOTION
                   PERFORM MOVE-ONCE THRU MOVE-END
               END-IF
           END-PERFORM.
           IF HOPS >= 20 DISPLAY 'FORCED ROUTE LIMIT.'.
           IF CLOSING-FLAG = 'Y' AND LOC-N < 9
               AND DEATH-QUERY NOT = 'Y'
               MOVE START-LOC TO LOC-N
               PERFORM CLOSING-PANIC END-IF.
           IF DEATH-QUERY NOT = 'Y' AND QUIT-FLAG NOT = 'Y'
               PERFORM BLOCK-RETREAT
               IF LOC-N NOT = START-LOC
                   MOVE START-LOC TO PREV-LOC END-IF
               PERFORM DWARF-TURN THRU DWARF-END
           END-IF.
           IF DEATH-QUERY NOT = 'Y' AND QUIT-FLAG NOT = 'Y'
               PERFORM TEST-DARK
               IF DARK-BEFORE = 'Y' AND DARK-NOW = 'Y'
                   PERFORM NEXT-RANDOM
                   DIVIDE RANDOM-N BY 100 GIVING QUOT-N
                       REMAINDER REM-N
                   IF REM-N < 35
                       MOVE 23 TO MSG-N PERFORM SHOW-MESSAGE
                       PERFORM START-DEATH END-IF
               END-IF
           END-IF.
           IF DEATH-QUERY NOT = 'Y' AND QUIT-FLAG NOT = 'Y'
               PERFORM SHOW-ROOM THRU ROOM-END END-IF.
       MOVE-ONCE.
           MOVE 'N' TO MOVED-FLAG MATCH-FLAG.
           MOVE 1 TO I.
           PERFORM UNTIL I > TCOUNT OR MATCH-FLAG = 'Y'
               IF T-ROOM(I) = LOC-N AND
                   (T-VERB(I) = MOTION OR T-VERB(I) = 1)
                   MOVE 'Y' TO MATCH-FLAG
               ELSE
                   ADD 1 TO I
               END-IF
           END-PERFORM.
           IF MATCH-FLAG = 'N'
               MOVE 12 TO MSG-N
               IF MOTION >= 43 AND MOTION <= 50
                   MOVE 9 TO MSG-N END-IF
               IF MOTION = 29 OR MOTION = 30
                   MOVE 9 TO MSG-N END-IF
               IF MOTION = 7 OR MOTION = 36 OR MOTION = 37
                   MOVE 10 TO MSG-N END-IF
               IF MOTION = 11 OR MOTION = 19
                   MOVE 11 TO MSG-N END-IF
               IF MOTION = 62 OR MOTION = 65
                   MOVE 42 TO MSG-N END-IF
               IF MOTION = 17 MOVE 80 TO MSG-N END-IF
               PERFORM SHOW-MESSAGE
               GO TO MOVE-END.
       TRY-ROUTE.
           IF I > TCOUNT GO TO ROUTE-ERROR.
           IF T-ROOM(I) NOT = LOC-N GO TO ROUTE-ERROR.
           MOVE T-COND(I) TO COND-N.
           MOVE T-DEST(I) TO DEST-N.
           PERFORM TEST-CONDITION.
           IF ACCEPTED-FLAG = 'Y' AND DEST-N = 302
               MOVE LOC-N TO O-PLACE(59)
               MOVE 'N' TO ACCEPTED-FLAG.
           IF ACCEPTED-FLAG = 'Y'
               MOVE "N" TO EV-03
               IF EV-03 = "N" AND
                   (DEST-N = ZERO)
                   MOVE "Y" TO EV-03
                       MOVE 23 TO MSG-N PERFORM SHOW-MESSAGE
                       PERFORM START-DEATH
               END-IF
               IF EV-03 = "N" AND
                   (DEST-N <= 140)
                   MOVE "Y" TO EV-03
                       MOVE DEST-N TO LOC-N
                       MOVE 'Y' TO MOVED-FLAG
               END-IF
               IF EV-03 = "N" AND
                   (DEST-N > 500)
                   MOVE "Y" TO EV-03
                       COMPUTE MSG-N = DEST-N - 500
                       PERFORM SHOW-MESSAGE
               END-IF
               IF EV-03 = "N" AND
                   (DEST-N = 301)
                   MOVE "Y" TO EV-03
                       PERFORM COUNT-HOLD
                       IF HOLD-N = ZERO OR
                           (HOLD-N = 1 AND O-PLACE(59) = -1)
                           COMPUTE LOC-N = 199 - LOC-N
                           MOVE 'Y' TO MOVED-FLAG
                       ELSE
                           MOVE 117 TO MSG-N
                           PERFORM SHOW-MESSAGE
                       END-IF
               END-IF
               IF EV-03 = "N" AND
                   (DEST-N = 303)
                   MOVE "Y" TO EV-03
                   PERFORM CROSS-CHASM
               END-IF
               IF EV-03 = "N"
                   MOVE "Y" TO EV-03
                       DISPLAY 'UNKNOWN SPECIAL ROUTE.'
               END-IF
               GO TO MOVE-END.
           ADD 1 TO I.
           PERFORM UNTIL I > TCOUNT
               IF T-ROOM(I) NOT = LOC-N GO TO ROUTE-ERROR
               END-IF
               IF T-COND(I) NOT = COND-N OR
                   T-DEST(I) NOT = DEST-N GO TO TRY-ROUTE
               END-IF
               ADD 1 TO I
           END-PERFORM.
       ROUTE-ERROR.
           DISPLAY 'TRAVEL TABLE ERROR AT ROOM ' LOC-N.
       MOVE-END.
           EXIT.
       TEST-CONDITION.
           MOVE 'N' TO ACCEPTED-FLAG.
           IF COND-N = ZERO
               MOVE 'Y' TO ACCEPTED-FLAG
           ELSE
               IF COND-N <= 100
                   COMPUTE WORK-N = SEED-N * 17 + 43
                   DIVIDE WORK-N BY 997 GIVING QUOT-N
                       REMAINDER SEED-N
                   DIVIDE SEED-N BY 100 GIVING QUOT-N
                       REMAINDER REM-N
                   IF REM-N < COND-N
                       MOVE 'Y' TO ACCEPTED-FLAG END-IF
               ELSE
                   DIVIDE COND-N BY 100 GIVING COND-CLASS
                       REMAINDER COND-OBJ
                   IF COND-OBJ > ZERO AND COND-OBJ <= 99
                       PERFORM OBJECT-CONDITION
                   END-IF
               END-IF
           END-IF.
       OBJECT-CONDITION.
           IF COND-N <= 300
               IF O-PLACE(COND-OBJ) = -1
                   MOVE 'Y' TO ACCEPTED-FLAG END-IF
               IF COND-N > 200 AND
                   (O-PLACE(COND-OBJ) = LOC-N OR
                    O-FIXED(COND-OBJ) = LOC-N)
                   MOVE 'Y' TO ACCEPTED-FLAG END-IF
           ELSE
               SUBTRACT 3 FROM COND-CLASS
               IF O-PROP(COND-OBJ) NOT = COND-CLASS
                   MOVE 'Y' TO ACCEPTED-FLAG END-IF
           END-IF.
       COUNT-HOLD.
           MOVE ZERO TO HOLD-N.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 99
               IF O-PLACE(K) = -1 AND K NOT = 21 AND K NOT = 22
                   ADD 1 TO HOLD-N END-IF
           END-PERFORM.
       TAKE-OBJECT.
           IF OBJECT-N < 1 OR OBJECT-N > 99
               DISPLAY 'TAKE WHAT?' GO TO TAKE-END.
           IF OBJECT-N = 18 AND KNIFE-ROOM = LOC-N
               MOVE ZERO TO KNIFE-ROOM
               MOVE 116 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-END.
           IF OBJECT-N = 21 OR OBJECT-N = 22
               PERFORM TAKE-LIQ THRU TAKE-LIQ-END
               GO TO TAKE-END.
           IF O-PLACE(OBJECT-N) = -1
               MOVE 24 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-END.
           IF O-PLACE(OBJECT-N) NOT = LOC-N
               DISPLAY 'I SEE NO SUCH OBJECT HERE.'
               GO TO TAKE-END.
           IF O-FIXED(OBJECT-N) NOT = ZERO
               MOVE 25 TO MSG-N
               IF OBJECT-N = 35 AND O-PROP(35) = 1
                   MOVE 169 TO MSG-N END-IF
               IF OBJECT-N = 64 AND O-PROP(35) NOT = ZERO
                   MOVE 170 TO MSG-N END-IF
               IF OBJECT-N = 24 AND O-PROP(24) <= ZERO
                   MOVE 115 TO MSG-N END-IF
               PERFORM SHOW-MESSAGE GO TO TAKE-END.
           PERFORM COUNT-HOLD.
           IF HOLD-N >= 7
               MOVE 92 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-END.
           IF OBJECT-N = 8 AND O-PROP(8) = ZERO
               IF O-PLACE(5) = -1
                   MOVE 26 TO MSG-N PERFORM SHOW-MESSAGE
                   GO TO TAKE-END END-IF
               IF O-PLACE(4) NOT = -1
                   MOVE 27 TO MSG-N PERFORM SHOW-MESSAGE
                   GO TO TAKE-END END-IF
               MOVE 1 TO O-PROP(8).
           IF O-PROP(8) NOT = ZERO
               IF OBJECT-N = 4 MOVE -1 TO O-PLACE(8) END-IF
               IF OBJECT-N = 8 MOVE -1 TO O-PLACE(4) END-IF
           END-IF.
           MOVE -1 TO O-PLACE(OBJECT-N).
           IF CLOSED-FLAG = 'Y' PERFORM REVEAL-CARRIED END-IF.
           IF OBJECT-N = 20 PERFORM SYNC-LIQ END-IF.
           MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE.
       TAKE-END.
           EXIT.
       DROP-OBJECT.
           IF OBJECT-N < 1 OR OBJECT-N > 99
               DISPLAY 'DROP WHAT?' GO TO DROP-END.
           IF OBJECT-N = 21 OR OBJECT-N = 22
               PERFORM GET-LIQ
               IF OBJECT-N = LIQ-N MOVE 20 TO OBJECT-N END-IF
           END-IF.
           IF O-PLACE(OBJECT-N) NOT = -1
               MOVE 29 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO DROP-END.
           IF OBJECT-N = 58
               PERFORM DROP-VASE
               GO TO DROP-END.
           IF OBJECT-N = 54 AND O-PLACE(38) = LOC-N
               MOVE ZERO TO O-PLACE(54)
               MOVE LOC-N TO O-PLACE(39)
               MOVE ZERO TO O-PROP(39) P-S
               MOVE 39 TO P-N PERFORM SHOW-OBJECT
               GO TO DROP-END.
           IF OBJECT-N = 35
               IF O-PLACE(33) = LOC-N OR O-FIXED(33) = LOC-N
                   MOVE 163 TO MSG-N PERFORM SHOW-MESSAGE
                   PERFORM REMOVE-TROLL
                   MOVE 2 TO O-PROP(33)
               ELSE MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE END-IF
               MOVE LOC-N TO O-PLACE(35)
               GO TO DROP-END.
           IF OBJECT-N = 8 AND O-PLACE(11) = LOC-N
               MOVE 30 TO MSG-N PERFORM SHOW-MESSAGE
               IF CLOSED-FLAG = 'Y'
                   PERFORM DISTURB-REPOSITORY
                   GO TO DROP-END END-IF
               MOVE ZERO TO O-PLACE(11)
               MOVE 1 TO O-PROP(11)
           ELSE
               IF OBJECT-N = 8 AND O-PROP(31) = ZERO AND
                   (O-PLACE(31) = LOC-N OR O-FIXED(31) = LOC-N)
                   MOVE 154 TO MSG-N PERFORM SHOW-MESSAGE
                   MOVE ZERO TO O-PLACE(8) O-PROP(8)
                   GO TO DROP-END
               END-IF
               MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF.
           IF OBJECT-N = 4 AND O-PROP(8) NOT = ZERO
               MOVE LOC-N TO O-PLACE(8) END-IF.
           IF OBJECT-N = 8 MOVE ZERO TO O-PROP(8) END-IF.
           MOVE LOC-N TO O-PLACE(OBJECT-N).
           IF OBJECT-N = 20 PERFORM SYNC-LIQ END-IF.
       DROP-END.
           EXIT.
       SHOW-INVENTORY.
           PERFORM COUNT-HOLD.
           IF HOLD-N = ZERO
               MOVE 98 TO MSG-N PERFORM SHOW-MESSAGE
           ELSE
               MOVE 99 TO MSG-N PERFORM SHOW-MESSAGE
               PERFORM VARYING X-N FROM 1 BY 1 UNTIL X-N > 99
                   IF O-PLACE(X-N) = -1 AND
                       X-N NOT = 21 AND X-N NOT = 22
                       AND X-N NOT = 35
                       MOVE X-N TO P-N MOVE 9999 TO P-S
                       PERFORM SHOW-OBJECT
                   END-IF
               END-PERFORM
               IF O-PLACE(35) = -1
                   MOVE 141 TO MSG-N PERFORM SHOW-MESSAGE END-IF
           END-IF.
       WAVE-ROD.
           IF OBJECT-N NOT = 5
               MOVE 42 TO MSG-N PERFORM SHOW-MESSAGE
           ELSE
               IF O-PLACE(5) NOT = -1
                   MOVE 29 TO MSG-N PERFORM SHOW-MESSAGE
               ELSE
                   IF O-PLACE(12) = LOC-N OR O-FIXED(12) = LOC-N
                       COMPUTE O-PROP(12) = 1 - O-PROP(12)
                       MOVE 12 TO P-N
                       COMPUTE P-S = 2 - O-PROP(12)
                       PERFORM SHOW-OBJECT
                   ELSE MOVE 42 TO MSG-N PERFORM SHOW-MESSAGE
                   END-IF
               END-IF
           END-IF.
       GRATE-ACTION.
           IF CLOSING-FLAG = 'Y' AND
               (LOC-N = 8 OR LOC-N = 9 OR LOC-N = 116)
               PERFORM CLOSING-PANIC
           ELSE PERFORM GRATE-NORMAL END-IF.
       GRATE-NORMAL.
           IF OBJECT-N = ZERO AND WORD-TWO = SPACE
               MOVE 3 TO OBJECT-N END-IF.
           IF OBJECT-N NOT = 3 OR (LOC-N NOT = 8 AND
               LOC-N NOT = 9)
               DISPLAY 'GRATE NOT HERE OR NOT SPECIFIED.'
           ELSE
               IF O-PLACE(1) NOT = -1 AND
                   O-PLACE(1) NOT = LOC-N
                   MOVE 31 TO MSG-N
               ELSE
                   IF VERB-N = 2004
                       IF O-PROP(3) = 1 MOVE 37 TO MSG-N
                       ELSE MOVE 1 TO O-PROP(3)
                           MOVE 36 TO MSG-N END-IF
                   ELSE
                       IF O-PROP(3) = ZERO MOVE 34 TO MSG-N
                       ELSE MOVE ZERO TO O-PROP(3)
                           MOVE 35 TO MSG-N END-IF
                   END-IF
               END-IF
               PERFORM SHOW-MESSAGE
           END-IF.
       LAMP-ACTION.
           IF (OBJECT-N = ZERO AND WORD-TWO NOT = SPACE)
               OR (OBJECT-N NOT = ZERO AND OBJECT-N NOT = 2)
               DISPLAY 'THAT IS NOT A LAMP.'
           ELSE
               PERFORM SET-LAMP END-IF.
       SET-LAMP.
           IF O-PLACE(2) NOT = -1 AND O-PLACE(2) NOT = LOC-N
               MOVE 38 TO MSG-N
           ELSE
               IF VERB-N = 2007
                   IF LAMP-LEFT < ZERO MOVE 184 TO MSG-N
                   ELSE MOVE 1 TO O-PROP(2) MOVE 39 TO MSG-N
                   END-IF
               ELSE MOVE ZERO TO O-PROP(2) MOVE 40 TO MSG-N
               END-IF
           END-IF.
           PERFORM SHOW-MESSAGE.
       GET-LIQ.
           MOVE ZERO TO LIQ-N.
           IF O-PROP(20) = ZERO MOVE 21 TO LIQ-N END-IF.
           IF O-PROP(20) = 2 MOVE 22 TO LIQ-N END-IF.
       GET-ROOM-LIQ.
           MOVE ZERO TO ROOM-LIQ.
           DIVIDE ROOM-FLAGS(LOC-N) BY 4 GIVING QUOT-N
               REMAINDER REM-N.
           DIVIDE QUOT-N BY 2 GIVING WORK-N REMAINDER REM-N.
           IF REM-N = 1
               DIVIDE ROOM-FLAGS(LOC-N) BY 2 GIVING QUOT-N
                   REMAINDER REM-N
               DIVIDE QUOT-N BY 2 GIVING WORK-N REMAINDER REM-N
               IF REM-N = ZERO MOVE 21 TO ROOM-LIQ
               ELSE MOVE 22 TO ROOM-LIQ END-IF
           END-IF.
       SYNC-LIQ.
           MOVE ZERO TO O-PLACE(21) O-PLACE(22).
           PERFORM GET-LIQ.
           IF LIQ-N NOT = ZERO AND O-PLACE(20) = -1
               MOVE -1 TO O-PLACE(LIQ-N) END-IF.
       TAKE-LIQ.
           PERFORM GET-LIQ.
           IF (O-PLACE(20) = LOC-N OR O-PLACE(20) = -1)
               AND OBJECT-N = LIQ-N
               MOVE 20 TO OBJECT-N
               IF O-PLACE(20) = -1
                   MOVE 24 TO MSG-N
               ELSE
                   PERFORM COUNT-HOLD
                   IF HOLD-N >= 7 MOVE 92 TO MSG-N
                   ELSE MOVE -1 TO O-PLACE(20)
                       PERFORM SYNC-LIQ MOVE 54 TO MSG-N END-IF
               END-IF
               PERFORM SHOW-MESSAGE
               GO TO TAKE-LIQ-END.
           IF O-PLACE(20) NOT = -1
               MOVE 104 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-LIQ-END.
           PERFORM GET-ROOM-LIQ.
           IF LIQ-N NOT = ZERO
               MOVE 105 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-LIQ-END.
           IF ROOM-LIQ NOT = OBJECT-N
               MOVE 106 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO TAKE-LIQ-END.
           MOVE 20 TO OBJECT-N.
           PERFORM FILL-LIQ THRU FILL-END.
       TAKE-LIQ-END.
           EXIT.
       FILL-LIQ.
           IF OBJECT-N = 58
               PERFORM GET-ROOM-LIQ
               IF ROOM-LIQ = ZERO MOVE 144 TO MSG-N
               ELSE
                   IF O-PLACE(58) NOT = -1 MOVE 29 TO MSG-N
                   ELSE MOVE 145 TO MSG-N
                       MOVE 2 TO O-PROP(58)
                       MOVE -1 TO O-FIXED(58)
                       MOVE LOC-N TO O-PLACE(58) END-IF
               END-IF
               PERFORM SHOW-MESSAGE GO TO FILL-END.
           IF OBJECT-N NOT = ZERO AND OBJECT-N NOT = 20
               MOVE 109 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO FILL-END.
           IF O-PLACE(20) NOT = LOC-N AND O-PLACE(20) NOT = -1
               MOVE 104 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO FILL-END.
           PERFORM GET-LIQ.
           IF LIQ-N NOT = ZERO
               MOVE 105 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO FILL-END.
           PERFORM GET-ROOM-LIQ.
           MOVE "N" TO EV-04
           IF EV-04 = "N" AND
               (ROOM-LIQ = 21)
               MOVE "Y" TO EV-04
               MOVE ZERO TO O-PROP(20)
                   MOVE 107 TO MSG-N
           END-IF
           IF EV-04 = "N" AND
               (ROOM-LIQ = 22)
               MOVE "Y" TO EV-04
               MOVE 2 TO O-PROP(20)
                   MOVE 108 TO MSG-N
           END-IF
           IF EV-04 = "N"
               MOVE "Y" TO EV-04
               MOVE 106 TO MSG-N
           END-IF.
           PERFORM SYNC-LIQ.
           PERFORM SHOW-MESSAGE.
       FILL-END.
           EXIT.
       POUR-LIQ.
           PERFORM GET-LIQ.
           IF OBJECT-N = ZERO OR OBJECT-N = 20
               MOVE LIQ-N TO OBJECT-N END-IF.
           IF LIQ-N = ZERO OR OBJECT-N NOT = LIQ-N
               MOVE 78 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO POUR-END.
           IF O-PLACE(20) NOT = -1
               MOVE 29 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO POUR-END.
           MOVE 1 TO O-PROP(20).
           PERFORM SYNC-LIQ.
           IF O-PLACE(9) = LOC-N OR O-FIXED(9) = LOC-N
               MOVE ZERO TO O-PROP(9)
               IF OBJECT-N = 22 MOVE 1 TO O-PROP(9) END-IF
               COMPUTE MSG-N = 113 + O-PROP(9)
               PERFORM SHOW-MESSAGE GO TO POUR-END.
           IF O-PLACE(24) = LOC-N OR O-FIXED(24) = LOC-N
               IF OBJECT-N NOT = 21
                   MOVE 112 TO MSG-N PERFORM SHOW-MESSAGE
               ELSE
                   MOVE 24 TO P-N
                   COMPUTE P-S = O-PROP(24) + 1
                   PERFORM SHOW-OBJECT
                   ADD 2 TO O-PROP(24)
                   IF O-PROP(24) >= 6 MOVE ZERO TO O-PROP(24)
                   END-IF
                   DIVIDE O-PROP(24) BY 2 GIVING O-PROP(25)
                   PERFORM SHOW-ROOM THRU ROOM-END
               END-IF
               GO TO POUR-END.
           MOVE 77 TO MSG-N PERFORM SHOW-MESSAGE.
       POUR-END.
           EXIT.
       DRINK-LIQ.
           PERFORM GET-LIQ.
           PERFORM GET-ROOM-LIQ.
           MOVE "N" TO EV-05
           IF EV-05 = "N" AND
               (OBJECT-N NOT = ZERO AND OBJECT-N NOT = 21)
               MOVE "Y" TO EV-05
                   MOVE 110 TO MSG-N
           END-IF
           IF EV-05 = "N" AND
               (LIQ-N = 21 AND (O-PLACE(20) = -1 OR O-PLACE(20) =
               LOC-N))
               MOVE "Y" TO EV-05
                   MOVE 1 TO O-PROP(20)
                   PERFORM SYNC-LIQ MOVE 74 TO MSG-N
           END-IF
           IF EV-05 = "N" AND
               (ROOM-LIQ = 21)
               MOVE "Y" TO EV-05
               MOVE 73 TO MSG-N
           END-IF
           IF EV-05 = "N"
               MOVE "Y" TO EV-05
               MOVE 110 TO MSG-N
           END-IF.
           PERFORM SHOW-MESSAGE.
       EAT-FOOD.
           IF (OBJECT-N = ZERO OR OBJECT-N = 19) AND
               (O-PLACE(19) = LOC-N OR O-PLACE(19) = -1)
               MOVE ZERO TO O-PLACE(19) MOVE 72 TO MSG-N
           ELSE MOVE 71 TO MSG-N END-IF.
           PERFORM SHOW-MESSAGE.
       OPEN-ACTION.
           MOVE "N" TO EV-06
           IF EV-06 = "N" AND
               (OBJECT-N = 9)
               MOVE "Y" TO EV-06
                   IF O-PLACE(9) NOT = LOC-N
                       MOVE 28 TO MSG-N
                   ELSE
                       IF O-PROP(9) = 1 MOVE 54 TO MSG-N
                       ELSE MOVE 111 TO MSG-N END-IF
                   END-IF
                   PERFORM SHOW-MESSAGE
           END-IF
           IF EV-06 = "N" AND
               (OBJECT-N = 14 OR OBJECT-N = 15)
               MOVE "Y" TO EV-06
               PERFORM OPEN-SHELL
           END-IF
           IF EV-06 = "N" AND
               (OBJECT-N = 64)
               MOVE "Y" TO EV-06
               PERFORM CHAIN-ACTION THRU CHAIN-END
           END-IF
           IF EV-06 = "N" AND
               (OBJECT-N = 4)
               MOVE "Y" TO EV-06
               MOVE 32 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-06 = "N" AND
               (OBJECT-N = 1)
               MOVE "Y" TO EV-06
               MOVE 55 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-06 = "N"
               MOVE "Y" TO EV-06
               PERFORM GRATE-ACTION
           END-IF.
       OPEN-SHELL.
           IF O-PLACE(OBJECT-N) NOT = LOC-N AND
               O-PLACE(OBJECT-N) NOT = -1
               MOVE 28 TO MSG-N
           ELSE
               COMPUTE MSG-N = 124 + OBJECT-N - 14
               IF O-PLACE(OBJECT-N) = -1
                   COMPUTE MSG-N = 120 + OBJECT-N - 14 END-IF
               IF O-PLACE(57) NOT = -1
                   COMPUTE MSG-N = 122 + OBJECT-N - 14 END-IF
               IF VERB-N = 2006 MOVE 61 TO MSG-N END-IF
               IF MSG-N = 124
                   MOVE ZERO TO O-PLACE(14)
                   MOVE LOC-N TO O-PLACE(15)
                   MOVE 105 TO O-PLACE(61)
               END-IF
           END-IF.
           PERFORM SHOW-MESSAGE.
       DROP-VASE.
           MOVE LOC-N TO O-PLACE(58).
           IF LOC-N = 96
               MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
           ELSE
               MOVE 2 TO O-PROP(58)
               IF O-PLACE(10) = LOC-N OR O-FIXED(10) = LOC-N
                   MOVE ZERO TO O-PROP(58) END-IF
               MOVE 58 TO P-N
               COMPUTE P-S = O-PROP(58) + 1
               PERFORM SHOW-OBJECT
               IF O-PROP(58) NOT = ZERO
                   MOVE -1 TO O-FIXED(58) END-IF
           END-IF.
       BREAK-VASE.
           IF OBJECT-N = 58 AND O-PROP(58) = ZERO AND
               (O-PLACE(58) = LOC-N OR O-PLACE(58) = -1)
               MOVE LOC-N TO O-PLACE(58)
               MOVE 2 TO O-PROP(58) MOVE -1 TO O-FIXED(58)
               MOVE 198 TO MSG-N
           ELSE MOVE 110 TO MSG-N END-IF.
           PERFORM SHOW-MESSAGE.
       LAMP-TICK.
           IF O-PROP(2) = 1 AND LAMP-LEFT > ZERO
               SUBTRACT 1 FROM LAMP-LEFT END-IF.
           IF LAMP-LEFT <= 30 AND LAMP-LEFT >= ZERO AND
               O-PROP(39) = ZERO AND
               (O-PLACE(39) = LOC-N OR O-PLACE(39) = -1) AND
               (O-PLACE(2) = LOC-N OR O-PLACE(2) = -1)
               MOVE 1 TO O-PROP(39)
               IF O-PLACE(39) = -1
                   MOVE LOC-N TO O-PLACE(39) END-IF
               MOVE SPACE TO LAMP-WARN
               ADD 2500 TO LAMP-LEFT
               MOVE 188 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF.
           IF LAMP-LEFT = ZERO
               MOVE -1 TO LAMP-LEFT
               MOVE ZERO TO O-PROP(2)
               MOVE 184 TO MSG-N PERFORM SHOW-MESSAGE END-IF.
           IF LAMP-LEFT < ZERO AND LOC-N <= 8
               MOVE 185 TO MSG-N PERFORM SHOW-MESSAGE
               MOVE 'Y' TO QUIT-FLAG GAVEUP-FLAG
           ELSE
               IF LAMP-LEFT >= ZERO AND LAMP-LEFT <= 30
                   AND LAMP-WARN NOT = 'Y' AND
                   (O-PLACE(2) = -1 OR O-PLACE(2) = LOC-N)
                   MOVE 'Y' TO LAMP-WARN
                   MOVE 187 TO MSG-N
                   IF O-PLACE(39) = ZERO MOVE 183 TO MSG-N END-IF
                   IF O-PROP(39) = 1 MOVE 189 TO MSG-N END-IF
                   PERFORM SHOW-MESSAGE
               END-IF
           END-IF.
       REMOVE-TROLL.
           MOVE ZERO TO O-PLACE(33) O-FIXED(33).
           MOVE 117 TO O-PLACE(34).
           MOVE 122 TO O-FIXED(34).
       RESTORE-TROLL.
           MOVE ZERO TO O-PLACE(34) O-FIXED(34).
           MOVE 117 TO O-PLACE(33).
           MOVE 122 TO O-FIXED(33).
       CROSS-CHASM.
           IF O-PROP(33) = 1
               MOVE 33 TO P-N MOVE 1 TO P-S
               PERFORM SHOW-OBJECT
               MOVE ZERO TO O-PROP(33)
               PERFORM RESTORE-TROLL
           ELSE
               IF O-PROP(33) = ZERO MOVE 1 TO O-PROP(33)
               END-IF
               COMPUTE LOC-N = 239 - LOC-N
               IF O-PLACE(35) = -1
                   MOVE 162 TO MSG-N PERFORM SHOW-MESSAGE
                   MOVE 1 TO O-PROP(32)
                   MOVE 2 TO O-PROP(33)
                   MOVE LOC-N TO O-PLACE(35)
                   MOVE -1 TO O-FIXED(35)
                   MOVE 3 TO O-PROP(35)
                   PERFORM START-DEATH
               ELSE MOVE 'Y' TO MOVED-FLAG END-IF
           END-IF.
       CHAIN-ACTION.
           IF O-PLACE(64) NOT = LOC-N AND O-PLACE(64) NOT = -1
               MOVE 28 TO MSG-N GO TO CHAIN-MSG.
           IF O-PLACE(1) NOT = LOC-N AND O-PLACE(1) NOT = -1
               MOVE 31 TO MSG-N GO TO CHAIN-MSG.
           IF VERB-N = 2006
               MOVE "N" TO EV-07
               IF EV-07 = "N" AND
                   (O-PROP(64) NOT = ZERO)
                   MOVE "Y" TO EV-07
                   MOVE 34 TO MSG-N
               END-IF
               IF EV-07 = "N" AND
                   (LOC-N NOT = 130)
                   MOVE "Y" TO EV-07
                   MOVE 173 TO MSG-N
               END-IF
               IF EV-07 = "N"
                   MOVE "Y" TO EV-07
                       MOVE 2 TO O-PROP(64)
                       MOVE LOC-N TO O-PLACE(64)
                       MOVE -1 TO O-FIXED(64)
                       MOVE 172 TO MSG-N
               END-IF
           ELSE
               MOVE "N" TO EV-08
               IF EV-08 = "N" AND
                   (O-PROP(64) = ZERO)
                   MOVE "Y" TO EV-08
                   MOVE 37 TO MSG-N
               END-IF
               IF EV-08 = "N" AND
                   (O-PROP(35) = ZERO)
                   MOVE "Y" TO EV-08
                   MOVE 41 TO MSG-N
               END-IF
               IF EV-08 = "N"
                   MOVE "Y" TO EV-08
                       MOVE ZERO TO O-PROP(64) O-FIXED(64)
                       IF O-PROP(35) NOT = 3
                           MOVE 2 TO O-PROP(35) END-IF
                       COMPUTE O-FIXED(35) = 2 - O-PROP(35)
                       MOVE 171 TO MSG-N
               END-IF
           END-IF.
       CHAIN-MSG.
           PERFORM SHOW-MESSAGE.
       CHAIN-END.
           EXIT.
       FEED-OBJECT.
           MOVE 14 TO MSG-N.
           IF OBJECT-N = 17 PERFORM FEED-DWARF END-IF.
           IF OBJECT-N > ZERO AND OBJECT-N <= 99
               IF O-PLACE(OBJECT-N) = LOC-N OR
                   O-FIXED(OBJECT-N) = LOC-N OR
                   O-PLACE(OBJECT-N) = -1
                   MOVE "N" TO EV-09
                   IF EV-09 = "N" AND
                       (OBJECT-N = 8)
                       MOVE "Y" TO EV-09
                       MOVE 100 TO MSG-N
                   END-IF
                   IF EV-09 = "N" AND
                       (OBJECT-N = 11)
                       MOVE "Y" TO EV-09
                           MOVE 102 TO MSG-N
                           IF O-PLACE(8) = LOC-N OR
                               O-PLACE(8) = -1
                               MOVE ZERO TO O-PLACE(8) O-PROP(8)
                               MOVE 101 TO MSG-N END-IF
                   END-IF
                   IF EV-09 = "N" AND
                       (OBJECT-N = 31)
                       MOVE "Y" TO EV-09
                           IF O-PROP(31) = ZERO
                               MOVE 102 TO MSG-N
                           ELSE MOVE 110 TO MSG-N END-IF
                   END-IF
                   IF EV-09 = "N" AND
                       (OBJECT-N = 33)
                       MOVE "Y" TO EV-09
                       MOVE 182 TO MSG-N
                   END-IF
                   IF EV-09 = "N" AND
                       (OBJECT-N = 35)
                       MOVE "Y" TO EV-09
                           MOVE 102 TO MSG-N
                           IF O-PROP(35) = 3
                               MOVE 110 TO MSG-N
                           ELSE
                               IF O-PLACE(19) = -1 OR
                                   O-PLACE(19) = LOC-N
                                   MOVE ZERO TO O-PLACE(19)
                                   MOVE 1 TO O-PROP(35)
                                   MOVE ZERO TO O-FIXED(28)
                                       O-PROP(28)
                                   MOVE 168 TO MSG-N END-IF
                           END-IF
                   END-IF
               END-IF
           END-IF.
           PERFORM SHOW-MESSAGE.
       THROW-OBJECT.
           IF OBJECT-N < 1 OR OBJECT-N > 99
               DISPLAY 'THROW WHAT?' GO TO THROW-END.
           IF O-PLACE(OBJECT-N) NOT = -1
               MOVE 29 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO THROW-END.
           IF OBJECT-N >= 50 AND OBJECT-N <= 64 AND
               (O-PLACE(33) = LOC-N OR O-FIXED(33) = LOC-N)
               MOVE ZERO TO O-PLACE(OBJECT-N)
               PERFORM REMOVE-TROLL
               MOVE 159 TO MSG-N PERFORM SHOW-MESSAGE
               GO TO THROW-END.
           IF OBJECT-N = 19 AND
               (O-PLACE(35) = LOC-N OR O-PLACE(35) = -1)
               MOVE 35 TO OBJECT-N PERFORM FEED-OBJECT
               GO TO THROW-END.
           IF OBJECT-N = 28
               PERFORM AXE-DWARF
               IF DW-PICK NOT = ZERO
                   GO TO THROW-END END-IF
               MOVE "N" TO EV-10
               IF EV-10 = "N" AND
                   (O-PROP(31) = ZERO AND (O-PLACE(31) = LOC-N OR
                   O-FIXED(31) = LOC-N))
                   MOVE "Y" TO EV-10
                       MOVE 152 TO MSG-N
               END-IF
               IF EV-10 = "N" AND
                   (O-PLACE(33) = LOC-N OR O-FIXED(33) = LOC-N)
                   MOVE "Y" TO EV-10
                   MOVE 158 TO MSG-N
               END-IF
               IF EV-10 = "N" AND
                   (O-PLACE(35) = LOC-N AND O-PROP(35) = ZERO)
                   MOVE "Y" TO EV-10
                       MOVE 164 TO MSG-N
                       MOVE -1 TO O-FIXED(28)
                       MOVE 1 TO O-PROP(28)
               END-IF
               IF EV-10 = "N"
                   MOVE "Y" TO EV-10
                   MOVE 54 TO MSG-N
               END-IF
               MOVE LOC-N TO O-PLACE(28)
               PERFORM SHOW-MESSAGE GO TO THROW-END.
           PERFORM DROP-OBJECT THRU DROP-END.
       THROW-END.
           EXIT.
       MAGIC-EGGS.
           MOVE WORD-ONE TO TOKEN-TEXT.
           MOVE 3 TO WANT-TYPE.
           PERFORM LOOKUP-WORD.
           MOVE ZERO TO MAGIC-STEP.
           IF FOUND-N >= 3001 AND FOUND-N <= 3005
               COMPUTE MAGIC-STEP = FOUND-N - 3000 END-IF.
           IF MAGIC-STEP = MAGIC-N + 1 AND MAGIC-STEP <= 4
               MOVE MAGIC-STEP TO MAGIC-N
               IF MAGIC-N = 4
                   MOVE ZERO TO MAGIC-N
                   PERFORM RESTORE-EGGS
               ELSE MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
               END-IF
           ELSE
               IF MAGIC-N = ZERO MOVE 42 TO MSG-N
               ELSE MOVE 151 TO MSG-N END-IF
               MOVE ZERO TO MAGIC-N
               PERFORM SHOW-MESSAGE
           END-IF.
       RESTORE-EGGS.
           IF O-PLACE(56) = 92 OR
               (O-PLACE(56) = -1 AND LOC-N = 92)
               MOVE 42 TO MSG-N PERFORM SHOW-MESSAGE
           ELSE
               IF O-PLACE(56) = ZERO AND O-PLACE(33) = ZERO
                   AND O-PROP(33) = ZERO
                   MOVE 1 TO O-PROP(33) END-IF
               MOVE 2 TO P-S
               IF O-PLACE(56) = LOC-N OR O-PLACE(56) = -1
                   MOVE 1 TO P-S END-IF
               IF LOC-N = 92 MOVE ZERO TO P-S END-IF
               MOVE 92 TO O-PLACE(56)
               MOVE 56 TO P-N PERFORM SHOW-OBJECT
           END-IF.
       KILL-OBJECT.
           IF CLOSED-FLAG = 'Y' AND OBJECT-N = 17
               PERFORM DISTURB-REPOSITORY
           ELSE PERFORM KILL-NORMAL END-IF.
       KILL-NORMAL.
           MOVE 44 TO MSG-N.
           IF OBJECT-N > ZERO AND OBJECT-N <= 99
               IF O-PLACE(OBJECT-N) = LOC-N OR
                   O-FIXED(OBJECT-N) = LOC-N OR
                   O-PLACE(OBJECT-N) = -1
                   MOVE "N" TO EV-11
                   IF EV-11 = "N" AND
                       (OBJECT-N = 8)
                       MOVE "Y" TO EV-11
                       MOVE ZERO TO O-PLACE(8) O-PROP(8)
                           MOVE 45 TO MSG-N
                   END-IF
                   IF EV-11 = "N" AND
                       (OBJECT-N = 11)
                       MOVE "Y" TO EV-11
                       MOVE 46 TO MSG-N
                   END-IF
                   IF EV-11 = "N" AND
                       (OBJECT-N = 14 OR OBJECT-N = 15)
                       MOVE "Y" TO EV-11
                       MOVE 150 TO MSG-N
                   END-IF
                   IF EV-11 = "N" AND
                       (OBJECT-N = 31)
                       MOVE "Y" TO EV-11
                           IF O-PROP(31) = ZERO
                               MOVE 49 TO MSG-N
                               MOVE 'Y' TO DRAGON-QUERY
                           ELSE MOVE 147 TO MSG-N END-IF
                   END-IF
                   IF EV-11 = "N" AND
                       (OBJECT-N = 33)
                       MOVE "Y" TO EV-11
                       MOVE 157 TO MSG-N
                   END-IF
                   IF EV-11 = "N" AND
                       (OBJECT-N = 35)
                       MOVE "Y" TO EV-11
                           COMPUTE MSG-N = 165 +
                               (O-PROP(35) + 1) / 2
                   END-IF
                   IF EV-11 = "N"
                       MOVE "Y" TO EV-11
                       MOVE 44 TO MSG-N
                   END-IF
               END-IF
           END-IF.
           PERFORM SHOW-MESSAGE.
       DEFEAT-DRAGON.
           MOVE 31 TO P-N MOVE 1 TO P-S PERFORM SHOW-OBJECT.
           MOVE 2 TO O-PROP(31).
           MOVE ZERO TO O-PROP(62) O-FIXED(62).
           MOVE -1 TO O-FIXED(31).
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 99
               IF O-PLACE(K) = 119 OR O-PLACE(K) = 121
                   MOVE 120 TO O-PLACE(K) END-IF
           END-PERFORM.
           MOVE 120 TO O-PLACE(31) O-PLACE(62) LOC-N.
           PERFORM SHOW-ROOM THRU ROOM-END.
       READ-OBJECT.
           IF CLOSED-FLAG = 'Y' AND OBJECT-N = 15
               AND O-PLACE(15) = -1
               IF HINT-TAKEN(2) = 'Y'
                   MOVE 194 TO MSG-N PERFORM SHOW-MESSAGE
               ELSE
                   MOVE 2 TO HINT-N HINT-QUERY
                   MOVE 192 TO MSG-N PERFORM SHOW-MESSAGE
               END-IF
           ELSE PERFORM READ-NORMAL END-IF.
       READ-NORMAL.
           MOVE 110 TO MSG-N.
           DIVIDE ROOM-FLAGS(LOC-N) BY 2 GIVING QUOT-N
               REMAINDER REM-N.
           IF REM-N = ZERO AND
               (O-PROP(2) NOT = 1 OR
                (O-PLACE(2) NOT = LOC-N AND O-PLACE(2) NOT = -1))
               MOVE 16 TO MSG-N
           ELSE
               IF OBJECT-N > ZERO AND OBJECT-N <= 99
                   IF O-PLACE(OBJECT-N) = LOC-N OR
                       O-PLACE(OBJECT-N) = -1 OR
                       O-FIXED(OBJECT-N) = LOC-N
                       MOVE "N" TO EV-12
                       IF EV-12 = "N" AND
                           (OBJECT-N = 16)
                           MOVE "Y" TO EV-12
                           MOVE 190 TO MSG-N
                       END-IF
                       IF EV-12 = "N" AND
                           (OBJECT-N = 13)
                           MOVE "Y" TO EV-12
                           MOVE 196 TO MSG-N
                       END-IF
                       IF EV-12 = "N" AND
                           (OBJECT-N = 36)
                           MOVE "Y" TO EV-12
                           MOVE 191 TO MSG-N
                       END-IF
                   END-IF
               END-IF
           END-IF.
           PERFORM SHOW-MESSAGE.
       REPORT-SCORE.
           MOVE ZERO TO SCORE-N.
           PERFORM VARYING K FROM 50 BY 1 UNTIL K > 64
               MOVE 12 TO SCORE-WEIGHT
               IF K = 55 MOVE 14 TO SCORE-WEIGHT END-IF
               IF K > 55 MOVE 16 TO SCORE-WEIGHT END-IF
               IF O-PROP(K) >= ZERO ADD 2 TO SCORE-N END-IF
               IF O-PLACE(K) = 3 AND O-PROP(K) = ZERO
                   COMPUTE SCORE-N = SCORE-N + SCORE-WEIGHT - 2
               END-IF
           END-PERFORM.
           COMPUTE SCORE-N = SCORE-N + (3 - DEATH-N) * 10.
           IF SCORING-FLAG NOT = 'Y' AND GAVEUP-FLAG NOT = 'Y'
               ADD 4 TO SCORE-N END-IF.
           IF DW-STAGE NOT = ZERO ADD 25 TO SCORE-N END-IF.
           IF CLOSING-FLAG = 'Y' ADD 25 TO SCORE-N END-IF.
           IF CLOSED-FLAG = 'Y'
               MOVE "N" TO EV-13
               IF EV-13 = "N" AND
                   (BONUS-N = ZERO)
                   MOVE "Y" TO EV-13
                   ADD 10 TO SCORE-N
               END-IF
               IF EV-13 = "N" AND
                   (BONUS-N = 135)
                   MOVE "Y" TO EV-13
                   ADD 25 TO SCORE-N
               END-IF
               IF EV-13 = "N" AND
                   (BONUS-N = 134)
                   MOVE "Y" TO EV-13
                   ADD 30 TO SCORE-N
               END-IF
               IF EV-13 = "N" AND
                   (BONUS-N = 133)
                   MOVE "Y" TO EV-13
                   ADD 45 TO SCORE-N
               END-IF
           END-IF.
           IF O-PLACE(16) = 108 ADD 1 TO SCORE-N END-IF.
           ADD 2 TO SCORE-N.
           SUBTRACT HINT-COST FROM SCORE-N.
           MOVE SCORE-N TO SCORE-EDIT.
           DISPLAY 'SCORE: ' SCORE-EDIT ' / 350'.
           DISPLAY 'TURNS: ' TURN-N.
       INIT-DWARVES.
           MOVE ZERO TO DW-STAGE DW-KILLS KNIFE-ROOM.
           MOVE 19 TO DW-LOC(1).
           MOVE 27 TO DW-LOC(2).
           MOVE 33 TO DW-LOC(3).
           MOVE 44 TO DW-LOC(4).
           MOVE 64 TO DW-LOC(5).
           MOVE 114 TO DW-LOC(6).
           PERFORM VARYING DW-N FROM 1 BY 1 UNTIL DW-N > 6
               MOVE ZERO TO DW-OLD(DW-N)
               MOVE 'N' TO DW-SEEN(DW-N)
           END-PERFORM.
       NEXT-RANDOM.
           COMPUTE WORK-N = SEED-N * 17 + 43.
           DIVIDE WORK-N BY 997 GIVING QUOT-N
               REMAINDER SEED-N.
           MOVE SEED-N TO RANDOM-N.
       TEST-SAFE.
           MOVE 'N' TO SAFE-ROOM.
           IF TEST-ROOM >= 1 AND TEST-ROOM <= 140
               DIVIDE ROOM-FLAGS(TEST-ROOM) BY 8
                   GIVING QUOT-N REMAINDER REM-N
               DIVIDE QUOT-N BY 2 GIVING WORK-N
                   REMAINDER REM-N
               IF REM-N = 1 MOVE 'Y' TO SAFE-ROOM END-IF
           END-IF.
       TEST-DARK.
           MOVE 'N' TO DARK-NOW.
           DIVIDE ROOM-FLAGS(LOC-N) BY 2 GIVING QUOT-N
               REMAINDER REM-N.
           IF REM-N = ZERO AND ROOM-FLAGS(LOC-N) NOT = 2
               IF O-PROP(2) NOT = 1 OR
                   (O-PLACE(2) NOT = -1 AND
                    O-PLACE(2) NOT = LOC-N)
                   MOVE 'Y' TO DARK-NOW END-IF
           END-IF.
       BLOCK-RETREAT.
           IF LOC-N NOT = START-LOC
               MOVE START-LOC TO TEST-ROOM PERFORM TEST-SAFE
               IF SAFE-ROOM = 'N' AND
                   ROOM-FLAGS(START-LOC) NOT = 2
                   PERFORM VARYING DW-N FROM 1 BY 1
                       UNTIL DW-N > 5
                       IF DW-SEEN(DW-N) = 'Y' AND
                           DW-OLD(DW-N) = LOC-N
                           MOVE START-LOC TO LOC-N
                           MOVE 2 TO MSG-N PERFORM SHOW-MESSAGE
                       END-IF
                   END-PERFORM
               END-IF
           END-IF.
       DWARF-TURN.
           IF CLOSING-FLAG = 'Y' GO TO DWARF-END END-IF.
           IF KNIFE-ROOM NOT = LOC-N
               MOVE ZERO TO KNIFE-ROOM END-IF.
           MOVE LOC-N TO TEST-ROOM PERFORM TEST-SAFE.
           IF SAFE-ROOM = 'Y' OR ROOM-FLAGS(LOC-N) = 2
               GO TO DWARF-END.
           IF DW-STAGE = ZERO
               IF LOC-N >= 15 MOVE 1 TO DW-STAGE END-IF
               GO TO DWARF-END.
           IF DW-STAGE = 1
               IF LOC-N < 15 GO TO DWARF-END END-IF
               PERFORM NEXT-RANDOM
               DIVIDE RANDOM-N BY 100 GIVING QUOT-N
                   REMAINDER REM-N
               IF REM-N >= 95
                   MOVE 2 TO DW-STAGE
                   PERFORM VARYING DW-N FROM 1 BY 1
                       UNTIL DW-N > 5
                       IF DW-LOC(DW-N) = LOC-N
                           MOVE 18 TO DW-LOC(DW-N) END-IF
                       MOVE DW-LOC(DW-N) TO DW-OLD(DW-N)
                   END-PERFORM
                   MOVE 3 TO MSG-N PERFORM SHOW-MESSAGE
                   MOVE LOC-N TO O-PLACE(28)
               END-IF
               GO TO DWARF-END.
           MOVE ZERO TO DW-COUNT DW-ATTACK DW-HITS.
           PERFORM VARYING DW-N FROM 1 BY 1 UNTIL DW-N > 6
               IF DW-LOC(DW-N) NOT = ZERO
                   PERFORM MOVE-DWARF
                   IF DW-SEEN(DW-N) = 'Y'
                       IF DW-N = 6 PERFORM PIRATE-TURN
                       ELSE PERFORM DWARF-ATTACK END-IF
                   END-IF
               END-IF
           END-PERFORM.
           IF DW-COUNT NOT = ZERO
               IF DW-COUNT = 1 MOVE 4 TO MSG-N
                   PERFORM SHOW-MESSAGE
               ELSE DISPLAY DW-COUNT ' DWARVES IN THE ROOM.'
               END-IF
           END-IF.
           IF DW-ATTACK NOT = ZERO
               IF DW-STAGE = 2 MOVE 3 TO DW-STAGE END-IF
               IF DW-ATTACK = 1
                   MOVE 5 TO MSG-N PERFORM SHOW-MESSAGE
                   COMPUTE MSG-N = 52 + DW-HITS
               ELSE
                   DISPLAY DW-ATTACK ' DWARVES THROW KNIVES.'
                   COMPUTE MSG-N = 6 + DW-HITS
               END-IF
               IF DW-HITS <= 1 PERFORM SHOW-MESSAGE
               ELSE DISPLAY DW-HITS ' KNIVES HIT YOU.' END-IF
               IF DW-HITS NOT = ZERO PERFORM START-DEATH END-IF
           END-IF.
       DWARF-END.
           EXIT.
       MOVE-DWARF.
           MOVE ZERO TO PATH-N PATH-LAST.
           PERFORM VARYING PATH-I FROM 1 BY 1
               UNTIL PATH-I > TCOUNT OR PATH-N >= 19
               IF T-ROOM(PATH-I) = DW-LOC(DW-N)
                   MOVE T-DEST(PATH-I) TO PATH-CAND
                   IF PATH-CAND >= 15 AND PATH-CAND <= 140
                       AND PATH-CAND NOT = DW-OLD(DW-N)
                       AND PATH-CAND NOT = DW-LOC(DW-N)
                       AND PATH-CAND NOT = PATH-LAST
                       AND T-COND(PATH-I) NOT = 100
                       PERFORM ADD-DWARF-PATH
                   END-IF
               END-IF
           END-PERFORM.
           IF PATH-N = ZERO
               MOVE DW-OLD(DW-N) TO PATH-CAND
               IF PATH-CAND = ZERO
                   MOVE DW-LOC(DW-N) TO PATH-CAND END-IF
           ELSE
               PERFORM NEXT-RANDOM
               DIVIDE RANDOM-N BY PATH-N GIVING QUOT-N
                   REMAINDER REM-N
               COMPUTE PATH-PICK = REM-N + 1
               MOVE PATH-ROOM(PATH-PICK) TO PATH-CAND
           END-IF.
           MOVE DW-LOC(DW-N) TO DW-OLD(DW-N).
           MOVE PATH-CAND TO DW-LOC(DW-N).
           IF (DW-SEEN(DW-N) = 'Y' AND LOC-N >= 15)
               OR DW-LOC(DW-N) = LOC-N OR DW-OLD(DW-N) = LOC-N
               MOVE 'Y' TO DW-SEEN(DW-N)
               MOVE LOC-N TO DW-LOC(DW-N)
           ELSE MOVE 'N' TO DW-SEEN(DW-N) END-IF.
       ADD-DWARF-PATH.
           IF ROOM-FLAGS(PATH-CAND) NOT = 2
               MOVE PATH-CAND TO TEST-ROOM PERFORM TEST-SAFE
               IF DW-N NOT = 6 OR SAFE-ROOM = 'N'
                   ADD 1 TO PATH-N
                   MOVE PATH-CAND TO PATH-ROOM(PATH-N)
                       PATH-LAST
               END-IF
           END-IF.
       DWARF-ATTACK.
           ADD 1 TO DW-COUNT.
           IF DW-OLD(DW-N) = DW-LOC(DW-N)
               ADD 1 TO DW-ATTACK
               MOVE LOC-N TO KNIFE-ROOM
               PERFORM NEXT-RANDOM
               COMPUTE WORK-N = 95 * (DW-STAGE - 2)
               IF RANDOM-N < WORK-N ADD 1 TO DW-HITS END-IF
           END-IF.
       AXE-DWARF.
           MOVE ZERO TO DW-PICK.
           IF DW-STAGE >= 2
               PERFORM VARYING DW-N FROM 1 BY 1 UNTIL DW-N > 5
                   OR DW-PICK NOT = ZERO
                   IF DW-LOC(DW-N) = LOC-N
                       MOVE DW-N TO DW-PICK END-IF
               END-PERFORM
           END-IF.
           IF DW-PICK NOT = ZERO
               PERFORM NEXT-RANDOM
               DIVIDE RANDOM-N BY 3 GIVING QUOT-N
                   REMAINDER REM-N
               IF REM-N = ZERO MOVE 48 TO MSG-N
               ELSE
                   MOVE ZERO TO DW-LOC(DW-PICK)
                   MOVE 'N' TO DW-SEEN(DW-PICK)
                   ADD 1 TO DW-KILLS
                   MOVE 47 TO MSG-N
                   IF DW-KILLS = 1 MOVE 149 TO MSG-N END-IF
               END-IF
               MOVE LOC-N TO O-PLACE(28)
               PERFORM SHOW-MESSAGE
           END-IF.
       PIRATE-TURN.
           IF LOC-N NOT = 114 AND O-PROP(55) < ZERO
               MOVE 'N' TO PIRATE-HAS PIRATE-HERE
               MOVE ZERO TO UNFOUND-N
               PERFORM VARYING K FROM 50 BY 1 UNTIL K > 64
                   IF O-PROP(K) < ZERO ADD 1 TO UNFOUND-N
                   END-IF
                   PERFORM PIRATE-EXCEPTION
                   IF PIRATE-EXEMPT = 'N'
                       IF O-PLACE(K) = -1
                           MOVE 'Y' TO PIRATE-HAS END-IF
                       IF O-PLACE(K) = -1 OR O-PLACE(K) = LOC-N
                           MOVE 'Y' TO PIRATE-HERE END-IF
                   END-IF
               END-PERFORM
               MOVE "N" TO EV-14
               IF EV-14 = "N" AND
                   (PIRATE-HAS = 'Y')
                   MOVE "Y" TO EV-14
                       MOVE 128 TO MSG-N PERFORM SHOW-MESSAGE
                       PERFORM PIRATE-HIDE
                       PERFORM VARYING K FROM 50 BY 1 UNTIL K > 64
                           PERFORM PIRATE-EXCEPTION
                           IF PIRATE-EXEMPT = 'N' AND
                               (O-PLACE(K) = -1 OR
                                ((O-PLACE(K) = LOC-N OR
                                  O-FIXED(K) = LOC-N) AND
                                 O-FIXED(K) = ZERO))
                               MOVE 114 TO O-PLACE(K) END-IF
                       END-PERFORM
               END-IF
               IF EV-14 = "N" AND
                   (UNFOUND-N = 1 AND PIRATE-HERE = 'N' AND O-PLACE(55)
                   = ZERO AND O-PROP(2) = 1 AND (O-PLACE(2) = -1 OR
                   O-PLACE(2) = LOC-N))
                   MOVE "Y" TO EV-14
                       MOVE 186 TO MSG-N PERFORM SHOW-MESSAGE
                       PERFORM PIRATE-HIDE
               END-IF
               IF EV-14 = "N"
                   MOVE "Y" TO EV-14
                       IF DW-OLD(6) NOT = DW-LOC(6)
                           PERFORM NEXT-RANDOM
                           DIVIDE RANDOM-N BY 100 GIVING QUOT-N
                               REMAINDER REM-N
                           IF REM-N < 20
                               MOVE 127 TO MSG-N
                               PERFORM SHOW-MESSAGE END-IF
                       END-IF
               END-IF
           END-IF.
       PIRATE-EXCEPTION.
           MOVE 'N' TO PIRATE-EXEMPT.
           IF K = 60 AND (LOC-N = 100 OR LOC-N = 101)
               MOVE 'Y' TO PIRATE-EXEMPT END-IF.
       PIRATE-HIDE.
           IF O-PLACE(36) = ZERO MOVE 114 TO O-PLACE(55) END-IF.
           MOVE 140 TO O-PLACE(36).
           MOVE 114 TO DW-LOC(6) DW-OLD(6).
           MOVE 'N' TO DW-SEEN(6).
       START-DEATH.
           MOVE LOC-N TO DEATH-ROOM.
           MOVE 'N' TO MOVED-FLAG.
           IF CLOSING-FLAG = 'Y'
               ADD 1 TO DEATH-N
               MOVE 131 TO MSG-N PERFORM SHOW-MESSAGE
               MOVE 'Y' TO QUIT-FLAG
           ELSE
               COMPUTE MSG-N = 81 + DEATH-N * 2
               PERFORM SHOW-MESSAGE
               ADD 1 TO DEATH-N
               MOVE 'Y' TO DEATH-QUERY
           END-IF.
       DEATH-ANSWER.
           MOVE "N" TO EV-15
           IF EV-15 = "N" AND
               (WORD-ONE = 'Y' OR WORD-ONE = 'YES')
               MOVE "Y" TO EV-15
                   MOVE SPACE TO DEATH-QUERY
                   COMPUTE MSG-N = 80 + DEATH-N * 2
                   PERFORM SHOW-MESSAGE
                   IF DEATH-N >= 3 MOVE 'Y' TO QUIT-FLAG
                   ELSE PERFORM REINCARNATE END-IF
           END-IF
           IF EV-15 = "N" AND
               (WORD-ONE = 'N' OR WORD-ONE = 'NO')
               MOVE "Y" TO EV-15
                   MOVE SPACE TO DEATH-QUERY
                   MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
                   MOVE 'Y' TO QUIT-FLAG
           END-IF
           IF EV-15 = "N"
               MOVE "Y" TO EV-15
               DISPLAY 'PLEASE ANSWER YES OR NO.'
           END-IF.
       REINCARNATE.
           MOVE ZERO TO O-PLACE(21) O-PLACE(22).
           IF O-PLACE(2) = -1 MOVE ZERO TO O-PROP(2) END-IF.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 99
               IF O-PLACE(K) = -1
                   IF K = 2 MOVE 1 TO O-PLACE(K)
                   ELSE MOVE DEATH-ROOM TO O-PLACE(K) END-IF
               END-IF
           END-PERFORM.
           MOVE 3 TO LOC-N PREV-LOC START-LOC.
           MOVE ZERO TO KNIFE-ROOM.
           MOVE SPACE TO DARK-BEFORE DRAGON-QUERY.
           PERFORM SHOW-ROOM THRU ROOM-END.
       FEED-DWARF.
           PERFORM VARYING DW-N FROM 1 BY 1 UNTIL DW-N > 5
               IF DW-STAGE >= 2 AND DW-LOC(DW-N) = LOC-N
                   AND (O-PLACE(19) = -1 OR O-PLACE(19) = LOC-N)
                   MOVE 103 TO MSG-N
               END-IF
           END-PERFORM.
           IF MSG-N = 103 ADD 1 TO DW-STAGE END-IF.
       CLOSING-TICK.
           MOVE SPACE TO CLOSE-JUST.
           IF CLOSED-FLAG NOT = 'Y'
               IF CLOSING-FLAG = 'Y'
                   SUBTRACT 1 FROM CLOCK-TWO
                   IF CLOCK-TWO = ZERO
                       PERFORM CLOSE-CAVE
                       MOVE 'Y' TO CLOSE-JUST END-IF
               ELSE
                   MOVE ZERO TO UNFOUND-N
                   PERFORM VARYING K FROM 50 BY 1 UNTIL K > 64
                       IF O-PROP(K) < ZERO ADD 1 TO UNFOUND-N
                       END-IF
                   END-PERFORM
                   IF UNFOUND-N = ZERO AND LOC-N >= 15
                       AND LOC-N NOT = 33
                       SUBTRACT 1 FROM CLOCK-ONE
                       IF CLOCK-ONE = ZERO
                           PERFORM BEGIN-CLOSING END-IF
                   END-IF
               END-IF
           END-IF.
       BEGIN-CLOSING.
           MOVE ZERO TO O-PROP(3) O-PROP(12).
           PERFORM VARYING DW-N FROM 1 BY 1 UNTIL DW-N > 6
               MOVE ZERO TO DW-LOC(DW-N) DW-OLD(DW-N)
               MOVE 'N' TO DW-SEEN(DW-N)
           END-PERFORM.
           PERFORM REMOVE-TROLL.
           IF O-PROP(35) NOT = 3 MOVE ZERO TO O-PLACE(35)
               END-IF.
           MOVE ZERO TO O-PROP(64) O-FIXED(64)
               O-PROP(28) O-FIXED(28).
           MOVE -1 TO CLOCK-ONE.
           MOVE 'Y' TO CLOSING-FLAG.
           MOVE 129 TO MSG-N PERFORM SHOW-MESSAGE.
       CLOSING-PANIC.
           MOVE 130 TO MSG-N PERFORM SHOW-MESSAGE.
           IF PANIC-FLAG NOT = 'Y'
               MOVE 15 TO CLOCK-TWO MOVE 'Y' TO PANIC-FLAG
               END-IF.
       CLOSE-CAVE.
           MOVE 115 TO O-PLACE(20) O-PLACE(24) O-PLACE(15)
               O-PLACE(2) O-PLACE(5) O-PLACE(17) O-PLACE(23).
           MOVE -2 TO O-PROP(20).
           MOVE -1 TO O-PROP(24) O-PROP(15) O-PROP(2)
               O-PROP(5) O-PROP(17) O-PROP(23).
           MOVE 116 TO O-PLACE(3) O-PLACE(11) O-PLACE(8)
               O-PLACE(4) O-PLACE(6) O-PLACE(10).
           MOVE -2 TO O-PROP(11) O-PROP(8).
           MOVE -1 TO O-PROP(4) O-PROP(6) O-PROP(10).
           MOVE 116 TO O-FIXED(23).
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 99
               IF O-PLACE(K) = -1 MOVE ZERO TO O-PLACE(K)
               END-IF
           END-PERFORM.
           MOVE 115 TO LOC-N PREV-LOC START-LOC.
           MOVE 'Y' TO CLOSED-FLAG.
           MOVE 132 TO MSG-N PERFORM SHOW-MESSAGE.
           PERFORM SHOW-ROOM THRU ROOM-END.
       REVEAL-CARRIED.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 99
               IF O-PLACE(K) = -1 AND O-PROP(K) < ZERO
                   COMPUTE O-PROP(K) = -1 - O-PROP(K)
               END-IF
           END-PERFORM.
       BLAST-ACTION.
           IF CLOSED-FLAG = 'Y' AND O-PROP(6) >= ZERO
               MOVE 133 TO BONUS-N
               IF LOC-N = 115 MOVE 134 TO BONUS-N END-IF
               IF O-PLACE(6) = LOC-N OR O-PLACE(6) = -1
                   MOVE 135 TO BONUS-N END-IF
               MOVE BONUS-N TO MSG-N PERFORM SHOW-MESSAGE
               MOVE 'Y' TO QUIT-FLAG END-FLAG
           ELSE MOVE 67 TO MSG-N PERFORM SHOW-MESSAGE END-IF.
       WAKE-ACTION.
           IF CLOSED-FLAG = 'Y' AND OBJECT-N = 17
               MOVE 199 TO MSG-N PERFORM SHOW-MESSAGE
               PERFORM DISTURB-REPOSITORY
           ELSE MOVE 110 TO MSG-N PERFORM SHOW-MESSAGE END-IF.
       BREAK-ACTION.
           IF OBJECT-N = 23
               IF CLOSED-FLAG = 'Y'
                   MOVE 197 TO MSG-N PERFORM SHOW-MESSAGE
                   PERFORM DISTURB-REPOSITORY
               ELSE MOVE 148 TO MSG-N PERFORM SHOW-MESSAGE END-IF
           ELSE PERFORM BREAK-VASE END-IF.
       DISTURB-REPOSITORY.
           MOVE 136 TO MSG-N PERFORM SHOW-MESSAGE.
           MOVE 'Y' TO QUIT-FLAG END-FLAG.
       QUIT-ANSWER.
           MOVE "N" TO EV-16
           IF EV-16 = "N" AND
               (WORD-ONE = 'Y' OR WORD-ONE = 'YES')
               MOVE "Y" TO EV-16
                   MOVE SPACE TO QUIT-QUERY
                   MOVE 'Y' TO GAVEUP-FLAG QUIT-FLAG
                   MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-16 = "N" AND
               (WORD-ONE = 'N' OR WORD-ONE = 'NO')
               MOVE "Y" TO EV-16
                   MOVE SPACE TO QUIT-QUERY
                   MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
           END-IF
           IF EV-16 = "N"
               MOVE "Y" TO EV-16
               DISPLAY 'PLEASE ANSWER YES OR NO.'
           END-IF.
       INIT-HINTS.
           PERFORM VARYING HINT-I FROM 1 BY 1 UNTIL HINT-I > 9
               MOVE ZERO TO HINT-TURNS(HINT-I)
                   HINT-THRESH(HINT-I) HINT-PRICE(HINT-I)
                   HINT-OFFER(HINT-I) HINT-MSG(HINT-I)
               MOVE 'N' TO HINT-TAKEN(HINT-I)
           END-PERFORM.
           MOVE 9999 TO HINT-THRESH(2).
           MOVE 10 TO HINT-PRICE(2).
           MOVE 0 TO HINT-OFFER(2).
           MOVE 0 TO HINT-MSG(2).
           MOVE 9999 TO HINT-THRESH(3).
           MOVE 5 TO HINT-PRICE(3).
           MOVE 0 TO HINT-OFFER(3).
           MOVE 0 TO HINT-MSG(3).
           MOVE 4 TO HINT-THRESH(4).
           MOVE 2 TO HINT-PRICE(4).
           MOVE 62 TO HINT-OFFER(4).
           MOVE 63 TO HINT-MSG(4).
           MOVE 5 TO HINT-THRESH(5).
           MOVE 2 TO HINT-PRICE(5).
           MOVE 18 TO HINT-OFFER(5).
           MOVE 19 TO HINT-MSG(5).
           MOVE 8 TO HINT-THRESH(6).
           MOVE 2 TO HINT-PRICE(6).
           MOVE 20 TO HINT-OFFER(6).
           MOVE 21 TO HINT-MSG(6).
           MOVE 75 TO HINT-THRESH(7).
           MOVE 4 TO HINT-PRICE(7).
           MOVE 176 TO HINT-OFFER(7).
           MOVE 177 TO HINT-MSG(7).
           MOVE 25 TO HINT-THRESH(8).
           MOVE 5 TO HINT-PRICE(8).
           MOVE 178 TO HINT-OFFER(8).
           MOVE 179 TO HINT-MSG(8).
           MOVE 20 TO HINT-THRESH(9).
           MOVE 3 TO HINT-PRICE(9).
           MOVE 180 TO HINT-OFFER(9).
           MOVE 181 TO HINT-MSG(9).
       CHECK-HINTS.
           IF CLOSED-FLAG NOT = 'Y'
               PERFORM VARYING HINT-I FROM 4 BY 1
                   UNTIL HINT-I > 9 OR HINT-QUERY NOT = ZERO
                   IF HINT-TAKEN(HINT-I) NOT = 'Y'
                       PERFORM HINT-ROOM
                       IF HINT-TURNS(HINT-I) >= HINT-THRESH(HINT-I)
                           PERFORM HINT-ELIGIBLE
                           IF HINT-OK = 'Y'
                               MOVE HINT-I TO HINT-N
                               MOVE 1 TO HINT-QUERY
                               MOVE HINT-OFFER(HINT-I) TO MSG-N
                               PERFORM SHOW-MESSAGE
                           END-IF
                           IF HINT-I NOT = 5 OR HINT-OK = 'Y'
                               MOVE ZERO TO HINT-TURNS(HINT-I)
                           END-IF
                       END-IF
                   END-IF
               END-PERFORM
           END-IF.
       HINT-ROOM.
           MOVE 1 TO HINT-POWER.
           PERFORM HINT-I TIMES
               MULTIPLY 2 BY HINT-POWER
           END-PERFORM.
           DIVIDE ROOM-FLAGS(LOC-N) BY HINT-POWER
               GIVING QUOT-N REMAINDER REM-N.
           DIVIDE QUOT-N BY 2 GIVING WORK-N REMAINDER REM-N.
           IF REM-N = 1
               ADD 1 TO HINT-TURNS(HINT-I)
           ELSE MOVE ZERO TO HINT-TURNS(HINT-I) END-IF.
       HINT-ELIGIBLE.
           MOVE 'N' TO HINT-OK.
           MOVE "N" TO EV-17
           IF EV-17 = "N" AND
               (HINT-I = 4)
               MOVE "Y" TO EV-17
                   IF O-PROP(3) = ZERO AND
                       O-PLACE(1) NOT = -1 AND
                       O-PLACE(1) NOT = LOC-N
                       MOVE 'Y' TO HINT-OK END-IF
           END-IF
           IF EV-17 = "N" AND
               (HINT-I = 5)
               MOVE "Y" TO EV-17
                   IF (O-PLACE(8) = LOC-N OR O-PLACE(8) = -1)
                       AND O-PLACE(5) = -1 AND OBJECT-N = 8
                       MOVE 'Y' TO HINT-OK END-IF
           END-IF
           IF EV-17 = "N" AND
               (HINT-I = 6)
               MOVE "Y" TO EV-17
                   IF O-PLACE(11) = LOC-N AND
                       O-PLACE(8) NOT = -1 AND
                       O-PLACE(8) NOT = LOC-N
                       MOVE 'Y' TO HINT-OK END-IF
           END-IF
           IF EV-17 = "N" AND
               (HINT-I = 7)
               MOVE "Y" TO EV-17
                   PERFORM COUNT-HOLD
                   IF HOLD-N > 1 MOVE 'Y' TO HINT-OK END-IF
           END-IF
           IF EV-17 = "N" AND
               (HINT-I = 8)
               MOVE "Y" TO EV-17
                   IF O-PROP(59) NOT = -1 AND O-PROP(60) = -1
                       MOVE 'Y' TO HINT-OK END-IF
           END-IF
           IF EV-17 = "N" AND
               (HINT-I = 9)
               MOVE "Y" TO EV-17
               MOVE 'Y' TO HINT-OK
           END-IF.
       HINT-ANSWER.
           IF WORD-ONE = 'Y' OR WORD-ONE = 'YES'
               MOVE "N" TO EV-18
               IF EV-18 = "N" AND
                   (HINT-QUERY = 1)
                   MOVE "Y" TO EV-18
                       MOVE HINT-PRICE(HINT-N) TO HINT-EDIT
                       DISPLAY 'THIS HINT COSTS ' HINT-EDIT
                           ' POINTS.'
                       MOVE 175 TO MSG-N PERFORM SHOW-MESSAGE
                       MOVE 2 TO HINT-QUERY
               END-IF
               IF EV-18 = "N" AND
                   (HINT-QUERY = 2)
                   MOVE "Y" TO EV-18
                       MOVE 'Y' TO HINT-TAKEN(HINT-N)
                       ADD HINT-PRICE(HINT-N) TO HINT-COST
                       IF HINT-N = 2 MOVE 193 TO MSG-N
                       ELSE MOVE HINT-MSG(HINT-N) TO MSG-N END-IF
                       PERFORM SHOW-MESSAGE
                       MOVE ZERO TO HINT-QUERY
               END-IF
               IF EV-18 = "N" AND
                   (HINT-QUERY = 3)
                   MOVE "Y" TO EV-18
                       MOVE 'Y' TO HINT-TAKEN(3)
                       ADD HINT-PRICE(3) TO HINT-COST
                       MOVE 1000 TO LAMP-LEFT
                       MOVE 1 TO MSG-N PERFORM SHOW-MESSAGE
                       MOVE ZERO TO HINT-QUERY
                       PERFORM SHOW-ROOM THRU ROOM-END
               END-IF
           ELSE
               IF WORD-ONE = 'N' OR WORD-ONE = 'NO'
                   IF HINT-QUERY = 3
                       PERFORM SHOW-ROOM THRU ROOM-END
                   ELSE MOVE 54 TO MSG-N PERFORM SHOW-MESSAGE
                   END-IF
                   MOVE ZERO TO HINT-QUERY
               ELSE DISPLAY 'PLEASE ANSWER YES OR NO.' END-IF
           END-IF.
       REPORT-RANK.
           MOVE ZERO TO RANK-LIMIT.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > RANK-COUNT
               IF RANK-LIMIT = ZERO AND SCORE-N <= RANK-KEY(J)
                   MOVE RANK-KEY(J) TO RANK-LIMIT END-IF
               IF RANK-KEY(J) = RANK-LIMIT
                   DISPLAY RANK-TEXT(J) END-IF
           END-PERFORM.
