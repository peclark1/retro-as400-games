       IDENTIFICATION DIVISION.
       PROGRAM-ID. LUNAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-LUNARD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF LUNARD.
       WORKING-STORAGE SECTION.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 FINISHED                 PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 ALTITUDE-N               PIC S9(6).
       01 SPEED-N                  PIC S9(6).
       01 SPEED-EDIT               PIC +999999.
       01 ALT-EDIT                 PIC 9(6).
       01 FUEL-N                   PIC 999.
       01 TURNS                    PIC 9(4).
       01 THRUST-N                 PIC 9.
       01 CHOICE                   PIC X.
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
           MOVE 1000 TO ALTITUDE-N.
           MOVE 120 TO FUEL-N.
           MOVE ZERO TO SPEED-N TURNS.
           MOVE SPACE TO FINISHED.
           MOVE 'ENTER THRUST FOR THE NEXT TURN'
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
           PERFORM PLAY-TURN THRU TURN-END.
       SCREEN-END.
           EXIT.
       SHOW-BOARD.
           MOVE ALTITUDE-N TO ALT-EDIT.
           MOVE SPEED-N TO SPEED-EDIT.
           MOVE ALT-EDIT TO ALTTXT OF GAME-O.
           MOVE SPEED-EDIT TO VELTXT OF GAME-O.
           MOVE FUEL-N TO FUELTXT OF GAME-O.
           MOVE TURNS TO TIMETXT OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE SPACE TO SEL OF GAME-O.
       PLAY-TURN.
           IF CHOICE IS NOT NUMERIC
               MOVE 'ENTER A DIGIT 0-9' TO STATUS-TEXT
               GO TO TURN-END.
           MOVE CHOICE TO THRUST-N.
           IF THRUST-N > FUEL-N
               MOVE 'NOT ENOUGH FUEL. CHOOSE LESS THRUST'
                   TO STATUS-TEXT
               GO TO TURN-END.
           SUBTRACT THRUST-N FROM FUEL-N.
           COMPUTE SPEED-N = SPEED-N + 3 - THRUST-N.
           SUBTRACT SPEED-N FROM ALTITUDE-N.
           ADD 1 TO TURNS.
           MOVE 'DESCENT IN PROGRESS' TO STATUS-TEXT.
           IF FUEL-N = ZERO
               MOVE 'OUT OF FUEL. ENTER 0' TO STATUS-TEXT.
           IF ALTITUDE-N <= ZERO
               MOVE ZERO TO ALTITUDE-N
               MOVE 'Y' TO FINISHED
               IF SPEED-N <= 5
                   MOVE 'SAFE LANDING! F5=NEW GAME'
                       TO STATUS-TEXT
               ELSE
                   MOVE 'CRASH LANDING. F5=TRY AGAIN'
                       TO STATUS-TEXT
               END-IF.
       TURN-END.
           EXIT.
