       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUMPUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-WUMPUSD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF WUMPUSD.
       WORKING-STORAGE SECTION.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 FINISHED                 PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 CAVE-DATA.
          02 FILLER PIC X(6) VALUE '020508'.
          02 FILLER PIC X(6) VALUE '010310'.
          02 FILLER PIC X(6) VALUE '020412'.
          02 FILLER PIC X(6) VALUE '030514'.
          02 FILLER PIC X(6) VALUE '010406'.
          02 FILLER PIC X(6) VALUE '050715'.
          02 FILLER PIC X(6) VALUE '060817'.
          02 FILLER PIC X(6) VALUE '010709'.
          02 FILLER PIC X(6) VALUE '081018'.
          02 FILLER PIC X(6) VALUE '020911'.
          02 FILLER PIC X(6) VALUE '101219'.
          02 FILLER PIC X(6) VALUE '031113'.
          02 FILLER PIC X(6) VALUE '121420'.
          02 FILLER PIC X(6) VALUE '041315'.
          02 FILLER PIC X(6) VALUE '061416'.
          02 FILLER PIC X(6) VALUE '151720'.
          02 FILLER PIC X(6) VALUE '071618'.
          02 FILLER PIC X(6) VALUE '091719'.
          02 FILLER PIC X(6) VALUE '111820'.
          02 FILLER PIC X(6) VALUE '131619'.
       01 CAVE-TABLE REDEFINES CAVE-DATA.
          02 CAVE-ROOM OCCURS 20 TIMES.
             03 NEIGHBOR           PIC 99 OCCURS 3 TIMES.
       01 PLAYER-ROOM              PIC 99.
       01 MONSTER                  PIC 99.
       01 PIT1                     PIC 99.
       01 PIT2                     PIC 99.
       01 BAT1                     PIC 99.
       01 BAT2                     PIC 99.
       01 SHOTS                    PIC 9.
       01 SCENARIO                 PIC 99 VALUE ZERO.
       01 I                        PIC 99.
       01 N                        PIC 99.
       01 DEST                     PIC 99.
       01 CHOICE                   PIC X.
       01 DEST-TEXT                PIC XX.
       01 VALID-MOVE               PIC X.
       01 WARN-ONE                 PIC X(40).
       01 WARN-TWO                 PIC X(40).
       01 WARN-THREE               PIC X(40).
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           MOVE SPACE TO QUIT-FLAG FAILURE-STATUS.
           OPEN I-O SCREEN-FILE.
           IF SCREEN-STATUS NOT = '00'
               DISPLAY 'DISPLAY OPEN ERROR ' SCREEN-STATUS
               STOP RUN.
           MOVE ZERO TO SCENARIO.
           PERFORM NEW-GAME.
           PERFORM SCREEN-TURN THRU SCREEN-END
               UNTIL QUIT-FLAG = 'Y'.
           CLOSE SCREEN-FILE.
           IF FAILURE-STATUS NOT = SPACE
               DISPLAY 'DISPLAY I/O ERROR ' FAILURE-STATUS.
           STOP RUN.
       NEW-GAME.
           ADD 1 TO SCENARIO.
           IF SCENARIO > 4 MOVE 1 TO SCENARIO.
           MOVE 1 TO PLAYER-ROOM.
           MOVE 5 TO SHOTS.
           MOVE SPACE TO FINISHED.
           IF SCENARIO = 1
               MOVE 13 TO MONSTER
               MOVE 6 TO PIT1 MOVE 17 TO PIT2
               MOVE 10 TO BAT1 MOVE 19 TO BAT2.
           IF SCENARIO = 2
               MOVE 11 TO MONSTER
               MOVE 4 TO PIT1 MOVE 18 TO PIT2
               MOVE 7 TO BAT1 MOVE 15 TO BAT2.
           IF SCENARIO = 3
               MOVE 16 TO MONSTER
               MOVE 3 TO PIT1 MOVE 19 TO PIT2
               MOVE 9 TO BAT1 MOVE 14 TO BAT2.
           IF SCENARIO = 4
               MOVE 20 TO MONSTER
               MOVE 7 TO PIT1 MOVE 12 TO PIT2
               MOVE 6 TO BAT1 MOVE 18 TO BAT2.
           MOVE 'EXPLORE TUNNELS. HUNT THE WUMPUS.'
               TO STATUS-TEXT.
       SCREEN-TURN.
           PERFORM SHOW-BOARD.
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
           IF FINISHED = 'Y' GO TO SCREEN-END.
           MOVE SEL OF GAME-I TO CHOICE.
           MOVE TARGET OF GAME-I TO DEST-TEXT.
           PERFORM PLAY-TURN THRU TURN-END.
       SCREEN-END.
           EXIT.
       SHOW-BOARD.
           MOVE SPACE TO WARN-ONE WARN-TWO WARN-THREE.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               MOVE NEIGHBOR(PLAYER-ROOM, I) TO N
               IF N = MONSTER
                   MOVE 'I SMELL A WUMPUS' TO WARN-ONE
               END-IF
               IF N = PIT1 OR N = PIT2
                   MOVE 'I FEEL A DRAFT' TO WARN-TWO
               END-IF
               IF N = BAT1 OR N = BAT2
                   MOVE 'I HEAR BATS' TO WARN-THREE
               END-IF
           END-PERFORM.
           MOVE PLAYER-ROOM TO ROOMTXT OF GAME-O.
           MOVE NEIGHBOR(PLAYER-ROOM, 1) TO EXIT1 OF GAME-O.
           MOVE NEIGHBOR(PLAYER-ROOM, 2) TO EXIT2 OF GAME-O.
           MOVE NEIGHBOR(PLAYER-ROOM, 3) TO EXIT3 OF GAME-O.
           MOVE SHOTS TO ARROWS OF GAME-O.
           MOVE WARN-ONE TO WARN1 OF GAME-O.
           MOVE WARN-TWO TO WARN2 OF GAME-O.
           MOVE WARN-THREE TO WARN3 OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE SPACE TO SEL OF GAME-O TARGET OF GAME-O.
       PLAY-TURN.
           IF DEST-TEXT IS NOT NUMERIC
               MOVE 'ENTER A TWO DIGIT ROOM NUMBER'
                   TO STATUS-TEXT
               GO TO TURN-END.
           MOVE DEST-TEXT TO DEST.
           MOVE 'N' TO VALID-MOVE.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF DEST = NEIGHBOR(PLAYER-ROOM, I)
                   MOVE 'Y' TO VALID-MOVE
               END-IF
           END-PERFORM.
           IF VALID-MOVE = 'N'
               MOVE 'THAT ROOM IS NOT CONNECTED'
                   TO STATUS-TEXT
               GO TO TURN-END.
           IF CHOICE = 'M' OR CHOICE = 'm'
               PERFORM MOVE-PLAYER
               GO TO TURN-END.
           IF CHOICE = 'S' OR CHOICE = 's'
               PERFORM SHOOT-ARROW
               GO TO TURN-END.
           MOVE 'ENTER M OR S AND A CONNECTED ROOM'
               TO STATUS-TEXT.
       TURN-END.
           EXIT.
       MOVE-PLAYER.
           MOVE DEST TO PLAYER-ROOM.
           MOVE 'YOU ENTER ANOTHER ROOM' TO STATUS-TEXT.
           IF DEST = MONSTER
               MOVE 'Y' TO FINISHED
               MOVE 'THE WUMPUS CAUGHT YOU. F5=NEW GAME'
                   TO STATUS-TEXT.
           IF DEST = PIT1 OR DEST = PIT2
               MOVE 'Y' TO FINISHED
               MOVE 'YOU FELL INTO A PIT. F5=NEW GAME'
                   TO STATUS-TEXT.
           IF DEST = BAT1 OR DEST = BAT2
               MOVE 1 TO PLAYER-ROOM
               MOVE 'BATS CARRY YOU BACK TO ROOM 01'
                   TO STATUS-TEXT.
       SHOOT-ARROW.
           SUBTRACT 1 FROM SHOTS.
           IF DEST = MONSTER
               MOVE 'Y' TO FINISHED
               MOVE 'YOU GOT THE WUMPUS! F5=NEW GAME'
                   TO STATUS-TEXT
           ELSE
               MOVE 'MISSED. THE WUMPUS IS STILL HIDING'
                   TO STATUS-TEXT
               IF SHOTS = ZERO
                   MOVE 'Y' TO FINISHED
                   MOVE 'NO ARROWS LEFT. F5=NEW GAME'
                       TO STATUS-TEXT
               END-IF
           END-IF.
