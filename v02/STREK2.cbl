       IDENTIFICATION DIVISION.
       PROGRAM-ID. STREK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-STREKD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF STREKD.
       WORKING-STORAGE SECTION.
       01 SHIP-ENERGY              PIC 9(4) VALUE 1000.
       01 TORPEDOES                PIC 99 VALUE 5.
       01 HOSTILES                 PIC 9 VALUE 3.
       01 STARDATE                 PIC 9(4) VALUE 2248.
       01 SECTOR-NO                PIC 9 VALUE 1.
       01 MAP-DATA                 PIC X(9) VALUE '..K.B.K.K'.
       01 MAP-TABLE REDEFINES MAP-DATA.
          02 SECTOR                PIC X OCCURS 9 TIMES.
       01 COMMAND-IN               PIC X(8).
       01 TARGET-NO                PIC 9.
       01 FINISHED                 PIC X VALUE SPACE.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 ALERT-TEXT               PIC X(60).
       01 TARGET-IN                PIC X.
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
           MOVE 1000 TO SHIP-ENERGY.
           MOVE 5 TO TORPEDOES.
           MOVE 3 TO HOSTILES.
           MOVE 2248 TO STARDATE.
           MOVE 1 TO SECTOR-NO.
           MOVE '..K.B.K.K' TO MAP-DATA.
           MOVE SPACE TO FINISHED ALERT-TEXT.
           MOVE 'CLEAR THREE KLINGONS. BASE IS AT SECTOR 5.'
               TO STATUS-TEXT.
       SCREEN-TURN.
           PERFORM SHOW-STATUS.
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
           MOVE TGT OF GAME-I TO TARGET-IN.
           IF COMMAND-IN = 'Q' OR COMMAND-IN = 'q'
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           IF COMMAND-IN = 'N' OR COMMAND-IN = 'n'
               PERFORM NEW-GAME
               GO TO SCREEN-END.
           IF FINISHED = 'Y' GO TO SCREEN-END.
           MOVE SPACE TO ALERT-TEXT.
           PERFORM GAME-TURN THRU GAME-END.
           PERFORM CHECK-MISSION.
       SCREEN-END.
           EXIT.
       GAME-TURN.
           IF COMMAND-IN = '1'
               PERFORM NAVIGATE THRU NAV-END
               GO TO GAME-END.
           IF COMMAND-IN = '2'
               PERFORM FIRE-PHASERS THRU PHASER-END
               GO TO GAME-END.
           IF COMMAND-IN = '3'
               PERFORM FIRE-TORPEDO THRU TORPEDO-END
               GO TO GAME-END.
           IF COMMAND-IN = '4'
               PERFORM DOCK-SHIP
               GO TO GAME-END.
           MOVE 'ENTER A COMMAND 1-4' TO STATUS-TEXT.
       GAME-END.
           EXIT.
       CHECK-MISSION.
           IF HOSTILES = 0
               MOVE 'MISSION COMPLETE - ALL ENEMIES DEFEATED'
                   TO ALERT-TEXT
               MOVE 'Y' TO FINISHED.
           IF SHIP-ENERGY < 100 AND HOSTILES NOT = 0
               AND SECTOR-NO NOT = 5
               AND (SHIP-ENERGY < 50 OR TORPEDOES = 0)
               MOVE 'ENTERPRISE LOST - STRANDED WITHOUT POWER'
                   TO ALERT-TEXT
               MOVE 'Y' TO FINISHED.
       SHOW-STATUS.
           MOVE STARDATE TO SDTXT OF GAME-O.
           MOVE SECTOR-NO TO CURSEC OF GAME-O.
           MOVE SHIP-ENERGY TO ENGTXT OF GAME-O.
           MOVE TORPEDOES TO TORPTXT OF GAME-O.
           MOVE HOSTILES TO ENEMTXT OF GAME-O.
           MOVE SECTOR(1) TO SQ1 OF GAME-O.
           MOVE SECTOR(2) TO SQ2 OF GAME-O.
           MOVE SECTOR(3) TO SQ3 OF GAME-O.
           MOVE SECTOR(4) TO SQ4 OF GAME-O.
           MOVE SECTOR(5) TO SQ5 OF GAME-O.
           MOVE SECTOR(6) TO SQ6 OF GAME-O.
           MOVE SECTOR(7) TO SQ7 OF GAME-O.
           MOVE SECTOR(8) TO SQ8 OF GAME-O.
           MOVE SECTOR(9) TO SQ9 OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE ALERT-TEXT TO ALERTMSG OF GAME-O.
           MOVE SPACE TO CMD OF GAME-O TGT OF GAME-O.
       GET-TARGET.
           MOVE 0 TO TARGET-NO.
           IF TARGET-IN = '1' MOVE 1 TO TARGET-NO.
           IF TARGET-IN = '2' MOVE 2 TO TARGET-NO.
           IF TARGET-IN = '3' MOVE 3 TO TARGET-NO.
           IF TARGET-IN = '4' MOVE 4 TO TARGET-NO.
           IF TARGET-IN = '5' MOVE 5 TO TARGET-NO.
           IF TARGET-IN = '6' MOVE 6 TO TARGET-NO.
           IF TARGET-IN = '7' MOVE 7 TO TARGET-NO.
           IF TARGET-IN = '8' MOVE 8 TO TARGET-NO.
           IF TARGET-IN = '9' MOVE 9 TO TARGET-NO.
           IF TARGET-NO = 0
               MOVE 'ENTER TARGET SECTOR 1-9' TO STATUS-TEXT.
       NAVIGATE.
           PERFORM GET-TARGET.
           IF TARGET-NO = 0 GO TO NAV-END.
           IF TARGET-NO = SECTOR-NO
               MOVE 'ALREADY IN THAT SECTOR' TO STATUS-TEXT
               GO TO NAV-END.
           IF SHIP-ENERGY < 100
               MOVE 'NOT ENOUGH ENERGY' TO STATUS-TEXT
               GO TO NAV-END.
           MOVE TARGET-NO TO SECTOR-NO.
           MOVE 'NAVIGATION COMPLETE' TO STATUS-TEXT.
           SUBTRACT 100 FROM SHIP-ENERGY.
           PERFORM ENEMY-TURN.
       NAV-END.
           EXIT.
       FIRE-PHASERS.
           IF SECTOR(SECTOR-NO) NOT = 'K'
               MOVE 'NO ENEMY IN CURRENT SECTOR' TO STATUS-TEXT
               GO TO PHASER-END.
           IF SHIP-ENERGY < 200
               MOVE 'NOT ENOUGH ENERGY' TO STATUS-TEXT
               GO TO PHASER-END.
           SUBTRACT 200 FROM SHIP-ENERGY.
           MOVE SECTOR-NO TO TARGET-NO.
           PERFORM DESTROY-ENEMY.
           PERFORM ENEMY-TURN.
       PHASER-END.
           EXIT.
       FIRE-TORPEDO.
           IF TORPEDOES = 0
               MOVE 'NO TORPEDOES LEFT' TO STATUS-TEXT
               GO TO TORPEDO-END.
           IF SHIP-ENERGY < 50
               MOVE 'NOT ENOUGH ENERGY' TO STATUS-TEXT
               GO TO TORPEDO-END.
           PERFORM GET-TARGET.
           IF TARGET-NO = 0 GO TO TORPEDO-END.
           SUBTRACT 1 FROM TORPEDOES.
           SUBTRACT 50 FROM SHIP-ENERGY.
           IF SECTOR(TARGET-NO) = 'K'
               PERFORM DESTROY-ENEMY
           ELSE
               MOVE 'TORPEDO MISSED' TO STATUS-TEXT.
           PERFORM ENEMY-TURN.
       TORPEDO-END.
           EXIT.
       DESTROY-ENEMY.
           MOVE '.' TO SECTOR(TARGET-NO).
           SUBTRACT 1 FROM HOSTILES.
           MOVE 'KLINGON SHIP DESTROYED' TO STATUS-TEXT.
       ENEMY-TURN.
           ADD 1 TO STARDATE.
           IF SECTOR(SECTOR-NO) = 'K'
               MOVE 'ENEMY FIRE - UP TO 150 ENERGY LOST'
                   TO ALERT-TEXT
               IF SHIP-ENERGY > 150
                   SUBTRACT 150 FROM SHIP-ENERGY
               ELSE
                   MOVE 0 TO SHIP-ENERGY
               END-IF
           END-IF.
       DOCK-SHIP.
           IF SECTOR-NO = 5
               MOVE 1000 TO SHIP-ENERGY
               MOVE 5 TO TORPEDOES
               ADD 1 TO STARDATE
               MOVE 'STARBASE RESUPPLY COMPLETE' TO STATUS-TEXT
           ELSE
               MOVE 'MOVE TO SECTOR 5 FIRST' TO STATUS-TEXT.
