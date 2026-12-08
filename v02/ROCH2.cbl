       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROCH2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-ROCHD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF ROCHD.
       WORKING-STORAGE SECTION.
       01 ROOM-NO                  PIC 9 VALUE 1.
       01 HAVE-KEY                 PIC X VALUE 'N'.
       01 HAVE-TAPE                PIC X VALUE 'N'.
       01 HAVE-BAND                PIC X VALUE 'N'.
       01 DRIVE-FIXED              PIC X VALUE 'N'.
       01 TAPE-LOADED              PIC X VALUE 'N'.
       01 FINISHED                 PIC X VALUE 'N'.
       01 COMMAND-IN               PIC X(24).
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 ALERT-TEXT               PIC X(60).
       01 ROOM-TEXT                PIC X(60).
       01 ITEM-TEXT                PIC X(60).
       01 EXIT-TEXT                PIC X(60).
       01 LAST-CMD                 PIC X(24).
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           MOVE SPACE TO QUIT-FLAG FAILURE-STATUS.
           OPEN I-O SCREEN-FILE.
           IF SCREEN-STATUS NOT = '00'
               DISPLAY 'DISPLAY OPEN ERROR ' SCREEN-STATUS
               STOP RUN.
           PERFORM NEW-GAME.
           PERFORM SCREEN-TURN THRU SCREEN-END
               UNTIL QUIT-FLAG = 'Y'.
           CLOSE SCREEN-FILE.
           IF FAILURE-STATUS NOT = SPACE
               DISPLAY 'DISPLAY I/O ERROR ' FAILURE-STATUS.
           STOP RUN.
       NEW-GAME.
           MOVE 1 TO ROOM-NO.
           MOVE 'N' TO HAVE-KEY HAVE-TAPE HAVE-BAND
               DRIVE-FIXED TAPE-LOADED FINISHED.
           MOVE SPACE TO ALERT-TEXT LAST-CMD.
           MOVE 'THE DEMO IS TOMORROW. GET THE B10 TO IPL!'
               TO STATUS-TEXT.
       SCREEN-TURN.
           PERFORM SHOW-ROOM.
           WRITE SCREEN-RECORD FORMAT IS 'GAME'.
           IF SCREEN-STATUS NOT = '00'
               MOVE SCREEN-STATUS TO FAILURE-STATUS
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           READ SCREEN-FILE FORMAT IS 'GAME'.
           IF SCREEN-STATUS NOT = '00'
               MOVE SCREEN-STATUS TO FAILURE-STATUS
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           IF IN03 OF GAME-I = B"1"
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           IF IN05 OF GAME-I = B"1"
               PERFORM NEW-GAME
               GO TO SCREEN-END.
           MOVE CMD OF GAME-I TO COMMAND-IN.
           IF COMMAND-IN = 'Q' OR COMMAND-IN = 'QUIT'
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           IF FINISHED = 'Y' GO TO SCREEN-END.
           MOVE COMMAND-IN TO LAST-CMD.
           MOVE SPACE TO ALERT-TEXT.
           PERFORM NORMALIZE-CMD.
           PERFORM PLAY-TURN THRU TURN-END.
       SCREEN-END.
           EXIT.
       NORMALIZE-CMD.
           IF COMMAND-IN = 'NORTH' MOVE 'N' TO COMMAND-IN.
           IF COMMAND-IN = 'SOUTH' MOVE 'S' TO COMMAND-IN.
           IF COMMAND-IN = 'EAST' MOVE 'E' TO COMMAND-IN.
           IF COMMAND-IN = 'WEST' MOVE 'W' TO COMMAND-IN.
           IF COMMAND-IN = 'TAKE SAVSYS CARTRIDGE'
               OR COMMAND-IN = 'TAKE CARTRIDGE'
               OR COMMAND-IN = 'GET TAPE'
               MOVE 'TAKE TAPE' TO COMMAND-IN.
           IF COMMAND-IN = 'GET KEY'
               OR COMMAND-IN = 'TAKE ARCHIVE KEY'
               MOVE 'TAKE KEY' TO COMMAND-IN.
           IF COMMAND-IN = 'GET BAND'
               OR COMMAND-IN = 'TAKE REPLACEMENT BAND'
               MOVE 'TAKE BAND' TO COMMAND-IN.
           IF COMMAND-IN = 'REPAIR DRIVE'
               MOVE 'FIX DRIVE' TO COMMAND-IN.
           IF COMMAND-IN = 'INSERT TAPE'
               OR COMMAND-IN = 'LOAD CARTRIDGE'
               MOVE 'LOAD TAPE' TO COMMAND-IN.
           IF COMMAND-IN = 'I' MOVE 'INVENTORY' TO COMMAND-IN.
           IF COMMAND-IN = 'L' MOVE 'LOOK' TO COMMAND-IN.
       PLAY-TURN.
           IF COMMAND-IN = 'HELP'
               MOVE 'N S E W LOOK TAKE KEY TAKE TAPE TAKE BAND'
                   TO STATUS-TEXT
               MOVE 'FIX DRIVE LOAD TAPE IPL INVENTORY QUIT'
                   TO ALERT-TEXT
               GO TO TURN-END.
           IF COMMAND-IN = 'LOOK'
               MOVE 'YOU LOOK AROUND' TO STATUS-TEXT
               GO TO TURN-END.
           IF COMMAND-IN = 'INVENTORY'
               MOVE 'YOUR INVENTORY IS SHOWN BELOW THE ROOM'
                   TO STATUS-TEXT
               GO TO TURN-END.
           IF COMMAND-IN = 'N' OR COMMAND-IN = 'S'
               OR COMMAND-IN = 'E' OR COMMAND-IN = 'W'
               PERFORM MOVE-ROOM THRU MOVE-END
               GO TO TURN-END.
           IF COMMAND-IN = 'TAKE KEY'
               IF ROOM-NO = 2
                   MOVE 'Y' TO HAVE-KEY
                   MOVE 'YOU HAVE THE ARCHIVE KEY' TO STATUS-TEXT
               ELSE MOVE 'NO KEY HERE' TO STATUS-TEXT
               END-IF
               GO TO TURN-END.
           IF COMMAND-IN = 'TAKE TAPE'
               IF ROOM-NO = 3 AND TAPE-LOADED = 'N'
                   MOVE 'Y' TO HAVE-TAPE
                   MOVE 'YOU HAVE THE SAVSYS CARTRIDGE' TO STATUS-TEXT
               ELSE MOVE 'NO TAPE HERE' TO STATUS-TEXT
               END-IF
               GO TO TURN-END.
           IF COMMAND-IN = 'TAKE BAND'
               IF ROOM-NO = 4 AND DRIVE-FIXED NOT = 'Y'
                   MOVE 'Y' TO HAVE-BAND
                   MOVE 'YOU HAVE THE REPLACEMENT BAND' TO STATUS-TEXT
               ELSE MOVE 'NO SPARE BAND HERE' TO STATUS-TEXT
               END-IF
               GO TO TURN-END.
           IF COMMAND-IN = 'FIX DRIVE'
               PERFORM REPAIR-DRIVE THRU REPAIR-END
               GO TO TURN-END.
           IF COMMAND-IN = 'LOAD TAPE'
               PERFORM LOAD-CARTRIDGE THRU LOAD-END
               GO TO TURN-END.
           IF COMMAND-IN = 'IPL'
               PERFORM START-SYSTEM THRU IPL-END
               GO TO TURN-END.
           MOVE 'I DO NOT UNDERSTAND. TRY HELP.' TO STATUS-TEXT.
       TURN-END.
           EXIT.
       SHOW-ROOM.
           MOVE SPACE TO ROOM-TEXT ITEM-TEXT EXIT-TEXT.
           IF ROOM-NO = 1
               MOVE 'COMPUTER LAB. B10 AND 5250 CONSOLE.'
                   TO ROOM-TEXT
               IF DRIVE-FIXED = 'N'
                   MOVE 'THE CARTRIDGE DRIVE BAND IS BROKEN.'
                       TO ITEM-TEXT
               ELSE
                   MOVE 'THE CARTRIDGE DRIVE IS REPAIRED.'
                       TO ITEM-TEXT
               END-IF
               MOVE 'NORTH OFFICE, EAST WORKSHOP, SOUTH ARCHIVE'
                   TO EXIT-TEXT.
           IF ROOM-NO = 2
               MOVE 'ENGINEER OFFICE.' TO ROOM-TEXT
               MOVE 'SOUTH: COMPUTER LAB' TO EXIT-TEXT
               IF HAVE-KEY = 'N'
                   MOVE 'A KEY IS ON THE DESK' TO ITEM-TEXT.
           IF ROOM-NO = 3
               MOVE 'TAPE ARCHIVE.' TO ROOM-TEXT
               MOVE 'NORTH: COMPUTER LAB' TO EXIT-TEXT
               IF HAVE-TAPE = 'N' AND TAPE-LOADED = 'N'
                   MOVE 'A SAVSYS CARTRIDGE IS ON A SHELF'
                       TO ITEM-TEXT.
           IF ROOM-NO = 4
               MOVE 'WORKSHOP.' TO ROOM-TEXT
               MOVE 'WEST: COMPUTER LAB' TO EXIT-TEXT
               IF HAVE-BAND = 'N' AND DRIVE-FIXED = 'N'
                   MOVE 'A REPLACEMENT BAND IS ON THE BENCH'
                       TO ITEM-TEXT.
           MOVE ROOM-TEXT TO ROOMTXT OF GAME-O.
           MOVE ITEM-TEXT TO ITEMTXT OF GAME-O.
           MOVE EXIT-TEXT TO EXITTXT OF GAME-O.
           MOVE HAVE-KEY TO KEYFLAG OF GAME-O.
           MOVE HAVE-TAPE TO TAPEFLAG OF GAME-O.
           MOVE HAVE-BAND TO BANDFLAG OF GAME-O.
           MOVE DRIVE-FIXED TO FIXFLAG OF GAME-O.
           MOVE TAPE-LOADED TO LOADFLAG OF GAME-O.
           MOVE LAST-CMD TO LASTCMD OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE ALERT-TEXT TO ALERTMSG OF GAME-O.
           MOVE SPACE TO CMD OF GAME-O.
       MOVE-ROOM.
           IF ROOM-NO = 1 AND COMMAND-IN = 'N'
               MOVE 2 TO ROOM-NO
               GO TO MOVE-OK.
           IF ROOM-NO = 1 AND COMMAND-IN = 'E'
               MOVE 4 TO ROOM-NO
               GO TO MOVE-OK.
           IF ROOM-NO = 1 AND COMMAND-IN = 'S'
               IF HAVE-KEY = 'Y'
                   MOVE 3 TO ROOM-NO
                   GO TO MOVE-OK
               ELSE
                   MOVE 'THE ARCHIVE DOOR IS LOCKED' TO STATUS-TEXT
                   GO TO MOVE-END
               END-IF.
           IF ROOM-NO = 2 AND COMMAND-IN = 'S'
               MOVE 1 TO ROOM-NO
               GO TO MOVE-OK.
           IF ROOM-NO = 3 AND COMMAND-IN = 'N'
               MOVE 1 TO ROOM-NO
               GO TO MOVE-OK.
           IF ROOM-NO = 4 AND COMMAND-IN = 'W'
               MOVE 1 TO ROOM-NO
               GO TO MOVE-OK.
           MOVE 'THERE IS NO EXIT THAT WAY' TO STATUS-TEXT.
           GO TO MOVE-END.
       MOVE-OK.
           MOVE 'YOU ENTER ANOTHER ROOM' TO STATUS-TEXT.
       MOVE-END.
           EXIT.
       REPAIR-DRIVE.
           IF ROOM-NO NOT = 1
               MOVE 'THE DRIVE IS IN THE LAB' TO STATUS-TEXT
               GO TO REPAIR-END.
           IF DRIVE-FIXED = 'Y'
               MOVE 'THE DRIVE IS ALREADY FIXED' TO STATUS-TEXT
               GO TO REPAIR-END.
           IF HAVE-BAND = 'N'
               MOVE 'YOU NEED A REPLACEMENT BAND' TO STATUS-TEXT
               GO TO REPAIR-END.
           MOVE 'Y' TO DRIVE-FIXED.
           MOVE 'N' TO HAVE-BAND.
           MOVE 'THE DRIVE IS REPAIRED' TO STATUS-TEXT.
       REPAIR-END.
           EXIT.
       LOAD-CARTRIDGE.
           IF ROOM-NO NOT = 1
               MOVE 'RETURN TO THE COMPUTER LAB' TO STATUS-TEXT
               GO TO LOAD-END.
           IF TAPE-LOADED = 'Y'
               MOVE 'THE TAPE IS ALREADY LOADED' TO STATUS-TEXT
               GO TO LOAD-END.
           IF DRIVE-FIXED = 'N'
               MOVE 'FIX THE DRIVE FIRST' TO STATUS-TEXT
               GO TO LOAD-END.
           IF HAVE-TAPE = 'N'
               MOVE 'YOU NEED A SAVSYS CARTRIDGE' TO STATUS-TEXT
               GO TO LOAD-END.
           MOVE 'Y' TO TAPE-LOADED.
           MOVE 'N' TO HAVE-TAPE.
           MOVE 'SAVSYS CARTRIDGE LOADED' TO STATUS-TEXT.
       LOAD-END.
           EXIT.
       START-SYSTEM.
           IF ROOM-NO NOT = 1
               MOVE 'THE CONSOLE IS IN THE LAB' TO STATUS-TEXT
               GO TO IPL-END.
           IF TAPE-LOADED = 'N'
               MOVE 'THE SYSTEM NEEDS THE SAVSYS TAPE' TO STATUS-TEXT
               GO TO IPL-END.
           MOVE 'OS/400 V1R1M0 - SIGN ON' TO STATUS-TEXT.
           MOVE 'YOU SAVED THE DEMO! F5=NEW GAME F3=EXIT'
               TO ALERT-TEXT.
           MOVE 'Y' TO FINISHED.
       IPL-END.
           EXIT.
