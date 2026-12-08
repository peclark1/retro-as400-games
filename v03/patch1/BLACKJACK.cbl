       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLACKJACK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-BLACKJD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF BLACKJD.
       WORKING-STORAGE SECTION.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 FINISHED                 PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 DECK.
          02 CARD-NO               PIC 99 OCCURS 52 TIMES.
       01 RANK-LIST.
          02 FILLER PIC X(3) VALUE 'A  '.
          02 FILLER PIC X(3) VALUE '2  '.
          02 FILLER PIC X(3) VALUE '3  '.
          02 FILLER PIC X(3) VALUE '4  '.
          02 FILLER PIC X(3) VALUE '5  '.
          02 FILLER PIC X(3) VALUE '6  '.
          02 FILLER PIC X(3) VALUE '7  '.
          02 FILLER PIC X(3) VALUE '8  '.
          02 FILLER PIC X(3) VALUE '9  '.
          02 FILLER PIC X(3) VALUE '10 '.
          02 FILLER PIC X(3) VALUE 'J  '.
          02 FILLER PIC X(3) VALUE 'Q  '.
          02 FILLER PIC X(3) VALUE 'K  '.
       01 RANK-TABLE REDEFINES RANK-LIST.
          02 RANK-TEXT             PIC X(3) OCCURS 13 TIMES.
       01 PLAYER-HAND.
          02 PCARD                 PIC 99 OCCURS 12 TIMES.
       01 DEALER-HAND.
          02 DCARD                 PIC 99 OCCURS 12 TIMES.
       01 PLAYER-DISPLAY.
          02 PSLOT                 PIC X(3) OCCURS 12 TIMES.
       01 DEALER-DISPLAY.
          02 DSLOT                 PIC X(3) OCCURS 12 TIMES.
       01 PCOUNT                   PIC 99.
       01 DCOUNT                   PIC 99.
       01 PTOTAL-N                 PIC 99.
       01 DTOTAL-N                 PIC 99.
       01 TOTAL-N                  PIC 99.
       01 ACES                     PIC 99.
       01 RANK-N                   PIC 99.
       01 CARD-VALUE               PIC 99.
       01 NEXT-CARD                PIC 99.
       01 I                        PIC 99.
       01 J                        PIC 99.
       01 TMP                      PIC 99.
       01 SEED-N                   PIC 9(4) VALUE 137.
       01 WORK-N                   PIC 9(6).
       01 QUOT-N                   PIC 9(6).
       01 WINS                     PIC 999 VALUE ZERO.
       01 LOSSES                   PIC 999 VALUE ZERO.
       01 PUSHES                   PIC 999 VALUE ZERO.
       01 CHOICE                   PIC X.
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           MOVE SPACE TO QUIT-FLAG FAILURE-STATUS.
           OPEN I-O SCREEN-FILE.
           IF SCREEN-STATUS NOT = '00'
               DISPLAY 'DISPLAY OPEN ERROR ' SCREEN-STATUS
               STOP RUN.
           MOVE ZERO TO WINS LOSSES PUSHES.
           MOVE 137 TO SEED-N.
           PERFORM NEW-GAME.
           PERFORM SCREEN-TURN THRU SCREEN-END
               UNTIL QUIT-FLAG = 'Y'.
           CLOSE SCREEN-FILE.
           IF FAILURE-STATUS NOT = SPACE
               DISPLAY 'DISPLAY I/O ERROR ' FAILURE-STATUS.
           STOP RUN.
       NEW-GAME.
           MOVE SPACE TO FINISHED.
           MOVE 1 TO NEXT-CARD RANK-N.
           MOVE ZERO TO PCOUNT DCOUNT.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 52
               MOVE RANK-N TO CARD-NO(I)
               ADD 1 TO RANK-N
               IF RANK-N > 13 MOVE 1 TO RANK-N END-IF
           END-PERFORM.
           PERFORM VARYING I FROM 52 BY -1 UNTIL I < 2
               COMPUTE WORK-N = SEED-N * 17 + 43
               DIVIDE WORK-N BY 997 GIVING QUOT-N
                   REMAINDER SEED-N
               DIVIDE SEED-N BY I GIVING QUOT-N REMAINDER J
               ADD 1 TO J
               MOVE CARD-NO(I) TO TMP
               MOVE CARD-NO(J) TO CARD-NO(I)
               MOVE TMP TO CARD-NO(J)
           END-PERFORM.
           PERFORM PLAYER-DRAW.
           PERFORM DEALER-DRAW.
           PERFORM PLAYER-DRAW.
           PERFORM DEALER-DRAW.
           PERFORM PLAYER-TOTAL.
           PERFORM DEALER-TOTAL.
           MOVE 'HIT OR STAND. PLAY MONEY ONLY.' TO STATUS-TEXT.
           IF PTOTAL-N = 21 OR DTOTAL-N = 21
               PERFORM SETTLE-HAND.
       PLAYER-DRAW.
           ADD 1 TO PCOUNT.
           MOVE CARD-NO(NEXT-CARD) TO PCARD(PCOUNT).
           ADD 1 TO NEXT-CARD.
       DEALER-DRAW.
           ADD 1 TO DCOUNT.
           MOVE CARD-NO(NEXT-CARD) TO DCARD(DCOUNT).
           ADD 1 TO NEXT-CARD.
       CARD-SCORE.
           MOVE RANK-N TO CARD-VALUE.
           IF RANK-N > 10 MOVE 10 TO CARD-VALUE.
           IF RANK-N = 1
               MOVE 11 TO CARD-VALUE
               ADD 1 TO ACES.
           ADD CARD-VALUE TO TOTAL-N.
       ADJUST-ACES.
           PERFORM UNTIL TOTAL-N <= 21 OR ACES = ZERO
               SUBTRACT 10 FROM TOTAL-N
               SUBTRACT 1 FROM ACES
           END-PERFORM.
       PLAYER-TOTAL.
           MOVE ZERO TO TOTAL-N ACES.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > PCOUNT
               MOVE PCARD(I) TO RANK-N
               PERFORM CARD-SCORE
           END-PERFORM.
           PERFORM ADJUST-ACES.
           MOVE TOTAL-N TO PTOTAL-N.
       DEALER-TOTAL.
           MOVE ZERO TO TOTAL-N ACES.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > DCOUNT
               MOVE DCARD(I) TO RANK-N
               PERFORM CARD-SCORE
           END-PERFORM.
           PERFORM ADJUST-ACES.
           MOVE TOTAL-N TO DTOTAL-N.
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
           MOVE SPACE TO PLAYER-DISPLAY DEALER-DISPLAY.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > PCOUNT
               MOVE PCARD(I) TO RANK-N
               MOVE RANK-TEXT(RANK-N) TO PSLOT(I)
           END-PERFORM.
           MOVE DCARD(1) TO RANK-N.
           MOVE RANK-TEXT(RANK-N) TO DSLOT(1).
           MOVE '?? ' TO DSLOT(2).
           MOVE SPACE TO DTOTAL OF GAME-O.
           IF FINISHED = 'Y'
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > DCOUNT
                   MOVE DCARD(I) TO RANK-N
                   MOVE RANK-TEXT(RANK-N) TO DSLOT(I)
               END-PERFORM
               MOVE DTOTAL-N TO DTOTAL OF GAME-O.
           MOVE PLAYER-DISPLAY TO PLAYTXT OF GAME-O.
           MOVE DEALER-DISPLAY TO DEALTXT OF GAME-O.
           MOVE PTOTAL-N TO PTOTAL OF GAME-O.
           MOVE WINS TO WINCNT OF GAME-O.
           MOVE LOSSES TO LOSECNT OF GAME-O.
           MOVE PUSHES TO PUSHCNT OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE SPACE TO SEL OF GAME-O.
       PLAY-TURN.
           IF CHOICE = 'H' OR CHOICE = 'h'
               PERFORM PLAYER-DRAW
               PERFORM PLAYER-TOTAL
               IF PTOTAL-N >= 21
                   PERFORM FINISH-PLAYER
               ELSE
                   MOVE 'HIT OR STAND' TO STATUS-TEXT
               END-IF
               GO TO TURN-END.
           IF CHOICE = 'S' OR CHOICE = 's'
               PERFORM FINISH-PLAYER
               GO TO TURN-END.
           MOVE 'ENTER H OR S' TO STATUS-TEXT.
       TURN-END.
           EXIT.
       FINISH-PLAYER.
           IF PTOTAL-N <= 21
               PERFORM UNTIL DTOTAL-N >= 17
                   PERFORM DEALER-DRAW
                   PERFORM DEALER-TOTAL
               END-PERFORM.
           PERFORM SETTLE-HAND.
       SETTLE-HAND.
           MOVE 'Y' TO FINISHED.
           IF PTOTAL-N > 21
               ADD 1 TO LOSSES
               MOVE 'YOU BUST. F5=NEXT HAND' TO STATUS-TEXT
           ELSE
               IF DTOTAL-N > 21 OR PTOTAL-N > DTOTAL-N
                   ADD 1 TO WINS
                   MOVE 'YOU WIN. F5=NEXT HAND' TO STATUS-TEXT
               ELSE
                   IF PTOTAL-N = DTOTAL-N
                       ADD 1 TO PUSHES
                       MOVE 'PUSH. F5=NEXT HAND' TO STATUS-TEXT
                   ELSE
                       ADD 1 TO LOSSES
                       MOVE 'DEALER WINS. F5=NEXT HAND'
                           TO STATUS-TEXT
                   END-IF
               END-IF
           END-IF.
