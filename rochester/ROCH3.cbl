       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROCH3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-ROCH3D
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
           SELECT SAVE-FILE ASSIGN TO DATABASE-RCHSAVE
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SAVE-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD SCREEN-FILE.
       01 SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF ROCH3D.
       FD SAVE-FILE.
       01 SAVE-ROW.
          02 SAVE-MAGIC PIC X(8).
          02 SAVE-IMAGE PIC X(90).
          02 SAVE-CHECK PIC 9(6).
          02 FILLER PIC X(24).
       WORKING-STORAGE SECTION.
       01 SCREEN-STATUS PIC XX.
       01 SAVE-STATUS PIC XX.
       01 WRITE-STATUS PIC XX.
       01 QUIT-FLAG PIC X.
       01 ROOM-TABLE.
          02 ROOM-ENTRY OCCURS 30.
             03 ROOM-NAME PIC X(24).
             03 ROOM-DESC PIC X(76).
       01 EXIT-TABLE.
          02 EXIT-ENTRY OCCURS 120.
             03 EXIT-DEST PIC 99.
             03 EXIT-GATE PIC 99.
       01 OBJECT-TABLE.
          02 OBJECT-ENTRY OCCURS 30.
             03 OBJ-NAME PIC X(24).
             03 OBJ-DESC PIC X(76).
             03 OBJ-START PIC 99.
       01 RULE-TABLE.
          02 RULE-ENTRY OCCURS 20.
             03 RULE-CMD PIC X(40).
             03 RULE-ROOM PIC 99.
             03 RULE-ITEM1 PIC 99.
             03 RULE-ITEM2 PIC 99.
             03 RULE-FLAG1 PIC 99.
             03 RULE-FLAG2 PIC 99.
             03 RULE-USE PIC 99.
             03 RULE-POINTS PIC 99.
             03 RULE-OK PIC X(76).
             03 RULE-NO PIC X(76).
       01 ALIAS-TABLE.
          02 ALIAS-ENTRY OCCURS 59.
             03 ALIAS-FROM PIC X(40).
             03 ALIAS-TO PIC X(40).
       01 GAME-STATE.
          02 CUR-ROOM PIC 99.
          02 OBJECT-STATE.
             03 OBJ-POS PIC 99 OCCURS 30.
          02 FLAG-STATE.
             03 DONE-FLAG PIC X OCCURS 20.
          02 SCORE-NO PIC 999.
          02 TURN-NO PIC 9(5).
       01 OLD-STATE PIC X(90).
       01 BEST-STATE PIC X(90).
       01 FOUND-SAVE PIC X.
       01 VALID-STATE PIC X.
       01 CHECK-NO PIC 9(6).
       01 SCORE-CHECK PIC 999.
       01 CARRY-COUNT PIC 99.
       01 COMMAND-IN PIC X(60).
       01 MATCH-CMD PIC X(60).
       01 ACTION-KIND PIC X.
       01 DIR-NO PIC 9.
       01 DIR-LIST PIC X(4) VALUE 'NSEW'.
       01 DIR-TABLE REDEFINES DIR-LIST.
          02 DIR-LETTER PIC X OCCURS 4.
       01 I PIC 999.
       01 J PIC 999.
       01 K PIC 999.
       01 OBJ-NO PIC 99.
       01 RULE-ID PIC 99.
       01 EX-NO PIC 999.
       01 DEST-NO PIC 99.
       01 GATE-NO PIC 99.
       01 ITEM-NO PIC 99.
       01 FLAG-NO PIC 99.
       01 PASS-FLAG PIC X.
       01 OUTPUT-LINE PIC X(76).
       01 HISTORY-TABLE.
          02 HIST-LINE PIC X(76) OCCURS 100.
       01 HISTORY-COUNT PIC 999.
       01 PAGE-BACK PIC 9.
       01 FIRST-LINE PIC S999.
       01 SCREEN-INDEX PIC 999.
       01 DISPLAY-TABLE.
          02 DISP-LINE PIC X(76) OCCURS 20.
       01 MODE-CODE PIC X VALUE 'G'.
       01 NEXT-TASK PIC 99.
       01 HINT-TASK PIC 99 VALUE 0.
       01 HINT-LEVEL PIC 9 VALUE 0.
       01 GUIDE-INDEX PIC 99.
       01 GUIDE-ORDER PIC X(32)
           VALUE '04050106020307080910111213141520'.
       01 GUIDE-TABLE REDEFINES GUIDE-ORDER.
          02 GUIDE-ID PIC 99 OCCURS 16.
       01 GOAL-TABLE.
          02 GOAL-TEXT PIC X(76) OCCURS 20.
       01 MAP-TABLE.
          02 MAP-NAME PIC X(7) OCCURS 30.
       01 VISITED-TABLE.
          02 VISITED PIC X OCCURS 30.
       01 MAP-ROW.
          02 MAP-CELL OCCURS 6.
             03 MAP-MARK PIC X.
             03 MAP-ID PIC 99.
             03 MAP-LABEL PIC X(7).
             03 MAP-LINK PIC XX.
       01 MAP-R PIC 9.
       01 MAP-C PIC 9.
       01 MAP-N PIC 99.
       01 TASK-ID PIC 99.
       01 TASK-MARK PIC X(5).
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           PERFORM WORLD-INIT
           PERFORM NEW-GAME
           MOVE 'N' TO QUIT-FLAG
           OPEN I-O SCREEN-FILE
           IF SCREEN-STATUS NOT = '00'
               DISPLAY 'ROCHESTER DISPLAY ERROR ' SCREEN-STATUS
               STOP RUN
           END-IF
           MOVE 'Rochester, June 1988. Tomorrow is the launch demo.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'The night shift has left you a silent B10 to repair.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'First find tools in the workshop and a band in parts.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'Guided mode is on. MAP, TASKS and HINT can help.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM LOOK-ROOM
           PERFORM SCREEN-TURN UNTIL QUIT-FLAG = 'Y'
           CLOSE SCREEN-FILE
           STOP RUN.
       WORLD-INIT.
      * WORLD-TABLES
           MOVE 'Find the key to the tape archive.'
               TO GOAL-TEXT(1)
           MOVE 'Diagnose the I/O hardware.'
               TO GOAL-TEXT(2)
           MOVE 'Fit the missing I/O daughter card.'
               TO GOAL-TEXT(3)
           MOVE 'Get the cartridge drive turning again.'
               TO GOAL-TEXT(4)
           MOVE 'Check that the drive can read a cartridge.'
               TO GOAL-TEXT(5)
           MOVE 'Prepare the damaged system tape.'
               TO GOAL-TEXT(6)
           MOVE 'Verify the load-source disk setup.'
               TO GOAL-TEXT(7)
           MOVE 'Connect the operator console.'
               TO GOAL-TEXT(8)
           MOVE 'Load the machine internal code.'
               TO GOAL-TEXT(9)
           MOVE 'Load the recovered operating system tape.'
               TO GOAL-TEXT(10)
           MOVE 'Bring OS/400 to the sign-on screen.'
               TO GOAL-TEXT(11)
           MOVE 'Make the compiler available.'
               TO GOAL-TEXT(12)
           MOVE 'Build the inventory application.'
               TO GOAL-TEXT(13)
           MOVE 'Get the printer ready.'
               TO GOAL-TEXT(14)
           MOVE 'Run the application and print the report.'
               TO GOAL-TEXT(15)
           MOVE 'Prepare a spare system backup.'
               TO GOAL-TEXT(16)
           MOVE 'Leave useful engineering repair notes.'
               TO GOAL-TEXT(17)
           MOVE 'Complete the acceptance checks.'
               TO GOAL-TEXT(18)
           MOVE 'Prepare the historical computer exhibit.'
               TO GOAL-TEXT(19)
           MOVE 'Present the system in the auditorium.'
               TO GOAL-TEXT(20)
           MOVE 'LOBBY' TO MAP-NAME(1)
           MOVE 'GUARD' TO MAP-NAME(2)
           MOVE 'MAIL' TO MAP-NAME(3)
           MOVE 'OFFICE' TO MAP-NAME(4)
           MOVE 'DOCS' TO MAP-NAME(5)
           MOVE 'CONF' TO MAP-NAME(6)
           MOVE 'RECV' TO MAP-NAME(7)
           MOVE 'PARTS' TO MAP-NAME(8)
           MOVE 'SHOP' TO MAP-NAME(9)
           MOVE 'B10' TO MAP-NAME(10)
           MOVE 'DIAG' TO MAP-NAME(11)
           MOVE 'HWLAB' TO MAP-NAME(12)
           MOVE 'MEDIA' TO MAP-NAME(13)
           MOVE 'ARCHIVE' TO MAP-NAME(14)
           MOVE 'DISK' TO MAP-NAME(15)
           MOVE 'CONSOLE' TO MAP-NAME(16)
           MOVE 'SWLIB' TO MAP-NAME(17)
           MOVE 'BUILD' TO MAP-NAME(18)
           MOVE 'S/36' TO MAP-NAME(19)
           MOVE 'S/38' TO MAP-NAME(20)
           MOVE 'NET' TO MAP-NAME(21)
           MOVE 'PRINT' TO MAP-NAME(22)
           MOVE 'STAGING' TO MAP-NAME(23)
           MOVE 'TRAIN' TO MAP-NAME(24)
           MOVE 'BREAK' TO MAP-NAME(25)
           MOVE 'SERVICE' TO MAP-NAME(26)
           MOVE 'QUALITY' TO MAP-NAME(27)
           MOVE 'STORE' TO MAP-NAME(28)
           MOVE 'MANAGER' TO MAP-NAME(29)
           MOVE 'AUDIT' TO MAP-NAME(30)
           CONTINUE.
       NEW-GAME.
           MOVE 10 TO CUR-ROOM
           MOVE 0 TO SCORE-NO TURN-NO HISTORY-COUNT PAGE-BACK
           PERFORM RESET-GUIDANCE
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               MOVE OBJ-START(I) TO OBJ-POS(I)
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               MOVE 'N' TO DONE-FLAG(I)
           END-PERFORM.
       SAY-LINE.
           IF HISTORY-COUNT = 100
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 99
                   COMPUTE K = J + 1
                   MOVE HIST-LINE(K) TO HIST-LINE(J)
               END-PERFORM
               MOVE 99 TO HISTORY-COUNT
           END-IF
           ADD 1 TO HISTORY-COUNT
           MOVE OUTPUT-LINE TO HIST-LINE(HISTORY-COUNT).
       SCREEN-TURN.
           COMPUTE FIRST-LINE = HISTORY-COUNT - 19 -
               PAGE-BACK * 20
           IF FIRST-LINE < 1 MOVE 1 TO FIRST-LINE END-IF
           PERFORM VARYING SCREEN-INDEX FROM 1 BY 1
               UNTIL SCREEN-INDEX > 20
               COMPUTE K = FIRST-LINE + SCREEN-INDEX - 1
               MOVE SPACE TO DISP-LINE(SCREEN-INDEX)
               IF K <= HISTORY-COUNT
                   MOVE HIST-LINE(K) TO DISP-LINE(SCREEN-INDEX)
               END-IF
           END-PERFORM
           MOVE DISP-LINE(1) TO L01 OF GAME-O
           MOVE DISP-LINE(2) TO L02 OF GAME-O
           MOVE DISP-LINE(3) TO L03 OF GAME-O
           MOVE DISP-LINE(4) TO L04 OF GAME-O
           MOVE DISP-LINE(5) TO L05 OF GAME-O
           MOVE DISP-LINE(6) TO L06 OF GAME-O
           MOVE DISP-LINE(7) TO L07 OF GAME-O
           MOVE DISP-LINE(8) TO L08 OF GAME-O
           MOVE DISP-LINE(9) TO L09 OF GAME-O
           MOVE DISP-LINE(10) TO L10 OF GAME-O
           MOVE DISP-LINE(11) TO L11 OF GAME-O
           MOVE DISP-LINE(12) TO L12 OF GAME-O
           MOVE DISP-LINE(13) TO L13 OF GAME-O
           MOVE DISP-LINE(14) TO L14 OF GAME-O
           MOVE DISP-LINE(15) TO L15 OF GAME-O
           MOVE DISP-LINE(16) TO L16 OF GAME-O
           MOVE DISP-LINE(17) TO L17 OF GAME-O
           MOVE DISP-LINE(18) TO L18 OF GAME-O
           MOVE DISP-LINE(19) TO L19 OF GAME-O
           MOVE DISP-LINE(20) TO L20 OF GAME-O
           MOVE SPACE TO CMD OF GAME-O STATTXT OF GAME-O
           STRING 'Score ' DELIMITED BY SIZE
               SCORE-NO DELIMITED BY SIZE
               '/100  Turns ' DELIMITED BY SIZE
               TURN-NO DELIMITED BY SIZE
               '  Room ' DELIMITED BY SIZE
               ROOM-NAME(CUR-ROOM) DELIMITED BY SIZE
               INTO STATTXT OF GAME-O
           END-STRING
           WRITE SCREEN-RECORD FORMAT IS 'GAME'
           IF SCREEN-STATUS NOT = '00'
               MOVE 'Y' TO QUIT-FLAG
           ELSE
               READ SCREEN-FILE FORMAT IS 'GAME'
               IF SCREEN-STATUS NOT = '00'
                   MOVE 'Y' TO QUIT-FLAG
               ELSE
                   PERFORM HANDLE-INPUT THRU INPUT-END
               END-IF
           END-IF.
       HANDLE-INPUT.
           IF IN03 OF GAME-I = B"1"
               MOVE 'Y' TO QUIT-FLAG
               GO TO INPUT-END
           END-IF
           IF IN07 OF GAME-I = B"1"
               COMPUTE K = (PAGE-BACK + 1) * 20
               IF HISTORY-COUNT > K ADD 1 TO PAGE-BACK END-IF
               GO TO INPUT-END
           END-IF
           IF IN08 OF GAME-I = B"1"
               IF PAGE-BACK > 0 SUBTRACT 1 FROM PAGE-BACK END-IF
               GO TO INPUT-END
           END-IF
           MOVE CMD OF GAME-I TO COMMAND-IN
           IF COMMAND-IN = SPACE GO TO INPUT-END END-IF
           MOVE 0 TO PAGE-BACK
           MOVE SPACE TO OUTPUT-LINE
           STRING '> ' DELIMITED BY SIZE
               COMMAND-IN DELIMITED BY SIZE INTO OUTPUT-LINE
           END-STRING
           PERFORM SAY-LINE
           PERFORM NORMALIZE-CMD
           PERFORM PLAY-COMMAND THRU COMMAND-END.
       INPUT-END.
           EXIT.
       NORMALIZE-CMD.
           IF COMMAND-IN = 'NORTH' MOVE 'N' TO COMMAND-IN END-IF
           IF COMMAND-IN = 'SOUTH' MOVE 'S' TO COMMAND-IN END-IF
           IF COMMAND-IN = 'EAST' MOVE 'E' TO COMMAND-IN END-IF
           IF COMMAND-IN = 'WEST' MOVE 'W' TO COMMAND-IN END-IF
           IF COMMAND-IN = 'I'
               MOVE 'INVENTORY' TO COMMAND-IN
           END-IF
           IF COMMAND-IN = 'L' MOVE 'LOOK' TO COMMAND-IN END-IF
           IF COMMAND-IN = 'Q' MOVE 'QUIT' TO COMMAND-IN END-IF
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 59
               IF COMMAND-IN = ALIAS-FROM(I)
                   MOVE ALIAS-TO(I) TO COMMAND-IN
               END-IF
           END-PERFORM.
       PLAY-COMMAND.
           IF COMMAND-IN = 'QUIT'
               MOVE 'Y' TO QUIT-FLAG GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'LOOK'
               PERFORM LOOK-ROOM GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'INVENTORY'
               PERFORM INVENTORY-LIST GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'HELP'
               PERFORM HELP-TEXT GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'HINT' OR 'HINT 2' OR 'HINT 3'
               PERFORM HINT-TEXT THRU HINT-END
               GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'TASKS'
               PERFORM TASK-LIST GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'BONUS'
               PERFORM BONUS-LIST GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'MAP'
               PERFORM SHOW-MAP GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'TALK'
               PERFORM TALK-TEXT GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'EXAMINE B10'
               PERFORM B10-TEXT GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'MODE GUIDED'
               MOVE 'G' TO MODE-CODE
               MOVE 'Guided mode. HINT offers three levels.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'MODE STANDARD'
               MOVE 'S' TO MODE-CODE
               MOVE 'Standard mode. Hints on request only.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'MODE EXPERT'
               MOVE 'E' TO MODE-CODE
               MOVE 'Expert mode. Switch to guided for hints.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'SCORE'
               PERFORM SCORE-TEXT GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'SAVE'
               PERFORM SAVE-GAME THRU SAVE-END GO TO COMMAND-END
           END-IF
           IF COMMAND-IN = 'RESTORE'
               PERFORM RESTORE-GAME THRU RESTORE-END
               GO TO COMMAND-END
           END-IF
           IF DONE-FLAG(20) = 'Y'
               MOVE 'The demo is over. RESTORE or QUIT.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE GO TO COMMAND-END
           END-IF
           IF TURN-NO < 99999 ADD 1 TO TURN-NO END-IF
           MOVE 0 TO DIR-NO
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               IF COMMAND-IN = DIR-LETTER(I)
                   MOVE I TO DIR-NO
               END-IF
           END-PERFORM
           IF DIR-NO > 0
               PERFORM MOVE-ROOM THRU MOVE-END
               GO TO COMMAND-END
           END-IF
           PERFORM FIND-OBJECT
           IF OBJ-NO > 0
               PERFORM OBJECT-ACTION THRU OBJECT-END
               GO TO COMMAND-END
           END-IF
           MOVE 0 TO RULE-ID
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               IF COMMAND-IN = RULE-CMD(I)
                   MOVE I TO RULE-ID
               END-IF
           END-PERFORM
           IF RULE-ID > 0
               PERFORM APPLY-RULE THRU RULE-END
           ELSE
               MOVE 'I do not understand. Try HELP or HINT.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
           END-IF.
       COMMAND-END.
           EXIT.
       LOOK-ROOM.
           MOVE 'Y' TO VISITED(CUR-ROOM)
           MOVE ROOM-NAME(CUR-ROOM) TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE ROOM-DESC(CUR-ROOM) TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               COMPUTE EX-NO = (CUR-ROOM - 1) * 4 + I
               MOVE EXIT-DEST(EX-NO) TO DEST-NO
               MOVE EXIT-GATE(EX-NO) TO GATE-NO
               IF DEST-NO > 0
                   MOVE SPACE TO OUTPUT-LINE
                   STRING DIR-LETTER(I) DELIMITED BY SIZE
                       ': ' DELIMITED BY SIZE
                       ROOM-NAME(DEST-NO) DELIMITED BY SIZE
                       INTO OUTPUT-LINE
                   END-STRING
                   IF GATE-NO > 0
                       IF DONE-FLAG(GATE-NO) NOT = 'Y'
                           MOVE SPACE TO OUTPUT-LINE
                           STRING DIR-LETTER(I) DELIMITED BY SIZE
                               ': locked archive door'
                               DELIMITED BY SIZE INTO OUTPUT-LINE
                           END-STRING
                       END-IF
                   END-IF
                   PERFORM SAY-LINE
               END-IF
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               IF OBJ-POS(I) = CUR-ROOM
                   MOVE SPACE TO OUTPUT-LINE
                   STRING 'You see: ' DELIMITED BY SIZE
                       OBJ-NAME(I) DELIMITED BY SIZE
                       INTO OUTPUT-LINE
                   END-STRING
                   PERFORM SAY-LINE
               END-IF
           END-PERFORM
           IF MODE-CODE = 'G' PERFORM SHOW-GOAL END-IF.
       MOVE-ROOM.
           COMPUTE EX-NO = (CUR-ROOM - 1) * 4 + DIR-NO
           MOVE EXIT-DEST(EX-NO) TO DEST-NO
           MOVE EXIT-GATE(EX-NO) TO GATE-NO
           IF DEST-NO = 0
               MOVE 'There is no exit that way.' TO OUTPUT-LINE
               PERFORM SAY-LINE GO TO MOVE-END
           END-IF
           IF GATE-NO > 0
               IF DONE-FLAG(GATE-NO) NOT = 'Y'
                   MOVE 'The archive door is locked.' TO OUTPUT-LINE
                   PERFORM SAY-LINE GO TO MOVE-END
               END-IF
           END-IF
           MOVE DEST-NO TO CUR-ROOM
           PERFORM LOOK-ROOM.
       MOVE-END.
           EXIT.
       FIND-OBJECT.
           MOVE 0 TO OBJ-NO
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               MOVE SPACE TO MATCH-CMD
               STRING 'TAKE ' DELIMITED BY SIZE
                   OBJ-NAME(I) DELIMITED BY SIZE INTO MATCH-CMD
               END-STRING
               IF COMMAND-IN = MATCH-CMD
                   MOVE I TO OBJ-NO MOVE 'T' TO ACTION-KIND
               END-IF
               MOVE SPACE TO MATCH-CMD
               STRING 'GET ' DELIMITED BY SIZE
                   OBJ-NAME(I) DELIMITED BY SIZE INTO MATCH-CMD
               END-STRING
               IF COMMAND-IN = MATCH-CMD
                   MOVE I TO OBJ-NO MOVE 'T' TO ACTION-KIND
               END-IF
               MOVE SPACE TO MATCH-CMD
               STRING 'DROP ' DELIMITED BY SIZE
                   OBJ-NAME(I) DELIMITED BY SIZE INTO MATCH-CMD
               END-STRING
               IF COMMAND-IN = MATCH-CMD
                   MOVE I TO OBJ-NO MOVE 'D' TO ACTION-KIND
               END-IF
               MOVE SPACE TO MATCH-CMD
               STRING 'EXAMINE ' DELIMITED BY SIZE
                   OBJ-NAME(I) DELIMITED BY SIZE INTO MATCH-CMD
               END-STRING
               IF COMMAND-IN = MATCH-CMD
                   MOVE I TO OBJ-NO MOVE 'E' TO ACTION-KIND
               END-IF
               MOVE SPACE TO MATCH-CMD
               STRING 'READ ' DELIMITED BY SIZE
                   OBJ-NAME(I) DELIMITED BY SIZE INTO MATCH-CMD
               END-STRING
               IF COMMAND-IN = MATCH-CMD
                   MOVE I TO OBJ-NO MOVE 'E' TO ACTION-KIND
               END-IF
           END-PERFORM.
       OBJECT-ACTION.
           IF ACTION-KIND = 'E'
               IF OBJ-POS(OBJ-NO) = 0 OR
                   OBJ-POS(OBJ-NO) = CUR-ROOM
                   MOVE OBJ-DESC(OBJ-NO) TO OUTPUT-LINE
               ELSE
                   MOVE 'You cannot see that object.' TO OUTPUT-LINE
               END-IF
               GO TO OBJECT-MSG
           END-IF
           IF ACTION-KIND = 'D'
               IF OBJ-POS(OBJ-NO) = 0
                   MOVE CUR-ROOM TO OBJ-POS(OBJ-NO)
                   MOVE 'Dropped.' TO OUTPUT-LINE
               ELSE
                   MOVE 'You are not carrying it.' TO OUTPUT-LINE
               END-IF
               GO TO OBJECT-MSG
           END-IF
           IF OBJ-POS(OBJ-NO) = 0
               MOVE 'You already have it.' TO OUTPUT-LINE
               GO TO OBJECT-MSG
           END-IF
           IF OBJ-POS(OBJ-NO) NOT = CUR-ROOM
               MOVE 'You cannot see that object.' TO OUTPUT-LINE
               GO TO OBJECT-MSG
           END-IF
           PERFORM COUNT-CARRIED
           IF CARRY-COUNT >= 12
               MOVE 'Your hands are full. Drop something.'
                   TO OUTPUT-LINE
           ELSE
               MOVE 0 TO OBJ-POS(OBJ-NO)
               MOVE 'Taken.' TO OUTPUT-LINE
           END-IF.
       OBJECT-MSG.
           PERFORM SAY-LINE.
       OBJECT-END.
           EXIT.
       COUNT-CARRIED.
           MOVE 0 TO CARRY-COUNT
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               IF OBJ-POS(I) = 0 ADD 1 TO CARRY-COUNT END-IF
           END-PERFORM.
       INVENTORY-LIST.
           MOVE 'You are carrying:' TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               IF OBJ-POS(I) = 0
                   MOVE OBJ-NAME(I) TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
           END-PERFORM
           PERFORM COUNT-CARRIED
           IF CARRY-COUNT = 0
               MOVE 'Nothing.' TO OUTPUT-LINE
               PERFORM SAY-LINE
           END-IF.
       APPLY-RULE.
           IF RULE-ROOM(RULE-ID) NOT = CUR-ROOM
               MOVE 'You cannot do that at this location.'
                   TO OUTPUT-LINE
               GO TO RULE-MSG
           END-IF
           IF DONE-FLAG(RULE-ID) = 'Y'
               MOVE 'That task is already complete.' TO OUTPUT-LINE
               GO TO RULE-MSG
           END-IF
           MOVE 'Y' TO PASS-FLAG
           MOVE RULE-ITEM1(RULE-ID) TO ITEM-NO
           PERFORM REQUIRE-ITEM
           MOVE RULE-ITEM2(RULE-ID) TO ITEM-NO
           PERFORM REQUIRE-ITEM
           MOVE RULE-FLAG1(RULE-ID) TO FLAG-NO
           PERFORM REQUIRE-FLAG
           MOVE RULE-FLAG2(RULE-ID) TO FLAG-NO
           PERFORM REQUIRE-FLAG
           IF PASS-FLAG NOT = 'Y'
               MOVE RULE-NO(RULE-ID) TO OUTPUT-LINE
               GO TO RULE-MSG
           END-IF
           MOVE 'Y' TO DONE-FLAG(RULE-ID)
           ADD RULE-POINTS(RULE-ID) TO SCORE-NO
           MOVE RULE-USE(RULE-ID) TO ITEM-NO
           IF ITEM-NO > 0 MOVE 99 TO OBJ-POS(ITEM-NO) END-IF
           MOVE RULE-OK(RULE-ID) TO OUTPUT-LINE
           MOVE 0 TO HINT-TASK HINT-LEVEL.
       RULE-MSG.
           PERFORM SAY-LINE
           IF DONE-FLAG(20) = 'Y'
               PERFORM SCORE-TEXT
               IF SCORE-NO = 100
                   MOVE 'Perfect launch! Engineering excellence.'
                       TO OUTPUT-LINE
               ELSE
                   MOVE 'Successful launch. Some optional tasks remain.'
                       TO OUTPUT-LINE
               END-IF
               PERFORM SAY-LINE
           ELSE
               IF MODE-CODE = 'G' PERFORM SHOW-GOAL END-IF
           END-IF.
       RULE-END.
           EXIT.
       REQUIRE-ITEM.
           IF ITEM-NO > 0
               IF OBJ-POS(ITEM-NO) NOT = 0
                   MOVE 'N' TO PASS-FLAG
               END-IF
           END-IF.
       REQUIRE-FLAG.
           IF FLAG-NO > 0
               IF DONE-FLAG(FLAG-NO) NOT = 'Y'
                   MOVE 'N' TO PASS-FLAG
               END-IF
           END-IF.
       HELP-TEXT.
           MOVE 'N S E W, LOOK, INVENTORY, TAKE or DROP name.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'READ or EXAMINE name, TALK, MAP, TASKS, BONUS.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'HINT: clue; HINT again: location; again: command.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'GUIDED, STANDARD or EXPERT changes difficulty.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           MOVE 'SCORE, SAVE, RESTORE. F7/F8 review text. F3 exits.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE.
       RESET-GUIDANCE.
           MOVE 0 TO HINT-LEVEL HINT-TASK
           PERFORM VARYING GUIDE-INDEX FROM 1 BY 1
               UNTIL GUIDE-INDEX > 30
               MOVE 'N' TO VISITED(GUIDE-INDEX)
           END-PERFORM.
       SELECT-GOAL.
           MOVE 0 TO NEXT-TASK
           PERFORM VARYING GUIDE-INDEX FROM 1 BY 1
               UNTIL GUIDE-INDEX > 16
               MOVE GUIDE-ID(GUIDE-INDEX) TO TASK-ID
               IF NEXT-TASK = 0 AND DONE-FLAG(TASK-ID) = 'N'
                   MOVE TASK-ID TO NEXT-TASK
               END-IF
           END-PERFORM.
       SHOW-GOAL.
           PERFORM SELECT-GOAL
           IF NEXT-TASK > 0
               MOVE SPACE TO OUTPUT-LINE
               STRING 'Next: ' DELIMITED BY SIZE
                   GOAL-TEXT(NEXT-TASK) DELIMITED BY SIZE
                   INTO OUTPUT-LINE
               END-STRING
               PERFORM SAY-LINE
           END-IF.
       HINT-TEXT.
           IF MODE-CODE = 'E'
               MOVE 'Expert mode. Type GUIDED or STANDARD for hints.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO HINT-END
           END-IF
           PERFORM SELECT-GOAL
           IF NEXT-TASK = 0
               MOVE 'All required tasks are complete.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO HINT-END
           END-IF
           IF NEXT-TASK NOT = HINT-TASK
               MOVE NEXT-TASK TO HINT-TASK
               MOVE 0 TO HINT-LEVEL
           END-IF
           IF HINT-LEVEL < 3 ADD 1 TO HINT-LEVEL END-IF
           IF COMMAND-IN = 'HINT 2' MOVE 2 TO HINT-LEVEL END-IF
           IF COMMAND-IN = 'HINT 3' MOVE 3 TO HINT-LEVEL END-IF
           PERFORM SHOW-GOAL
           IF HINT-LEVEL = 1
               MOVE 'Type HINT again for a location and required items.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
               GO TO HINT-END
           END-IF
           MOVE RULE-ROOM(NEXT-TASK) TO DEST-NO
           MOVE SPACE TO OUTPUT-LINE
           STRING 'Go to: ' DELIMITED BY SIZE
               ROOM-NAME(DEST-NO) DELIMITED BY SIZE
               INTO OUTPUT-LINE
           END-STRING
           PERFORM SAY-LINE
           MOVE RULE-ITEM1(NEXT-TASK) TO ITEM-NO
           PERFORM ITEM-HINT
           MOVE RULE-ITEM2(NEXT-TASK) TO ITEM-NO
           PERFORM ITEM-HINT
           IF HINT-LEVEL = 3
               MOVE SPACE TO OUTPUT-LINE
               STRING 'There, type: ' DELIMITED BY SIZE
                   RULE-CMD(NEXT-TASK) DELIMITED BY SIZE
                   INTO OUTPUT-LINE
               END-STRING
               PERFORM SAY-LINE
               IF NEXT-TASK = 20
                   MOVE 'BONUS lists optional tasks before you present.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
           ELSE
               MOVE 'Type HINT once more for the exact command.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
           END-IF.
       HINT-END.
           EXIT.
       ITEM-HINT.
           IF ITEM-NO > 0
               MOVE OBJ-POS(ITEM-NO) TO DEST-NO
               MOVE SPACE TO OUTPUT-LINE
               IF DEST-NO = 0
                   STRING 'Carrying: ' DELIMITED BY SIZE
                       OBJ-NAME(ITEM-NO) DELIMITED BY SIZE
                       INTO OUTPUT-LINE
                   END-STRING
               ELSE
                   IF DEST-NO < 31
                       STRING 'Find ' DELIMITED BY SIZE
                           OBJ-NAME(ITEM-NO) DELIMITED BY SIZE
                           ' at ' DELIMITED BY SIZE
                           ROOM-NAME(DEST-NO) DELIMITED BY SIZE
                           INTO OUTPUT-LINE
                       END-STRING
                   ELSE
                       MOVE 'Item already used.' TO OUTPUT-LINE
                   END-IF
               END-IF
               PERFORM SAY-LINE
           END-IF.
       TASK-LIST.
           MOVE 'Required tasks: DONE or TODO. BONUS lists extras.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM VARYING GUIDE-INDEX FROM 1 BY 1
               UNTIL GUIDE-INDEX > 16
               MOVE GUIDE-ID(GUIDE-INDEX) TO TASK-ID
               PERFORM TASK-LINE
           END-PERFORM.
       BONUS-LIST.
           MOVE 'Optional tasks for a perfect 100-point ending:'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM VARYING TASK-ID FROM 16 BY 1
               UNTIL TASK-ID > 19
               PERFORM TASK-LINE
           END-PERFORM.
       TASK-LINE.
           MOVE 'TODO ' TO TASK-MARK
           IF DONE-FLAG(TASK-ID) = 'Y'
               MOVE 'DONE ' TO TASK-MARK
           END-IF
           MOVE RULE-ROOM(TASK-ID) TO DEST-NO
           MOVE SPACE TO OUTPUT-LINE
           STRING TASK-MARK DELIMITED BY SIZE
               RULE-CMD(TASK-ID) DELIMITED BY SIZE
               ROOM-NAME(DEST-NO) DELIMITED BY SIZE
               INTO OUTPUT-LINE
           END-STRING
           PERFORM SAY-LINE.
       SHOW-MAP.
           MOVE 'Floor plan: * here, + visited this session, . unknown.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE
           PERFORM VARYING MAP-R FROM 1 BY 1 UNTIL MAP-R > 5
               PERFORM VARYING MAP-C FROM 1 BY 1 UNTIL MAP-C > 6
                   COMPUTE MAP-N = (MAP-R - 1) * 6 + MAP-C
                   MOVE MAP-N TO MAP-ID(MAP-C)
                   MOVE MAP-NAME(MAP-N) TO MAP-LABEL(MAP-C)
                   MOVE '.' TO MAP-MARK(MAP-C)
                   IF VISITED(MAP-N) = 'Y'
                       MOVE '+' TO MAP-MARK(MAP-C)
                   END-IF
                   IF MAP-N = CUR-ROOM
                       MOVE '*' TO MAP-MARK(MAP-C)
                   END-IF
                   MOVE SPACE TO MAP-LINK(MAP-C)
                   COMPUTE EX-NO = (MAP-N - 1) * 4 + 3
                   IF EXIT-DEST(EX-NO) > 0
                       MOVE '--' TO MAP-LINK(MAP-C)
                       IF EXIT-GATE(EX-NO) > 0
                           IF DONE-FLAG(1) = 'N'
                               MOVE 'xx' TO MAP-LINK(MAP-C)
                           END-IF
                       END-IF
                   END-IF
               END-PERFORM
               MOVE MAP-ROW TO OUTPUT-LINE
               PERFORM SAY-LINE
               IF MAP-R < 5
                   PERFORM MAP-VERTICAL
               END-IF
           END-PERFORM
           MOVE 'xx or x = locked door; LOOK gives actual exits.'
               TO OUTPUT-LINE
           PERFORM SAY-LINE.
       MAP-VERTICAL.
           MOVE SPACE TO MAP-ROW
           PERFORM VARYING MAP-C FROM 1 BY 1 UNTIL MAP-C > 6
               COMPUTE MAP-N = (MAP-R - 1) * 6 + MAP-C
               COMPUTE EX-NO = (MAP-N - 1) * 4 + 2
               IF EXIT-DEST(EX-NO) > 0
                   MOVE '|' TO MAP-MARK(MAP-C)
                   IF EXIT-GATE(EX-NO) > 0
                       IF DONE-FLAG(1) = 'N'
                           MOVE 'x' TO MAP-MARK(MAP-C)
                       END-IF
                   END-IF
               END-IF
           END-PERFORM
           MOVE MAP-ROW TO OUTPUT-LINE
           PERFORM SAY-LINE.
       TALK-TEXT.
           MOVE 'Nobody here has anything to add.' TO OUTPUT-LINE
           IF CUR-ROOM = 2
               MOVE 'Guard: the archive key is in the office.'
                   TO OUTPUT-LINE
           END-IF
           IF CUR-ROOM = 9
               MOVE 'Tech: take the toolkit; parts has the band.'
                   TO OUTPUT-LINE
           END-IF
           IF CUR-ROOM = 11
               MOVE 'Engineer: bring the service manual and SRC guide.'
                   TO OUTPUT-LINE
           END-IF
           IF CUR-ROOM = 27
               MOVE 'Tester: finish the demo before acceptance.'
                   TO OUTPUT-LINE
           END-IF
           IF CUR-ROOM = 29
               MOVE 'Manager: save a backup and document the repair.'
                   TO OUTPUT-LINE
           END-IF
           PERFORM SAY-LINE.
       B10-TEXT.
           IF CUR-ROOM NOT = 10
               MOVE 'The B10 is in the computer lab.'
                   TO OUTPUT-LINE
               PERFORM SAY-LINE
           ELSE
               IF DONE-FLAG(3) = 'N'
                   MOVE 'The I/O card slot is empty.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               ELSE
                   MOVE 'The MFIoP card is fitted.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
               IF DONE-FLAG(4) = 'N'
                   MOVE 'The cartridge drive belt has failed.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               ELSE
                   MOVE 'The cartridge drive turns smoothly.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
               IF DONE-FLAG(7) = 'N'
                   MOVE 'The load-source disk setup needs checking.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
               IF DONE-FLAG(8) = 'N'
                   MOVE 'The console has no working twinax connection.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
               IF DONE-FLAG(11) = 'Y'
                   MOVE 'OS/400 is running. Sign-on is ready.'
                       TO OUTPUT-LINE
                   PERFORM SAY-LINE
               END-IF
           END-IF.
       SCORE-TEXT.
           MOVE SPACE TO OUTPUT-LINE
           STRING 'Your score is ' DELIMITED BY SIZE
               SCORE-NO DELIMITED BY SIZE
               ' out of 100.' DELIMITED BY SIZE INTO OUTPUT-LINE
           END-STRING
           PERFORM SAY-LINE.
       CALCULATE-CHECK.
           COMPUTE CHECK-NO = CUR-ROOM + SCORE-NO + TURN-NO
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               COMPUTE CHECK-NO = CHECK-NO + I * OBJ-POS(I)
           END-PERFORM
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               IF DONE-FLAG(I) = 'Y'
                   COMPUTE CHECK-NO = CHECK-NO + I * 101
               END-IF
           END-PERFORM.
       SAVE-GAME.
           OPEN EXTEND SAVE-FILE
           IF SAVE-STATUS NOT = '00'
               MOVE 'Cannot open your save file.' TO OUTPUT-LINE
               GO TO SAVE-MSG
           END-IF
           MOVE SPACE TO SAVE-ROW
           MOVE 'ROCH0001' TO SAVE-MAGIC
           MOVE GAME-STATE TO SAVE-IMAGE
           PERFORM CALCULATE-CHECK
           MOVE CHECK-NO TO SAVE-CHECK
           WRITE SAVE-ROW
           MOVE SAVE-STATUS TO WRITE-STATUS
           CLOSE SAVE-FILE
           IF SAVE-STATUS = '00' AND WRITE-STATUS = '00'
               MOVE 'Game saved.' TO OUTPUT-LINE
           ELSE
               MOVE 'Save failed. Earlier saves are retained.'
                   TO OUTPUT-LINE
           END-IF.
       SAVE-MSG.
           PERFORM SAY-LINE.
       SAVE-END.
           EXIT.
       RESTORE-GAME.
           MOVE GAME-STATE TO OLD-STATE
           MOVE 'N' TO FOUND-SAVE
           OPEN INPUT SAVE-FILE
           IF SAVE-STATUS NOT = '00'
               MOVE 'Cannot open your save file.' TO OUTPUT-LINE
               GO TO RESTORE-MSG
           END-IF
           READ SAVE-FILE
           PERFORM UNTIL SAVE-STATUS NOT = '00'
               IF SAVE-MAGIC = 'ROCH0001' AND SAVE-CHECK IS NUMERIC
                   MOVE SAVE-IMAGE TO GAME-STATE
                   PERFORM VALIDATE-STATE THRU VALIDATE-END
                   IF VALID-STATE = 'Y'
                       PERFORM CALCULATE-CHECK
                       IF CHECK-NO = SAVE-CHECK
                           MOVE GAME-STATE TO BEST-STATE
                           MOVE 'Y' TO FOUND-SAVE
                       END-IF
                   END-IF
               END-IF
               READ SAVE-FILE
           END-PERFORM
           MOVE SAVE-STATUS TO WRITE-STATUS
           CLOSE SAVE-FILE
           MOVE OLD-STATE TO GAME-STATE
           IF WRITE-STATUS = '10' AND SAVE-STATUS = '00'
               AND FOUND-SAVE = 'Y'
               MOVE BEST-STATE TO GAME-STATE
               PERFORM RESET-GUIDANCE
               MOVE 'Game restored.' TO OUTPUT-LINE
           ELSE
               MOVE 'No valid save restored. State unchanged.'
                   TO OUTPUT-LINE
           END-IF.
       RESTORE-MSG.
           PERFORM SAY-LINE
           PERFORM LOOK-ROOM.
       RESTORE-END.
           EXIT.
       VALIDATE-STATE.
           MOVE 'N' TO VALID-STATE
           IF CUR-ROOM IS NOT NUMERIC OR SCORE-NO IS NOT NUMERIC
               OR TURN-NO IS NOT NUMERIC GO TO VALIDATE-END
           END-IF
           IF CUR-ROOM < 1 OR CUR-ROOM > 30
               GO TO VALIDATE-END
           END-IF
           MOVE 0 TO CARRY-COUNT SCORE-CHECK
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 30
               IF OBJ-POS(I) IS NOT NUMERIC GO TO VALIDATE-END
               END-IF
               IF OBJ-POS(I) > 30 AND OBJ-POS(I) NOT = 99
                   GO TO VALIDATE-END
               END-IF
               IF OBJ-POS(I) = 0 ADD 1 TO CARRY-COUNT END-IF
           END-PERFORM
           IF CARRY-COUNT > 12 GO TO VALIDATE-END END-IF
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               IF DONE-FLAG(I) NOT = 'Y' AND DONE-FLAG(I) NOT = 'N'
                   GO TO VALIDATE-END
               END-IF
               IF DONE-FLAG(I) = 'Y'
                   ADD RULE-POINTS(I) TO SCORE-CHECK
                   MOVE RULE-FLAG1(I) TO FLAG-NO
                   IF FLAG-NO > 0
                       IF DONE-FLAG(FLAG-NO) NOT = 'Y'
                           GO TO VALIDATE-END
                       END-IF
                   END-IF
                   MOVE RULE-FLAG2(I) TO FLAG-NO
                   IF FLAG-NO > 0
                       IF DONE-FLAG(FLAG-NO) NOT = 'Y'
                           GO TO VALIDATE-END
                       END-IF
                   END-IF
               END-IF
               MOVE RULE-USE(I) TO ITEM-NO
               IF ITEM-NO > 0
                   IF DONE-FLAG(I) = 'Y' AND OBJ-POS(ITEM-NO) NOT = 99
                       GO TO VALIDATE-END
                   END-IF
                   IF DONE-FLAG(I) = 'N' AND OBJ-POS(ITEM-NO) = 99
                       GO TO VALIDATE-END
                   END-IF
               END-IF
           END-PERFORM
           IF SCORE-CHECK = SCORE-NO MOVE 'Y' TO VALID-STATE END-IF.
       VALIDATE-END.
           EXIT.
