       IDENTIFICATION DIVISION.
       PROGRAM-ID. TICTAC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-TICTACD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF TICTACD.
       WORKING-STORAGE SECTION.
       01 BOARD-DATA               PIC X(9).
       01 BOARD-TABLE REDEFINES BOARD-DATA.
          02 CELL                  PIC X OCCURS 9 TIMES.
       01 LINE-DATA                PIC X(24)
           VALUE '123456789147258369159357'.
       01 LINE-TABLE REDEFINES LINE-DATA.
          02 WIN-LINE OCCURS 8 TIMES.
             03 POS-A              PIC 9.
             03 POS-B              PIC 9.
             03 POS-C              PIC 9.
       01 CHOICE                   PIC X(8).
       01 N                        PIC 9.
       01 I                        PIC 99.
       01 J                        PIC 99.
       01 A                        PIC 9.
       01 B                        PIC 9.
       01 C                        PIC 9.
       01 PICK                     PIC 9.
       01 MARKER                   PIC X.
       01 WINNER                   PIC X.
       01 MOVES                    PIC 99.
       01 FINISHED                 PIC X.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 COMPUTER-TEXT.
          02 FILLER                PIC X(17)
              VALUE 'COMPUTER CHOOSES '.
          02 COMPUTER-SQUARE       PIC 9.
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
           MOVE '123456789' TO BOARD-DATA.
           MOVE ZERO TO MOVES.
           MOVE SPACE TO WINNER FINISHED.
           MOVE 'CHOOSE AN EMPTY SQUARE. YOU ARE X.'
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
           MOVE SEL OF GAME-I TO CHOICE.
           IF CHOICE = 'Q' OR CHOICE = 'q'
               MOVE 'Y' TO QUIT-FLAG
               GO TO SCREEN-END.
           IF CHOICE = 'N' OR CHOICE = 'n'
               PERFORM NEW-GAME
               GO TO SCREEN-END.
           IF FINISHED = 'Y' GO TO SCREEN-END.
           PERFORM PLAY-TURN THRU TURN-END.
       SCREEN-END.
           EXIT.
       SHOW-BOARD.
           MOVE CELL(1) TO SQ1 OF GAME-O.
           MOVE CELL(2) TO SQ2 OF GAME-O.
           MOVE CELL(3) TO SQ3 OF GAME-O.
           MOVE CELL(4) TO SQ4 OF GAME-O.
           MOVE CELL(5) TO SQ5 OF GAME-O.
           MOVE CELL(6) TO SQ6 OF GAME-O.
           MOVE CELL(7) TO SQ7 OF GAME-O.
           MOVE CELL(8) TO SQ8 OF GAME-O.
           MOVE CELL(9) TO SQ9 OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE SPACE TO SEL OF GAME-O.
       PLAY-TURN.
           IF CHOICE NOT = '1' AND CHOICE NOT = '2'
               AND CHOICE NOT = '3' AND CHOICE NOT = '4'
               AND CHOICE NOT = '5' AND CHOICE NOT = '6'
               AND CHOICE NOT = '7' AND CHOICE NOT = '8'
               AND CHOICE NOT = '9'
               MOVE 'ENTER 1-9, N FOR NEW GAME OR Q TO QUIT'
                   TO STATUS-TEXT
               GO TO TURN-END.
           IF CHOICE = '1' MOVE 1 TO N.
           IF CHOICE = '2' MOVE 2 TO N.
           IF CHOICE = '3' MOVE 3 TO N.
           IF CHOICE = '4' MOVE 4 TO N.
           IF CHOICE = '5' MOVE 5 TO N.
           IF CHOICE = '6' MOVE 6 TO N.
           IF CHOICE = '7' MOVE 7 TO N.
           IF CHOICE = '8' MOVE 8 TO N.
           IF CHOICE = '9' MOVE 9 TO N.
           IF CELL(N) = 'X' OR CELL(N) = 'O'
               MOVE 'THAT SQUARE IS TAKEN' TO STATUS-TEXT
               GO TO TURN-END.
           MOVE 'X' TO CELL(N).
           ADD 1 TO MOVES.
           PERFORM CHECK-WIN.
           IF FINISHED NOT = 'Y'
               PERFORM COMPUTER-MOVE THRU COMPUTER-END
               MOVE 'O' TO CELL(PICK)
               ADD 1 TO MOVES
               MOVE PICK TO COMPUTER-SQUARE
               MOVE COMPUTER-TEXT TO STATUS-TEXT
               PERFORM CHECK-WIN.
           IF WINNER = 'X'
               MOVE 'YOU WIN! F5=NEW GAME F3=EXIT'
                   TO STATUS-TEXT.
           IF WINNER = 'O'
               MOVE 'COMPUTER WINS! F5=NEW GAME F3=EXIT'
                   TO STATUS-TEXT.
           IF WINNER = 'D'
               MOVE 'DRAW GAME! F5=NEW GAME F3=EXIT'
                   TO STATUS-TEXT.
       TURN-END.
           EXIT.
       CHECK-WIN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
               MOVE POS-A(I) TO A
               MOVE POS-B(I) TO B
               MOVE POS-C(I) TO C
               IF CELL(A) = CELL(B) AND CELL(A) = CELL(C)
                   MOVE CELL(A) TO WINNER
                   MOVE 'Y' TO FINISHED
               END-IF
           END-PERFORM.
           IF FINISHED NOT = 'Y' AND MOVES = 9
               MOVE 'D' TO WINNER
               MOVE 'Y' TO FINISHED.
       COMPUTER-MOVE.
           MOVE 0 TO PICK.
           MOVE 'O' TO MARKER.
           PERFORM FIND-TACTIC.
           IF PICK NOT = 0 GO TO COMPUTER-END.
           MOVE 'X' TO MARKER.
           PERFORM FIND-TACTIC.
           IF PICK NOT = 0 GO TO COMPUTER-END.
           IF CELL(5) = '5'
               MOVE 5 TO PICK
               GO TO COMPUTER-END.
           PERFORM VARYING J FROM 1 BY 2 UNTIL J > 9
               IF CELL(J) NOT = 'X' AND CELL(J) NOT = 'O'
                   MOVE J TO PICK
               END-IF
           END-PERFORM.
           IF PICK NOT = 0 GO TO COMPUTER-END.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 9
               IF CELL(J) NOT = 'X' AND CELL(J) NOT = 'O'
                   MOVE J TO PICK
               END-IF
           END-PERFORM.
       COMPUTER-END.
           EXIT.
       FIND-TACTIC.
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I > 8 OR PICK NOT = 0
               MOVE POS-A(I) TO A
               MOVE POS-B(I) TO B
               MOVE POS-C(I) TO C
               IF CELL(A) = MARKER AND CELL(B) = MARKER
                   AND CELL(C) NOT = 'X' AND CELL(C) NOT = 'O'
                   MOVE C TO PICK
               END-IF
               IF CELL(A) = MARKER AND CELL(C) = MARKER
                   AND CELL(B) NOT = 'X' AND CELL(B) NOT = 'O'
                   MOVE B TO PICK
               END-IF
               IF CELL(B) = MARKER AND CELL(C) = MARKER
                   AND CELL(A) NOT = 'X' AND CELL(A) NOT = 'O'
                   MOVE A TO PICK
               END-IF
           END-PERFORM.
