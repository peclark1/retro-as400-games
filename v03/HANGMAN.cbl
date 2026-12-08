       IDENTIFICATION DIVISION.
       PROGRAM-ID. HANGMAN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SCREEN-FILE ASSIGN TO WORKSTATION-HANGD
               ORGANIZATION IS TRANSACTION
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SCREEN-FILE.
       01  SCREEN-RECORD.
           COPY DDS-ALL-FORMATS OF HANGD.
       WORKING-STORAGE SECTION.
       01 WORD-LIST.
          02 FILLER                PIC X(12)
              VALUE 'ROCHESTER   '.
          02 FILLER                PIC X(12)
              VALUE 'CARTRIDGE   '.
          02 FILLER                PIC X(12)
              VALUE 'WORKSTATION '.
          02 FILLER                PIC X(12)
              VALUE 'MAINFRAME   '.
          02 FILLER                PIC X(12)
              VALUE 'TERMINAL    '.
          02 FILLER                PIC X(12)
              VALUE 'LIBRARY     '.
          02 FILLER                PIC X(12)
              VALUE 'COMPILER    '.
          02 FILLER                PIC X(12)
              VALUE 'KEYBOARD    '.
          02 FILLER                PIC X(12)
              VALUE 'TWINAX      '.
          02 FILLER                PIC X(12)
              VALUE 'FIRMWARE    '.
          02 FILLER                PIC X(12)
              VALUE 'COMPUTER    '.
          02 FILLER                PIC X(12)
              VALUE 'MICROCODE   '.
       01 WORD-TABLE REDEFINES WORD-LIST.
          02 WORD-ENTRY            PIC X(12) OCCURS 12 TIMES.
       01 SECRET-WORD              PIC X(12).
       01 SECRET-TABLE REDEFINES SECRET-WORD.
          02 SECRET-CHAR           PIC X OCCURS 12 TIMES.
       01 MASK-WORD                PIC X(12).
       01 MASK-TABLE REDEFINES MASK-WORD.
          02 MASK-CHAR             PIC X OCCURS 12 TIMES.
       01 ALPHABET-DATA            PIC X(26)
           VALUE 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
       01 ALPHABET-TABLE REDEFINES ALPHABET-DATA.
          02 LETTER-CHAR           PIC X OCCURS 26 TIMES.
       01 LOWER-DATA               PIC X(26)
           VALUE 'abcdefghijklmnopqrstuvwxyz'.
       01 LOWER-TABLE REDEFINES LOWER-DATA.
          02 LOWER-CHAR            PIC X OCCURS 26 TIMES.
       01 USED-DATA                PIC X(26).
       01 USED-TABLE REDEFINES USED-DATA.
          02 USED-CHAR             PIC X OCCURS 26 TIMES.
       01 WORD-NO                  PIC 99 VALUE ZERO.
       01 REMAINING                PIC 9.
       01 I                        PIC 99.
       01 PICK                     PIC 99.
       01 GUESS-CHAR               PIC X.
       01 FOUND-LETTER             PIC X.
       01 FINISHED                 PIC X.
       01 SCREEN-STATUS            PIC XX.
       01 FAILURE-STATUS           PIC XX.
       01 QUIT-FLAG                PIC X.
       01 STATUS-TEXT              PIC X(60).
       01 ANSWER-TEXT              PIC X(12).
       PROCEDURE DIVISION.
       MAIN-LOGIC.
           MOVE SPACE TO QUIT-FLAG FAILURE-STATUS.
           OPEN I-O SCREEN-FILE.
           IF SCREEN-STATUS NOT = '00'
               DISPLAY 'DISPLAY OPEN ERROR ' SCREEN-STATUS
               STOP RUN.
           MOVE ZERO TO WORD-NO.
           PERFORM NEW-GAME.
           PERFORM SCREEN-TURN THRU SCREEN-END
               UNTIL QUIT-FLAG = 'Y'.
           CLOSE SCREEN-FILE.
           IF FAILURE-STATUS NOT = SPACE
               DISPLAY 'DISPLAY I/O ERROR ' FAILURE-STATUS.
           STOP RUN.
       NEW-GAME.
           ADD 1 TO WORD-NO.
           IF WORD-NO > 12 MOVE 1 TO WORD-NO.
           MOVE WORD-ENTRY(WORD-NO) TO SECRET-WORD.
           MOVE SPACE TO MASK-WORD ANSWER-TEXT FINISHED.
           MOVE ALL '.' TO USED-DATA.
           MOVE 6 TO REMAINING.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 12
               IF SECRET-CHAR(I) NOT = SPACE
                   MOVE '-' TO MASK-CHAR(I)
               END-IF
           END-PERFORM.
           MOVE 'GUESS A LETTER. CATEGORY: COMPUTERS.'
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
           MOVE SEL OF GAME-I TO GUESS-CHAR.
           PERFORM PLAY-TURN THRU TURN-END.
       SCREEN-END.
           EXIT.
       SHOW-BOARD.
           MOVE MASK-WORD TO WORDTXT OF GAME-O.
           MOVE USED-DATA TO USEDTXT OF GAME-O.
           MOVE REMAINING TO LEFTTXT OF GAME-O.
           MOVE STATUS-TEXT TO MSGTXT OF GAME-O.
           MOVE ANSWER-TEXT TO ANSWER OF GAME-O.
           MOVE SPACE TO SEL OF GAME-O.
       PLAY-TURN.
           MOVE ZERO TO PICK.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 26
               IF GUESS-CHAR = LETTER-CHAR(I)
                   OR GUESS-CHAR = LOWER-CHAR(I)
                   MOVE I TO PICK
               END-IF
           END-PERFORM.
           IF PICK = ZERO
               MOVE 'ENTER ONE LETTER A-Z' TO STATUS-TEXT
               GO TO TURN-END.
           IF USED-CHAR(PICK) NOT = '.'
               MOVE 'YOU ALREADY GUESSED THAT LETTER'
                   TO STATUS-TEXT
               GO TO TURN-END.
           MOVE LETTER-CHAR(PICK) TO GUESS-CHAR
               USED-CHAR(PICK).
           MOVE 'N' TO FOUND-LETTER.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 12
               IF SECRET-CHAR(I) = GUESS-CHAR
                   MOVE GUESS-CHAR TO MASK-CHAR(I)
                   MOVE 'Y' TO FOUND-LETTER
               END-IF
           END-PERFORM.
           IF FOUND-LETTER = 'Y'
               MOVE 'GOOD GUESS!' TO STATUS-TEXT
           ELSE
               SUBTRACT 1 FROM REMAINING
               MOVE 'NOT IN THE WORD' TO STATUS-TEXT.
           IF MASK-WORD = SECRET-WORD
               MOVE 'YOU WIN! F5=NEW WORD F3=EXIT'
                   TO STATUS-TEXT
               MOVE 'Y' TO FINISHED.
           IF REMAINING = ZERO
               MOVE SECRET-WORD TO ANSWER-TEXT
               MOVE 'NO GUESSES LEFT. F5=NEW WORD F3=EXIT'
                   TO STATUS-TEXT
               MOVE 'Y' TO FINISHED.
       TURN-END.
           EXIT.
