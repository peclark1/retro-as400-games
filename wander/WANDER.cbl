       IDENTIFICATION DIVISION.
       PROGRAM-ID. WANDER.
      *****************************************************************
      * WANDER/400 - Peter S. Langston's Wander, a non-deterministic
      * fantasy story tool (1974; C version (c) 1978-1985 P. Langston)
      * ported to OPM COBOL/400 for OS/400 V1R1.
      *
      * A line-for-line port of wand1.c and wand2.c (the 1980 release,
      * github.com/shmup/wander).  The world files are compiled on a
      * host by wander_compile.py into the WORLDS file; everything the
      * C engine does at play time -- its vocabulary, actions decoded
      * as each location is entered, msgfmt variables -- is done here
      * in the same order.  Paragraph names follow the C functions.
      *
      * Copyright (c) 1978-1985 Peter S. Langston; this port is
      * distributed under the GNU GPL version 3, as the release it is
      * translated from is (see LICENSE).
      *
      * V1R1 COBOL/400 limits observed while porting: no data item
      * over 32767 bytes, no reference modification, no INSPECT
      * CONVERTING, no nested subscripts.  Lines tagged 5250 in
      * columns 1-6 are the AS/400 build; lines tagged HOST are the
      * GnuCOBOL test build (tools/wander_build.py selects them).
      *****************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
5250       SELECT WORLD-FILE ASSIGN TO DATABASE-WORLDS
HOST       SELECT WORLD-FILE ASSIGN TO "worlds.rel"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY
               FILE STATUS IS REL-STATUS.
5250       SELECT SAVE-FILE ASSIGN TO DATABASE-WSAVE
HOST       SELECT SAVE-FILE ASSIGN TO "wsave.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SAVE-STATUS.
5250       SELECT SCREEN-FILE ASSIGN TO WORKSTATION-WANDERD
5250           ORGANIZATION IS TRANSACTION
5250           ACCESS MODE IS SEQUENTIAL
5250           FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  WORLD-FILE LABEL RECORDS ARE STANDARD.
       01  WORLD-RECORD.
           02 WR-PREFIX             PIC X(12).
           02 WR-DATA               PIC X(80).
       FD  SAVE-FILE LABEL RECORDS ARE STANDARD.
       01  SAVE-RECORD.
           02 SR-PREFIX             PIC X(12).
           02 SR-DATA               PIC X(80).
5250   FD  SCREEN-FILE.
5250   01  SCREEN-RECORD.
5250       COPY DDS-ALL-FORMATS OF WANDERD.
       WORKING-STORAGE SECTION.
      *---------------------------------------------------------------
      * files
      *---------------------------------------------------------------
       01 REL-KEY                   PIC 9(7).
       01 REL-STATUS                PIC XX.
       01 SAVE-STATUS               PIC XX.
       01 SCREEN-STATUS             PIC XX.
       01 RD-RRN                    PIC 9(7).
       01 TX-RRN                    PIC 9(7).
      * one world record, and its layouts
       01 REC                       PIC X(80).
       01 REC-CHARS REDEFINES REC.
           02 REC-CH                PIC X OCCURS 80 TIMES.
       01 REC-H REDEFINES REC.
           02 FILLER                PIC X.
           02 RH-NAME               PIC X(10).
           02 RH-FIRST              PIC 9(6).
           02 RH-LAST               PIC 9(6).
           02 FILLER                PIC X(57).
       01 REC-I REDEFINES REC.
           02 FILLER                PIC X.
           02 RI-TEXT               PIC 9(7).
           02 FILLER                PIC X(72).
       01 REC-V REDEFINES REC.
           02 FILLER                PIC X.
           02 RV-VAR                PIC 9(3).
           02 RV-SIGN               PIC X.
           02 RV-VALUE              PIC 9(9).
           02 FILLER                PIC X(66).
       01 REC-D REDEFINES REC.
           02 FILLER                PIC X.
           02 RD-SYN                PIC 9.
           02 RD-SIGN               PIC X.
           02 RD-ILOC               PIC 9(5).
           02 RD-FLG                PIC 9(3).
           02 RD-WORD               PIC X(48).
           02 FILLER                PIC X(21).
       01 REC-L REDEFINES REC.
           02 FILLER                PIC X.
           02 RL-LOC                PIC 9(5).
           02 RL-SIGN               PIC X.
           02 RL-STATE              PIC 9(3).
           02 RL-SD                 PIC 9(7).
           02 RL-LD                 PIC 9(7).
           02 RL-ACT                PIC 9(7).
           02 RL-FSD                PIC 9(7).
           02 RL-FLD                PIC 9(7).
           02 FILLER                PIC X(35).
       01 REC-A REDEFINES REC.
           02 FILLER                PIC X.
           02 RA-RK                 PIC X.
           02 RA-SIGN               PIC X.
           02 RA-RLOC               PIC 9(5).
           02 RA-RCONT              PIC 9.
           02 RA-MSG                PIC 9(7).
           02 RA-NF                 PIC 9.
           02 RA-NS                 PIC 9(2).
           02 FILLER                PIC X(61).
       01 REC-F REDEFINES REC.
           02 FILLER                PIC X.
           02 RF-CODE               PIC XX.
           02 RF-NOPS               PIC 9.
           02 FILLER                PIC X(76).
       01 REC-G REDEFINES REC.
           02 FILLER                PIC X.
           02 RG-KIND               PIC X.
           02 RG-VAR                PIC 9.
           02 RG-SIGN               PIC X.
           02 RG-NUM                PIC 9(7).
           02 RG-WORD               PIC X(48).
           02 FILLER                PIC X(21).
       01 REC-S REDEFINES REC.
           02 FILLER                PIC X.
           02 RS-N                  PIC 9.
           02 FILLER                PIC X(78).
       01 REC-K REDEFINES REC.
           02 FILLER                PIC X.
           02 RK-WORD               PIC X(48).
           02 FILLER                PIC X(31).
       01 REC-T REDEFINES REC.
           02 FILLER                PIC X.
           02 RT-FLAG               PIC X.
           02 RT-LEN                PIC 9(2).
           02 RT-TEXT               PIC X(76).
       01 RT-CHARS REDEFINES REC.
           02 FILLER                PIC X(4).
           02 RT-CH                 PIC X OCCURS 76 TIMES.
      * one save record, and its layouts
       01 SREC                      PIC X(80).
       01 SREC-TYPE REDEFINES SREC.
           02 SREC-T                PIC X.
           02 FILLER                PIC X(79).
       01 SREC-H REDEFINES SREC.
           02 FILLER                PIC X.
           02 SH-NAME               PIC X(40).
           02 SH-WORLD              PIC X(10).
           02 SH-TIME               PIC X(24).
           02 FILLER                PIC X(5).
       01 SREC-C REDEFINES SREC.
           02 FILLER                PIC X.
           02 SC-WCOUNT             PIC 9(4).
           02 SC-HISTI              PIC 9(3).
           02 FILLER                PIC X(72).
       01 SREC-V REDEFINES SREC.
           02 FILLER                PIC X.
           02 SV-START              PIC 9(3).
           02 SV-ENTRY OCCURS 6 TIMES.
              03 SV-SIGN            PIC X.
              03 SV-VALUE           PIC 9(10).
           02 FILLER                PIC X(10).
       01 SREC-L REDEFINES SREC.
           02 FILLER                PIC X.
           02 SL-START              PIC 9(4).
           02 SL-ENTRY OCCURS 8 TIMES.
              03 SL-SSIGN           PIC X.
              03 SL-SEEN            PIC 9(3).
              03 SL-TSIGN           PIC X.
              03 SL-STATE           PIC 9(3).
           02 FILLER                PIC X(11).
       01 SREC-W REDEFINES SREC.
           02 FILLER                PIC X.
           02 SW-IDX                PIC 9(4).
           02 SW-USED               PIC X.
           02 SW-SYN                PIC 9(4).
           02 SW-FLG                PIC 9(3).
           02 SW-LSIGN              PIC X.
           02 SW-LOC                PIC 9(5).
           02 SW-WORD               PIC X(48).
           02 FILLER                PIC X(13).
       01 SREC-Y REDEFINES SREC.
           02 FILLER                PIC X.
           02 SY-IDX                PIC 9(3).
           02 SY-TEXT               PIC X(75).
           02 FILLER                PIC X.
      *---------------------------------------------------------------
      * the game state (C globals).  C arrays are 0-based: entry N
      * of a C array is entry N+1 here.
      *---------------------------------------------------------------
      * wrds[]: the vocabulary.  W-COUNT is the index of the last
      * entry in use (wrds[W-COUNT+1].w_word == 0 in the C code).
       01 W-COUNT                   PIC 9(4) COMP-3.
       01 W-MAX                     PIC 9(4) COMP-3 VALUE 600.
       01 WORD-TEXTS.
           02 WT                    PIC X(48) OCCURS 600 TIMES.
       01 WORD-ATTRS.
           02 WA OCCURS 600 TIMES.
              03 WA-USED            PIC X.
              03 WA-SYN             PIC S9(4) COMP-3.
              03 WA-FLG             PIC 9(3) COMP-3.
              03 WA-LOC             PIC S9(5) COMP-3.
      * the action lists: pre 1-33, post 34-134, place 135-199
       01 ACT-TABLE.
           02 ACT OCCURS 199 TIMES.
              03 AW                 PIC S9(4) COMP-3 OCCURS 5 TIMES.
              03 A-RLOC             PIC S9(5) COMP-3.
              03 A-RCONT            PIC 9.
              03 A-MSG              PIC 9(7) COMP-3.
              03 A-NF               PIC 9.
              03 A-FLD OCCURS 8 TIMES.
                 04 AF-T            PIC 9(2) COMP-3.
                 04 AF-X1           PIC 9.
                 04 AF-X2           PIC 9.
                 04 AF-V1           PIC S9(7) COMP-3.
                 04 AF-V2           PIC S9(7) COMP-3.
      * code_act()'s actemp
       01 ACTEMP.
           02 T-RLOC                PIC S9(5) COMP-3.
           02 T-RCONT               PIC 9.
           02 T-MSG                 PIC 9(7) COMP-3.
           02 T-NF                  PIC 9.
           02 T-FLD OCCURS 8 TIMES.
              03 TF-T               PIC 9(2) COMP-3.
              03 TF-X1              PIC 9.
              03 TF-X2              PIC 9.
              03 TF-V1              PIC S9(7) COMP-3.
              03 TF-V2              PIC S9(7) COMP-3.
      * ndx[]: the location index
       01 N-COUNT                   PIC 9(4) COMP-3.
       01 NDX-TABLE.
           02 NX OCCURS 768 TIMES.
              03 NX-LOC             PIC S9(5) COMP-3.
              03 NX-STATE           PIC S9(3) COMP-3.
              03 NX-SD              PIC 9(7) COMP-3.
              03 NX-LD              PIC 9(7) COMP-3.
              03 NX-ACT             PIC 9(7) COMP-3.
              03 NX-FSD             PIC 9(7) COMP-3.
              03 NX-FLD             PIC 9(7) COMP-3.
      * locseen[], locstate[] (C chars), var[]
       01 LOC-TABLE.
           02 LSEEN                 PIC S9(3) COMP-3 OCCURS 1024 TIMES.
           02 LSTATE                PIC S9(3) COMP-3 OCCURS 1024 TIMES.
       01 VAR-TABLE.
           02 VAR                   PIC S9(9) COMP-3 OCCURS 128 TIMES.
      * the special variables (C index + 1)
      *   101 CUR_LOC   102 PREV_LOC  103-107 INP_W1-5  108 INP_WC
      *   109 NUM_CARRY 110 MAX_CARRY 111-117 NOW_YEAR..NOW_SEC
      *   118 NOW_ET    119 BREVITY   120 LOC_VIEW  121 OBJ_VIEW
      *   122 INP_N1    123 INP_N2    124 NUM_MOVES 125 NUM_PLACES
       01 SPVAR-NAMES.
           02 FILLER PIC X(10) VALUE "CUR_LOC".
           02 FILLER PIC X(10) VALUE "PREV_LOC".
           02 FILLER PIC X(10) VALUE "INP_W1".
           02 FILLER PIC X(10) VALUE "INP_W2".
           02 FILLER PIC X(10) VALUE "INP_W3".
           02 FILLER PIC X(10) VALUE "INP_W4".
           02 FILLER PIC X(10) VALUE "INP_W5".
           02 FILLER PIC X(10) VALUE "INP_WC".
           02 FILLER PIC X(10) VALUE "NUM_CARRY".
           02 FILLER PIC X(10) VALUE "MAX_CARRY".
           02 FILLER PIC X(10) VALUE "NOW_YEAR".
           02 FILLER PIC X(10) VALUE "NOW_MONTH".
           02 FILLER PIC X(10) VALUE "NOW_DOM".
           02 FILLER PIC X(10) VALUE "NOW_DOW".
           02 FILLER PIC X(10) VALUE "NOW_HOUR".
           02 FILLER PIC X(10) VALUE "NOW_MIN".
           02 FILLER PIC X(10) VALUE "NOW_SEC".
           02 FILLER PIC X(10) VALUE "NOW_ET".
           02 FILLER PIC X(10) VALUE "BREVITY".
           02 FILLER PIC X(10) VALUE "LOC_VIEW".
           02 FILLER PIC X(10) VALUE "OBJ_VIEW".
           02 FILLER PIC X(10) VALUE "INP_N1".
           02 FILLER PIC X(10) VALUE "INP_N2".
           02 FILLER PIC X(10) VALUE "NUM_MOVES".
           02 FILLER PIC X(10) VALUE "NUM_PLACES".
       01 SPVAR-TABLE REDEFINES SPVAR-NAMES.
           02 SPV-NAME              PIC X(10) OCCURS 25 TIMES.
      * the built-in vocabulary (wandglb.c), with synonym flags
       01 BUILTIN-WORDS.
           02 FILLER PIC X(11) VALUE "0drop".
           02 FILLER PIC X(11) VALUE "0inventory".
           02 FILLER PIC X(11) VALUE "0quit".
           02 FILLER PIC X(11) VALUE "0save".
           02 FILLER PIC X(11) VALUE "0take".
           02 FILLER PIC X(11) VALUE "1pick".
           02 FILLER PIC X(11) VALUE "0restore".
           02 FILLER PIC X(11) VALUE "0look".
           02 FILLER PIC X(11) VALUE "0initialize".
           02 FILLER PIC X(11) VALUE "0history".
           02 FILLER PIC X(11) VALUE "0north".
           02 FILLER PIC X(11) VALUE "1n".
           02 FILLER PIC X(11) VALUE "0south".
           02 FILLER PIC X(11) VALUE "1s".
           02 FILLER PIC X(11) VALUE "0east".
           02 FILLER PIC X(11) VALUE "1e".
           02 FILLER PIC X(11) VALUE "0west".
           02 FILLER PIC X(11) VALUE "1w".
           02 FILLER PIC X(11) VALUE "0up".
           02 FILLER PIC X(11) VALUE "1u".
           02 FILLER PIC X(11) VALUE "0down".
           02 FILLER PIC X(11) VALUE "1d".
           02 FILLER PIC X(11) VALUE "0northeast".
           02 FILLER PIC X(11) VALUE "1ne".
           02 FILLER PIC X(11) VALUE "0southeast".
           02 FILLER PIC X(11) VALUE "1se".
           02 FILLER PIC X(11) VALUE "0southwest".
           02 FILLER PIC X(11) VALUE "1sw".
           02 FILLER PIC X(11) VALUE "0northwest".
           02 FILLER PIC X(11) VALUE "1nw".
           02 FILLER PIC X(11) VALUE "0~snoop".
           02 FILLER PIC X(11) VALUE "0~goto".
           02 FILLER PIC X(11) VALUE "0~vars".
           02 FILLER PIC X(11) VALUE "0~version".
           02 FILLER PIC X(11) VALUE "0*".
           02 FILLER PIC X(11) VALUE "0N1".
           02 FILLER PIC X(11) VALUE "0N2".
           02 FILLER PIC X(11) VALUE "0all".
       01 BUILTIN-TABLE REDEFINES BUILTIN-WORDS.
           02 BW OCCURS 38 TIMES.
              03 BW-SYN             PIC 9.
              03 BW-WORD            PIC X(10).
      * word indices fixed by the built-in vocabulary (setup())
      *   1 drop  2 inventory  3 quit  4 save  5 take  7 restore
      *   8 look  10 history  31 ~snoop  32 ~goto  33 ~vars
      *   34 ~version  35 *  36 N1  37 N2  38 all;  "init" is not
      *   a word, so vrbinit is -1 and initialize never runs.
      * history[] and the place cache
       01 HIST-TABLE.
           02 HIST                  PIC X(75) OCCURS 128 TIMES.
       01 HISTI                     PIC 9(3) COMP-3.
       01 PLACE-VALID               PIC X.
       01 PLACE-LOC                 PIC S9(5) COMP-3.
       01 PLACE-STATE               PIC S9(3) COMP-3.
       01 PLACE-SD                  PIC 9(7) COMP-3.
       01 PLACE-LD                  PIC 9(7) COMP-3.
       01 LOCVIEW                   PIC S9(9) COMP-3.
       01 LV-SD                     PIC 9(7) COMP-3.
       01 LV-LD                     PIC 9(7) COMP-3.
       01 INWRD-TABLE.
           02 INWRD                 PIC X(48) OCCURS 6 TIMES.
       01 RAND-X                    PIC S9(18) COMP-3.
       01 WORLD-NAME                PIC X(10).
       01 WORLD-FIRST               PIC 9(7).
       01 WORLD-LAST                PIC 9(7).
       01 QUIT-NOW                  PIC X.
       01 INTRO-WANTED              PIC X.
      * carry_out() / check_act() results, as flags
       01 CO-FLAGS.
           02 CO-RECOG              PIC X.
           02 CO-DONE               PIC X.
           02 CO-DESC               PIC X.
           02 CO-NDOBJ              PIC X.
           02 CO-COMPLETE           PIC X.
       01 CA-FLAGS.
           02 CA-RECOG              PIC X.
           02 CA-DONE               PIC X.
           02 CA-DESC               PIC X.
           02 CA-NDOBJ              PIC X.
           02 CA-COMPLETE           PIC X.
       01 TA-FLAGS.
           02 TA-RECOG              PIC X.
           02 TA-DONE               PIC X.
           02 TA-DESC               PIC X.
           02 TA-NDOBJ              PIC X.
           02 TA-COMPLETE           PIC X.
       01 MAIN-DESC                 PIC X.
      *---------------------------------------------------------------
      * work fields
      *---------------------------------------------------------------
       01 I                         PIC S9(5) COMP-3.
       01 J                         PIC S9(5) COMP-3.
       01 K                         PIC S9(5) COMP-3.
       01 IX                        PIC S9(9) COMP-3.
       01 AP                        PIC S9(5) COMP-3.
       01 CA-AP                     PIC S9(5) COMP-3.
       01 OO-K                      PIC S9(5) COMP-3.
       01 OO-J                      PIC S9(5) COMP-3.
       01 NE-K                      PIC S9(5) COMP-3.
       01 SC-K                      PIC S9(5) COMP-3.
       01 SC-J                      PIC S9(5) COMP-3.
       01 CA-I                      PIC S9(5) COMP-3.
       01 CA-F                      PIC S9(5) COMP-3.
       01 CA-W                      PIC S9(5) COMP-3.
       01 CA-T                      PIC 9(2) COMP-3.
       01 CA-FAIL                   PIC X.
       01 CO-AP                     PIC S9(5) COMP-3.
       01 F1V                       PIC S9(9) COMP-3.
       01 F2V                       PIC S9(9) COMP-3.
       01 TA-I                      PIC S9(5) COMP-3.
       01 TA-V                      PIC S9(5) COMP-3.
       01 TA-LOC                    PIC S9(5) COMP-3.
       01 TA-GO                     PIC X.
       01 BEFORE-LOC                PIC S9(9) COMP-3.
       01 NUM-A                     PIC S9(9) COMP-3.
       01 NUM-B                     PIC S9(9) COMP-3.
       01 NUM-Q                     PIC S9(18) COMP-3.
       01 NUM-R                     PIC S9(18) COMP-3.
       01 BIG-A                     PIC S9(18) COMP-3.
       01 BIG-B                     PIC S9(18) COMP-3.
       01 OBJ-I                     PIC S9(5) COMP-3.
       01 OBJ-L                     PIC S9(9) COMP-3.
       01 OBJ-AT                    PIC X.
       01 CHAR-V                    PIC S9(9) COMP-3.
       01 GL-LOC                    PIC S9(9) COMP-3.
       01 GL-STATE                  PIC S9(9) COMP-3.
       01 GL-FOUND                  PIC S9(5) COMP-3.
       01 PL-LOC                    PIC S9(9) COMP-3.
       01 PL-STATE                  PIC S9(9) COMP-3.
       01 PL-SD                     PIC 9(7) COMP-3.
       01 PL-LD                     PIC 9(7) COMP-3.
       01 PL-SEEN                   PIC S9(9) COMP-3.
       01 PL-DONE                   PIC X.
       01 CNT                       PIC S9(5) COMP-3.
       01 LASTRW                    PIC S9(5) COMP-3.
       01 NUMNUMS                   PIC 9 COMP-3.
       01 NW                        PIC 9 COMP-3.
       01 WP-POS                    PIC S9(5) COMP-3.
       01 WP-STOP                   PIC X.
       01 WP-END                    PIC X.
       01 WP-W-TABLE.
           02 WP-W                  PIC S9(5) COMP-3 OCCURS 5 TIMES.
       01 LIST-END                  PIC X.
       01 OP-COUNT                  PIC 9 COMP-3.
       01 OP-TABLE.
           02 OP-VAL                PIC S9(9) COMP-3 OCCURS 6 TIMES.
           02 OP-VAR                PIC 9 OCCURS 6 TIMES.
       01 OP-CODE                   PIC XX.
       01 SET-N                     PIC 9 COMP-3.
       01 SET-I                     PIC 9 COMP-3.
       01 NF-I                      PIC 9 COMP-3.
       01 NS-I                      PIC 9(2) COMP-3.
       01 G-I                       PIC 9 COMP-3.
      * a word being looked up or added: wrdadd(), which()
       01 WK-WORD                   PIC X(48).
       01 WK-CHARS REDEFINES WK-WORD.
           02 WK-CH                 PIC X OCCURS 48 TIMES.
       01 WK-LEN                    PIC S9(5) COMP-3.
       01 WK-SYN                    PIC S9(5) COMP-3.
       01 WK-ILOC                   PIC S9(9) COMP-3.
       01 WK-FLG                    PIC 9(3) COMP-3.
       01 WK-RESULT                 PIC S9(5) COMP-3.
       01 WK-SPV                    PIC X(10).
       01 WK-SPRESULT               PIC S9(5) COMP-3.
      * flags of a word: FB-* from FB-FLG
       01 FB-FLG                    PIC 9(3) COMP-3.
       01 FB-REST                   PIC 9(3) COMP-3.
       01 FB-SING                   PIC X.
       01 FB-PLUR                   PIC X.
       01 FB-NOART                  PIC X.
       01 FB-ASIS                   PIC X.
       01 FB-DONLY                  PIC X.
      * objdesc()
       01 OD-PRE-MODE               PIC 9.
       01 OD-ART-MODE               PIC 9.
       01 OD-PRE                    PIC X(40).
       01 OD-PRE-LEN                PIC S9(5) COMP-3.
       01 OD-ART                    PIC X(10).
       01 OD-ART-LEN                PIC S9(5) COMP-3.
       01 OD-POST                   PIC X(10).
       01 OD-POST-LEN               PIC S9(5) COMP-3.
       01 OD-W                      PIC S9(5) COMP-3.
       01 OD-CLASS                  PIC 9.
       01 OD-FIRST                  PIC X.
       01 OD-LAST                   PIC X.
       01 OD-BUF                    PIC X(200).
       01 OD-CHARS REDEFINES OD-BUF.
           02 OD-CH                 PIC X OCCURS 200 TIMES.
       01 OD-LEN                    PIC S9(5) COMP-3.
       01 CPY-SRC                   PIC X(48).
       01 CPY-CHARS REDEFINES CPY-SRC.
           02 CPY-CH                PIC X OCCURS 48 TIMES.
       01 CPY-LEN                   PIC S9(5) COMP-3.
      * text buffers: a text item, and the same after msgfmt()
      * (LOW-VALUE marks a newline in both)
       01 PT-ID                     PIC 9(7).
       01 PT-NL                     PIC X.
       01 MSG-BUF.
           02 MSG-CH                PIC X OCCURS 4096 TIMES.
       01 MSG-LEN                   PIC S9(5) COMP-3.
       01 FMT-BUF.
           02 FMT-CH                PIC X OCCURS 4096 TIMES.
       01 FMT-LEN                   PIC S9(5) COMP-3.
       01 MF-I                      PIC S9(5) COMP-3.
       01 MF-C                      PIC X.
       01 MF-DONE                   PIC X.
      * the output line (printf)
       01 OUT-LINE.
           02 OUT-CH                PIC X OCCURS 600 TIMES.
       01 OUT-LEN                   PIC S9(5) COMP-3.
       01 OC-C                      PIC X.
       01 STR-BUF                   PIC X(100).
       01 STR-CHARS REDEFINES STR-BUF.
           02 STR-CH                PIC X OCCURS 100 TIMES.
       01 STR-LEN                   PIC S9(5) COMP-3.
       01 STR-I                     PIC S9(5) COMP-3.
       01 NUM-OUT                   PIC S9(9) COMP-3.
       01 NUM-EDIT                  PIC -(9)9.
       01 NUM-EDIT-X REDEFINES NUM-EDIT.
           02 NUM-EDIT-CH           PIC X OCCURS 10 TIMES.
       01 NUM-WIDTH                 PIC 9(2) COMP-3.
      * user input: the raw line, the line as getlin() makes it, and
      * the current command (getcom())
       01 RAW-INPUT                 PIC X(80).
       01 RAW-CHARS REDEFINES RAW-INPUT.
           02 RAW-CH                PIC X OCCURS 80 TIMES.
       01 RAW-LEN                   PIC S9(5) COMP-3.
       01 LINE-BUF                  PIC X(80).
       01 LINE-CHARS REDEFINES LINE-BUF.
           02 LINE-CH               PIC X OCCURS 80 TIMES.
       01 LINE-LEN                  PIC S9(5) COMP-3.
       01 LINE-POS                  PIC S9(5) COMP-3.
       01 LINE-PENDING              PIC X.
       01 IN-QUOTE                  PIC X.
       01 IN-ESC                    PIC X.
       01 IN-C                      PIC X.
       01 COM-BUF                   PIC X(80).
       01 COM-CHARS REDEFINES COM-BUF.
           02 COM-CH                PIC X OCCURS 80 TIMES.
       01 COM-LEN                   PIC S9(5) COMP-3.
       01 REST-POS                  PIC S9(5) COMP-3.
       01 ARG-BUF                   PIC X(80).
       01 ARG-CHARS REDEFINES ARG-BUF.
           02 ARG-CH                PIC X OCCURS 80 TIMES.
       01 ARG-LEN                   PIC S9(5) COMP-3.
       01 ATOI-BUF                  PIC X(48).
       01 ATOI-CHARS REDEFINES ATOI-BUF.
           02 ATOI-CH               PIC X OCCURS 48 TIMES.
       01 ATOI-LEN                  PIC S9(5) COMP-3.
       01 ATOI-POS                  PIC S9(5) COMP-3.
       01 ATOI-VAL                  PIC S9(9) COMP-3.
       01 ATOI-NEG                  PIC X.
       01 ATOI-DIG                  PIC 9.
      * clock
       01 TODAY                     PIC 9(6).
       01 TODAY-R REDEFINES TODAY.
           02 TD-YY                 PIC 99.
           02 TD-MM                 PIC 99.
           02 TD-DD                 PIC 99.
       01 NOW-TIME                  PIC 9(8).
       01 NOW-TIME-R REDEFINES NOW-TIME.
           02 NT-HH                 PIC 99.
           02 NT-MI                 PIC 99.
           02 NT-SS                 PIC 99.
           02 NT-HS                 PIC 99.
       01 T-YEAR                    PIC 9(4) COMP-3.
       01 T-DOW                     PIC 9 COMP-3.
       01 T-SECS                    PIC S9(9) COMP-3.
       01 T-THEN                    PIC S9(9) COMP-3.
       01 Z-Y                       PIC S9(5) COMP-3.
       01 Z-M                       PIC S9(5) COMP-3.
       01 Z-K                       PIC S9(5) COMP-3.
       01 Z-J                       PIC S9(5) COMP-3.
       01 Z-H                       PIC S9(9) COMP-3.
       01 DOW-NAMES                 PIC X(21)
           VALUE "SunMonTueWedThuFriSat".
       01 DOW-TABLE REDEFINES DOW-NAMES.
           02 DOW-NAME              PIC X(3) OCCURS 7 TIMES.
       01 MON-NAMES                 PIC X(36)
           VALUE "JanFebMarAprMayJunJulAugSepOctNovDec".
       01 MON-TABLE REDEFINES MON-NAMES.
           02 MON-NAME              PIC X(3) OCCURS 12 TIMES.
       01 CTIME-BUF.
           02 CT-DOW                PIC X(3).
           02 FILLER                PIC X VALUE SPACE.
           02 CT-MON                PIC X(3).
           02 FILLER                PIC X VALUE SPACE.
           02 CT-DD                 PIC Z9.
           02 FILLER                PIC X VALUE SPACE.
           02 CT-HH                 PIC 99.
           02 FILLER                PIC X VALUE ":".
           02 CT-MI                 PIC 99.
           02 FILLER                PIC X VALUE ":".
           02 CT-SS                 PIC 99.
           02 FILLER                PIC X VALUE SPACE.
           02 CT-YYYY               PIC 9(4).
      * save/restore
       01 SAVE-NAME                 PIC X(40).
       01 SAVE-NAME-CHARS REDEFINES SAVE-NAME.
           02 SAVE-NAME-CH          PIC X OCCURS 40 TIMES.
       01 SAVE-NAME-LEN             PIC S9(5) COMP-3.
       01 SAVE-OK                   PIC X.
       01 SAVE-EOF                  PIC X.
      * the screen (5250 build)
       01 SCR-TABLE.
           02 SCR-L                 PIC X(79) OCCURS 22 TIMES.
       01 SCR-NEW                   PIC S9(5) COMP-3.
       01 SCR-INFO                  PIC X(78).
       01 SCR-F3                    PIC X.
       01 PIECE                     PIC X(79).
       01 PIECE-CHARS REDEFINES PIECE.
           02 PIECE-CH              PIC X OCCURS 79 TIMES.
       01 PC-LEN                    PIC S9(5) COMP-3.
       01 WRAP-POS                  PIC S9(5) COMP-3.
       01 WRAP-END                  PIC S9(5) COMP-3.
       01 WRAP-CUT                  PIC S9(5) COMP-3.
       01 EXP-LINE.
           02 EXP-CH                PIC X OCCURS 700 TIMES.
       01 EXP-LEN                   PIC S9(5) COMP-3.
HOST   01 TAB-CHAR                  PIC X VALUE X"09".
HOST   01 HOST-EOF                  PIC X VALUE "N".
HOST   01 HOST-MARK                 PIC X(8).
5250   LINKAGE SECTION.
5250   01 PARM-WORLD                PIC X(10).
5250   PROCEDURE DIVISION USING PARM-WORLD.
HOST   PROCEDURE DIVISION.
      *===============================================================
      * main()
      *===============================================================
       MAIN-LOGIC.
           PERFORM START-UP THRU START-UP-EXIT.
           PERFORM MAIN-TURN THRU MAIN-TURN-EXIT
               UNTIL QUIT-NOW = "Y".
           PERFORM SHUT-DOWN.
           STOP RUN.
       MAIN-TURN.
           IF MAIN-DESC = "Y"
               PERFORM PRLOC THRU PRLOC-EXIT.
           IF QUIT-NOW = "Y" GO TO MAIN-TURN-EXIT.
           PERFORM GET-COMMAND THRU GET-COMMAND-EXIT.
           IF QUIT-NOW = "Y" GO TO MAIN-TURN-EXIT.
           PERFORM BOSWELL.
           PERFORM UPDATE-TIME.
           MOVE VAR(101) TO BEFORE-LOC.
           PERFORM CARRY-OUT.
           IF QUIT-NOW = "Y" GO TO MAIN-TURN-EXIT.
           IF VAR(101) NOT = BEFORE-LOC
               MOVE BEFORE-LOC TO VAR(102).
           MOVE CO-DESC TO MAIN-DESC.
           IF MAIN-DESC = "Y"
               ADD 1 TO VAR(124).
       MAIN-TURN-EXIT.
           EXIT.
      *---------------------------------------------------------------
      * setup()
      *---------------------------------------------------------------
       START-UP.
           MOVE "N" TO QUIT-NOW SCR-F3.
           MOVE ZERO TO OUT-LEN SCR-NEW HISTI LOCVIEW RAND-X.
           MOVE "N" TO LINE-PENDING PLACE-VALID.
           MOVE SPACES TO SCR-TABLE.
5250       OPEN I-O SCREEN-FILE.
5250       IF SCREEN-STATUS NOT = "00"
5250           DISPLAY "WANDER: display file open error " SCREEN-STATUS
5250           STOP RUN.
           OPEN INPUT WORLD-FILE.
           IF REL-STATUS NOT = "00"
               MOVE "Can't open the WORLDS file" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               MOVE "Y" TO QUIT-NOW
               GO TO START-UP-EXIT.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 128
               MOVE ZERO TO VAR(I)
               MOVE SPACES TO HIST(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 1024
               MOVE ZERO TO LSEEN(I) LSTATE(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE SPACES TO INWRD(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 199
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
                   MOVE ZERO TO AW(I, J)
               END-PERFORM
               MOVE ZERO TO A-RLOC(I) A-RCONT(I) A-MSG(I) A-NF(I)
           END-PERFORM.
           MOVE 1 TO VAR(101) VAR(102).
           MOVE ZERO TO VAR(109).
           MOVE 8 TO VAR(110).
           MOVE 5 TO VAR(119).
           PERFORM INIT-WORDS.
5250       MOVE PARM-WORLD TO WORLD-NAME.
HOST       ACCEPT WORLD-NAME FROM ENVIRONMENT "WANDER_WORLD".
HOST       ACCEPT HOST-MARK FROM ENVIRONMENT "WANDER_MARK".
           IF WORLD-NAME = SPACES
               MOVE "A3" TO WORLD-NAME.
           INSPECT WORLD-NAME REPLACING
               ALL "a" BY "A" ALL "b" BY "B" ALL "c" BY "C"
               ALL "d" BY "D" ALL "e" BY "E" ALL "f" BY "F"
               ALL "g" BY "G" ALL "h" BY "H" ALL "i" BY "I"
               ALL "j" BY "J" ALL "k" BY "K" ALL "l" BY "L"
               ALL "m" BY "M" ALL "n" BY "N" ALL "o" BY "O"
               ALL "p" BY "P" ALL "q" BY "Q" ALL "r" BY "R"
               ALL "s" BY "S" ALL "t" BY "T" ALL "u" BY "U"
               ALL "v" BY "V" ALL "w" BY "W" ALL "x" BY "X"
               ALL "y" BY "Y" ALL "z" BY "Z".
           MOVE "Y" TO INTRO-WANTED.
           PERFORM LOAD-WORLD THRU LOAD-WORLD-EXIT.
           MOVE ZERO TO RAND-X.
           MOVE "Y" TO MAIN-DESC.
           PERFORM READ-CLOCK.
           MOVE T-SECS TO T-THEN.
       START-UP-EXIT.
           EXIT.
       INIT-WORDS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 600
               MOVE SPACES TO WT(I)
               MOVE "N" TO WA-USED(I)
               MOVE ZERO TO WA-SYN(I) WA-FLG(I) WA-LOC(I)
           END-PERFORM.
           MOVE 1 TO LASTRW.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 38
               MOVE BW-WORD(I) TO WT(I)
               MOVE "Y" TO WA-USED(I)
               IF BW-SYN(I) = 1
                   MOVE LASTRW TO WA-SYN(I)
               ELSE
                   MOVE I TO LASTRW
               END-IF
           END-PERFORM.
           MOVE 38 TO W-COUNT.
       SHUT-DOWN.
           IF OUT-LEN > 0
               PERFORM OUT-NEWLINE.
5250       IF SCR-F3 = "N"
5250           MOVE "Wander has ended.  Press Enter." TO SCR-INFO
5250           PERFORM SCREEN-SHOW.
5250       CLOSE SCREEN-FILE.
           CLOSE WORLD-FILE.
      *---------------------------------------------------------------
      * get_files(): the world's .misc part, then its index
      *---------------------------------------------------------------
       LOAD-WORLD.
           MOVE ZERO TO WORLD-FIRST.
           MOVE 1 TO RD-RRN.
           PERFORM READ-REC.
           PERFORM UNTIL REC-CH(1) NOT = "H" OR WORLD-FIRST > 0
               IF RH-NAME = WORLD-NAME
                   MOVE RH-FIRST TO WORLD-FIRST
                   MOVE RH-LAST TO WORLD-LAST
               ELSE
                   PERFORM READ-NEXT
               END-IF
           END-PERFORM.
           IF WORLD-FIRST = 0
               MOVE "Can't open miscfile " TO STR-BUF
               MOVE 20 TO STR-LEN
               PERFORM OUT-STR
               MOVE WORLD-NAME TO STR-BUF
               PERFORM OUT-TRIM
               MOVE ".misc: No such world" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               MOVE "Y" TO QUIT-NOW
               GO TO LOAD-WORLD-EXIT.
           MOVE WORLD-FIRST TO RD-RRN.
           MOVE ZERO TO N-COUNT LASTRW.
           PERFORM READ-REC.
           PERFORM LOAD-ONE UNTIL REC-CH(1) = "W" OR QUIT-NOW = "Y".
       LOAD-WORLD-EXIT.
           EXIT.
       LOAD-ONE.
           IF REC-CH(1) = "I"
               IF INTRO-WANTED = "Y"
                   MOVE RI-TEXT TO PT-ID
                   MOVE "N" TO PT-NL
                   PERFORM PRINT-TEXT
               END-IF
           END-IF.
           IF REC-CH(1) = "P"
               MOVE 1 TO AP
               PERFORM CODE-ACT-LIST.
           IF REC-CH(1) = "O"
               MOVE 34 TO AP
               PERFORM CODE-ACT-LIST.
           IF REC-CH(1) = "V"
               COMPUTE IX = RV-VAR + 1
               MOVE RV-VALUE TO VAR(IX)
               IF RV-SIGN = "-"
                   COMPUTE VAR(IX) = 0 - VAR(IX)
               END-IF
           END-IF.
           IF REC-CH(1) = "B"
               MOVE ZERO TO LASTRW.
           IF REC-CH(1) = "D"
               PERFORM LOAD-WORD.
           IF REC-CH(1) = "L"
               PERFORM LOAD-INDEX.
           PERFORM READ-NEXT.
      * a words-section line: wrdadd() with its synonym and location
       LOAD-WORD.
           MOVE RD-WORD TO WK-WORD.
           MOVE ZERO TO WK-SYN.
           IF RD-SYN = 1
               MOVE LASTRW TO WK-SYN.
           MOVE RD-ILOC TO WK-ILOC.
           IF RD-SIGN = "-"
               COMPUTE WK-ILOC = 0 - WK-ILOC.
           MOVE RD-FLG TO WK-FLG.
           PERFORM WRDADD.
           IF WK-SYN NOT = 0
               MOVE WK-SYN TO LASTRW
           ELSE
               MOVE WK-RESULT TO LASTRW.
           IF WK-ILOC < 0
               ADD 1 TO VAR(109).
       LOAD-INDEX.
           ADD 1 TO N-COUNT.
           MOVE RL-LOC TO NX-LOC(N-COUNT).
           MOVE RL-STATE TO NX-STATE(N-COUNT).
           IF RL-SIGN = "-"
               COMPUTE NX-STATE(N-COUNT) = 0 - NX-STATE(N-COUNT).
           MOVE RL-SD TO NX-SD(N-COUNT).
           MOVE RL-LD TO NX-LD(N-COUNT).
           MOVE RL-ACT TO NX-ACT(N-COUNT).
           MOVE RL-FSD TO NX-FSD(N-COUNT).
           MOVE RL-FLD TO NX-FLD(N-COUNT).
      *---------------------------------------------------------------
      * reading the WORLDS file by relative record number
      *---------------------------------------------------------------
       READ-REC.
           MOVE RD-RRN TO REL-KEY.
           READ WORLD-FILE
               INVALID KEY MOVE "W" TO WR-DATA.
           MOVE WR-DATA TO REC.
       READ-NEXT.
           ADD 1 TO RD-RRN.
           PERFORM READ-REC.
       READ-TEXT-REC.
           MOVE TX-RRN TO REL-KEY.
           READ WORLD-FILE
               INVALID KEY MOVE "W" TO WR-DATA.
           MOVE WR-DATA TO REC.
      *---------------------------------------------------------------
      * code_act(): decode the actions from RD-RRN+1 up to an E
      * record into the list slots from AP; ends the list after them
      *---------------------------------------------------------------
      * (as in C, the list is ended only by an action decoded: a
      * location with no actions keeps the last place's actions)
       CODE-ACT-LIST.
           PERFORM READ-NEXT.
           IF REC-CH(1) = "A"
               PERFORM CODE-ACT UNTIL REC-CH(1) NOT = "A"
               MOVE ZERO TO AW(AP, 1).
           IF AP > 199
               MOVE 199 TO AP.
       CODE-ACT.
           MOVE RA-RLOC TO T-RLOC.
           IF RA-SIGN = "-"
               COMPUTE T-RLOC = 0 - T-RLOC.
           IF RA-RK = "V"
               COMPUTE IX = T-RLOC + 1
               IF IX > 0 AND IX < 129
                   MOVE VAR(IX) TO T-RLOC
               ELSE
                   MOVE ZERO TO T-RLOC
               END-IF
           END-IF.
           MOVE RA-RCONT TO T-RCONT.
           MOVE RA-MSG TO T-MSG.
           MOVE ZERO TO T-NF.
           MOVE RA-NF TO CNT.
           MOVE RA-NS TO NS-I.
           PERFORM VARYING NF-I FROM 1 BY 1 UNTIL NF-I > CNT
               PERFORM READ-NEXT
               IF REC-CH(1) = "U"
                   MOVE RI-TEXT TO PT-ID
                   MOVE "Y" TO PT-NL
                   PERFORM PRINT-TEXT
               ELSE
                   PERFORM CODE-FIELD
               END-IF
           END-PERFORM.
           PERFORM CODE-WORDSET NS-I TIMES.
           PERFORM READ-NEXT.
      * one F record and its operands
       CODE-FIELD.
           MOVE RF-CODE TO OP-CODE.
           MOVE RF-NOPS TO OP-COUNT.
           MOVE ZERO TO OP-VAL(2) OP-VAR(1) OP-VAR(2).
           PERFORM VARYING G-I FROM 1 BY 1 UNTIL G-I > OP-COUNT
               PERFORM READ-NEXT
               MOVE RG-NUM TO OP-VAL(G-I)
               IF RG-SIGN = "-"
                   COMPUTE OP-VAL(G-I) = 0 - OP-VAL(G-I)
               END-IF
               MOVE RG-VAR TO OP-VAR(G-I)
               IF RG-KIND = "W"
                   MOVE RG-WORD TO WK-WORD
                   MOVE ZERO TO WK-SYN WK-ILOC WK-FLG
                   PERFORM WRDADD
                   MOVE WK-RESULT TO OP-VAL(G-I)
               END-IF
           END-PERFORM.
           ADD 1 TO T-NF.
           MOVE OP-VAL(1) TO TF-V1(T-NF).
           MOVE OP-VAL(2) TO TF-V2(T-NF).
           MOVE OP-VAR(1) TO TF-X1(T-NF).
           MOVE OP-VAR(2) TO TF-X2(T-NF).
           IF OP-CODE = "c=" OR OP-CODE = "c?"
               MOVE ZERO TO TF-X2(T-NF).
           IF OP-CODE = "c="
               MOVE ZERO TO TF-X1(T-NF).
           IF OP-COUNT < 2
               MOVE ZERO TO TF-V2(T-NF).
           PERFORM FIELD-TYPE.
           MOVE CA-T TO TF-T(T-NF).
      * the field codes of wanddef.h
       FIELD-TYPE.
           MOVE ZERO TO CA-T.
           IF OP-CODE = "o?" MOVE 1 TO CA-T.
           IF OP-CODE = "o~" MOVE 2 TO CA-T.
           IF OP-CODE = "t?" MOVE 3 TO CA-T.
           IF OP-CODE = "t~" MOVE 4 TO CA-T.
           IF OP-CODE = "s?" MOVE 5 TO CA-T.
           IF OP-CODE = "s~" MOVE 6 TO CA-T.
           IF OP-CODE = "v?" MOVE 7 TO CA-T.
           IF OP-CODE = "v~" MOVE 8 TO CA-T.
           IF OP-CODE = "v>" MOVE 9 TO CA-T.
           IF OP-CODE = "v<" MOVE 10 TO CA-T.
           IF OP-CODE = "c?" MOVE 11 TO CA-T.
           IF OP-CODE = "b?" MOVE 12 TO CA-T.
           IF OP-CODE = "b~" MOVE 13 TO CA-T.
           IF OP-CODE = "b>" MOVE 14 TO CA-T.
           IF OP-CODE = "b<" MOVE 15 TO CA-T.
           IF OP-CODE = "o+" MOVE 20 TO CA-T.
           IF OP-CODE = "o-" MOVE 21 TO CA-T.
           IF OP-CODE = "t+" MOVE 22 TO CA-T.
           IF OP-CODE = "t-" MOVE 23 TO CA-T.
           IF OP-CODE = "s=" MOVE 24 TO CA-T.
           IF OP-CODE = "s+" MOVE 25 TO CA-T.
           IF OP-CODE = "s-" MOVE 26 TO CA-T.
           IF OP-CODE = "v=" MOVE 27 TO CA-T.
           IF OP-CODE = "v+" MOVE 28 TO CA-T.
           IF OP-CODE = "v-" MOVE 29 TO CA-T.
           IF OP-CODE = "v*" MOVE 30 TO CA-T.
           IF OP-CODE = "v/" MOVE 31 TO CA-T.
           IF OP-CODE = "c=" MOVE 32 TO CA-T.
           IF OP-CODE = "b=" MOVE 34 TO CA-T.
           IF OP-CODE = "b+" MOVE 35 TO CA-T.
           IF OP-CODE = "b-" MOVE 36 TO CA-T.
      * one word set: wdparse() the words, then copy actemp
       CODE-WORDSET.
           PERFORM READ-NEXT.
           MOVE RS-N TO SET-N.
           PERFORM VARYING SET-I FROM 1 BY 1 UNTIL SET-I > 5
               MOVE ZERO TO AW(AP, SET-I)
           END-PERFORM.
           PERFORM VARYING SET-I FROM 1 BY 1 UNTIL SET-I > SET-N
               PERFORM READ-NEXT
               MOVE RK-WORD TO WK-WORD
               MOVE ZERO TO WK-SYN WK-ILOC WK-FLG
               PERFORM WRDADD
               MOVE WK-RESULT TO AW(AP, SET-I)
           END-PERFORM.
           MOVE T-RLOC TO A-RLOC(AP).
           MOVE T-RCONT TO A-RCONT(AP).
           MOVE T-MSG TO A-MSG(AP).
           MOVE T-NF TO A-NF(AP).
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 8
               IF K > T-NF
                   MOVE ZERO TO AF-T(AP, K) AF-X1(AP, K) AF-X2(AP, K)
                   MOVE ZERO TO AF-V1(AP, K) AF-V2(AP, K)
               ELSE
                   MOVE TF-T(K) TO AF-T(AP, K)
                   MOVE TF-X1(K) TO AF-X1(AP, K)
                   MOVE TF-X2(K) TO AF-X2(AP, K)
                   MOVE TF-V1(K) TO AF-V1(AP, K)
                   MOVE TF-V2(K) TO AF-V2(AP, K)
               END-IF
           END-PERFORM.
           ADD 1 TO AP.
      *---------------------------------------------------------------
      * wrdadd(): index of the root of WK-WORD, adding it if needed,
      * with WK-SYN, WK-ILOC, WK-FLG.  which(): WK-RESULT, -1 if none
      *---------------------------------------------------------------
       WRDADD.
           PERFORM WHICH.
           IF WK-RESULT < 0
               MOVE 1 TO I
               PERFORM UNTIL I > W-COUNT OR WA-USED(I) NOT = "Y"
                   ADD 1 TO I
               END-PERFORM
               IF I > W-MAX
                   MOVE "wrdadd: I had to forget a word" TO STR-BUF
                   PERFORM OUT-TRIM
                   PERFORM OUT-NEWLINE
                   MOVE W-MAX TO I
               END-IF
               IF I > W-COUNT
                   MOVE I TO W-COUNT
               END-IF
               MOVE WK-WORD TO WT(I)
               MOVE "Y" TO WA-USED(I)
               MOVE WK-SYN TO WA-SYN(I)
               MOVE WK-ILOC TO WA-LOC(I)
               MOVE WK-FLG TO WA-FLG(I)
               MOVE I TO WK-RESULT
           END-IF.
       WHICH.
           MOVE -1 TO WK-RESULT.
           MOVE 1 TO I.
           PERFORM UNTIL I > W-COUNT OR WK-RESULT > 0
               IF WA-USED(I) = "Y" AND WT(I) = WK-WORD
                   MOVE I TO WK-RESULT
               ELSE
                   ADD 1 TO I
               END-IF
           END-PERFORM.
           IF WK-RESULT > 0
               IF WA-SYN(I) NOT = 0
                   MOVE WA-SYN(I) TO WK-RESULT.
      * which(name, spvars): WK-SPRESULT = C variable number, or -1
      * (from entry 2: wfnd() never looks at CUR_LOC, entry 0 in C)
       WHICH-SPVAR.
           MOVE -1 TO WK-SPRESULT.
           PERFORM VARYING K FROM 2 BY 1 UNTIL K > 25
               IF SPV-NAME(K) = WK-SPV
                   COMPUTE WK-SPRESULT = 99 + K
               END-IF
           END-PERFORM.
      *---------------------------------------------------------------
      * prloc()
      *---------------------------------------------------------------
       PRLOC.
           MOVE VAR(101) TO PL-LOC.
           IF PL-LOC < 0 OR PL-LOC > 1023
               MOVE PL-LOC TO GL-LOC
               MOVE ZERO TO GL-STATE
               PERFORM GET-LOC THRU GET-LOC-EXIT
               GO TO PRLOC-EXIT.
           COMPUTE IX = PL-LOC + 1.
           MOVE LSTATE(IX) TO PL-STATE.
           MOVE PL-LOC TO GL-LOC.
           MOVE PL-STATE TO GL-STATE.
           PERFORM GET-LOC THRU GET-LOC-EXIT.
           IF QUIT-NOW = "Y" GO TO PRLOC-EXIT.
           IF VAR(120) NOT = 0
               IF LOCVIEW NOT = VAR(120)
                   MOVE VAR(120) TO LOCVIEW
                   MOVE LOCVIEW TO GL-LOC
                   MOVE ZERO TO GL-STATE
                   IF LOCVIEW > -1 AND LOCVIEW < 1024
                       COMPUTE IX = LOCVIEW + 1
                       MOVE LSTATE(IX) TO GL-STATE
                   END-IF
                   PERFORM GET-LOC THRU GET-LOC-EXIT
                   IF QUIT-NOW = "Y" GO TO PRLOC-EXIT
                   END-IF
                   MOVE PLACE-SD TO LV-SD
                   MOVE PLACE-LD TO LV-LD
                   MOVE PL-LOC TO GL-LOC
                   MOVE PL-STATE TO GL-STATE
                   PERFORM GET-LOC THRU GET-LOC-EXIT
               END-IF
               MOVE LV-SD TO PL-SD
               MOVE LV-LD TO PL-LD
           ELSE
               MOVE PLACE-SD TO PL-SD
               MOVE PLACE-LD TO PL-LD
           END-IF.
           COMPUTE IX = PL-LOC + 1.
           MOVE LSEEN(IX) TO PL-SEEN.
           COMPUTE CHAR-V = PL-SEEN + 1.
           PERFORM CHAR-WRAP.
           MOVE CHAR-V TO LSEEN(IX).
           IF PL-SEEN = 0
               ADD 1 TO VAR(125).
           MOVE "N" TO PL-DONE.
           IF VAR(119) NOT = 0
               IF LSEEN(IX) = 1
                   OR (VAR(119) > 0 AND LSEEN(IX) > VAR(119))
                   MOVE 1 TO LSEEN(IX)
                   MOVE PL-LD TO PT-ID
                   MOVE "Y" TO PT-NL
                   PERFORM PRINT-TEXT
                   MOVE "Y" TO PL-DONE
               END-IF
           END-IF.
           IF PL-DONE = "N"
               MOVE PL-SD TO PT-ID
               MOVE "Y" TO PT-NL
               PERFORM PRINT-TEXT.
           IF VAR(121) NOT = 0 GO TO PRLOC-EXIT.
           PERFORM VARYING OBJ-I FROM 1 BY 1 UNTIL OBJ-I > W-COUNT
               IF WA-USED(OBJ-I) = "Y" AND WA-SYN(OBJ-I) = 0
                   AND WA-LOC(OBJ-I) = PL-LOC
                   MOVE 0 TO OD-PRE-MODE OD-ART-MODE
                   MOVE OBJ-I TO OD-W
                   MOVE " here" TO OD-POST
                   MOVE 5 TO OD-POST-LEN
                   PERFORM OBJDESC
                   PERFORM OUT-OBJDESC
                   MOVE "." TO OC-C
                   PERFORM OUT-CHAR
                   PERFORM OUT-NEWLINE
               END-IF
           END-PERFORM.
       PRLOC-EXIT.
           EXIT.
      * a C char: wrap CHAR-V into -128..127
       CHAR-WRAP.
           DIVIDE CHAR-V BY 256 GIVING NUM-Q REMAINDER NUM-R.
           IF NUM-R < 0
               ADD 256 TO NUM-R.
           IF NUM-R > 127
               SUBTRACT 256 FROM NUM-R.
           MOVE NUM-R TO CHAR-V.
      *---------------------------------------------------------------
      * get_loc(GL-LOC, GL-STATE)
      *---------------------------------------------------------------
       GET-LOC.
           IF PLACE-VALID = "Y" AND PLACE-LOC = GL-LOC
               AND PLACE-STATE = GL-STATE
               GO TO GET-LOC-EXIT.
           IF GL-LOC > 1023 OR GL-LOC < 0
               MOVE "Too many locations, limit is 1024" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               MOVE "Y" TO QUIT-NOW
               GO TO GET-LOC-EXIT.
           MOVE "Y" TO PLACE-VALID.
           MOVE GL-LOC TO PLACE-LOC.
           MOVE GL-STATE TO PLACE-STATE.
           MOVE ZERO TO GL-FOUND.
           PERFORM VARYING I FROM 1 BY 1
               UNTIL I > N-COUNT OR GL-FOUND > 0
               IF NX-LOC(I) = GL-LOC AND NX-STATE(I) = GL-STATE
                   MOVE I TO GL-FOUND
               END-IF
           END-PERFORM.
           IF GL-FOUND > 0
               MOVE NX-SD(GL-FOUND) TO PLACE-SD
               MOVE NX-LD(GL-FOUND) TO PLACE-LD
           ELSE
               IF GL-STATE NOT = -1
                   PERFORM VARYING I FROM 1 BY 1
                       UNTIL I > N-COUNT OR GL-FOUND > 0
                       IF NX-LOC(I) = GL-LOC AND NX-STATE(I) = -1
                           MOVE I TO GL-FOUND
                       END-IF
                   END-PERFORM
               END-IF
               IF GL-FOUND > 0
                   MOVE NX-FSD(GL-FOUND) TO PLACE-SD
                   MOVE NX-FLD(GL-FOUND) TO PLACE-LD
               END-IF
           END-IF.
           IF GL-FOUND = 0
               MOVE "Non-existent loc/state " TO STR-BUF
               MOVE 23 TO STR-LEN
               PERFORM OUT-STR
               MOVE GL-LOC TO NUM-OUT
               PERFORM OUT-NUM
               MOVE "/" TO OC-C
               PERFORM OUT-CHAR
               MOVE GL-STATE TO NUM-OUT
               PERFORM OUT-NUM
               PERFORM OUT-NEWLINE
               MOVE "Y" TO QUIT-NOW
               GO TO GET-LOC-EXIT.
           MOVE NX-ACT(GL-FOUND) TO RD-RRN.
           SUBTRACT 1 FROM RD-RRN.
           MOVE 135 TO AP.
           PERFORM CODE-ACT-LIST.
       GET-LOC-EXIT.
           EXIT.
      *---------------------------------------------------------------
      * carry_out()
      *---------------------------------------------------------------
       CARRY-OUT.
           MOVE "N" TO CO-RECOG CO-DONE CO-DESC CO-NDOBJ CO-COMPLETE.
           PERFORM WDPARSE-USER.
           IF VAR(104) = 38
               PERFORM TAKE-ALL
           ELSE
               PERFORM CARRY-OUT-1 THRU CARRY-OUT-1-EXIT.
      * "take all", "drop all": each object as a command of its own
       TAKE-ALL.
           MOVE "N" TO TA-RECOG TA-DONE TA-DESC TA-NDOBJ TA-COMPLETE.
           MOVE 1 TO TA-I.
           PERFORM UNTIL TA-I > W-COUNT OR QUIT-NOW = "Y"
               MOVE WA-LOC(TA-I) TO TA-LOC
               MOVE "N" TO TA-GO
               IF TA-LOC = VAR(101) AND VAR(103) NOT = 1
                   MOVE "Y" TO TA-GO
               END-IF
               IF TA-LOC < 0 AND VAR(103) NOT = 5
                   MOVE "Y" TO TA-GO
               END-IF
               IF TA-GO = "Y"
                   MOVE WA-FLG(TA-I) TO FB-FLG
                   PERFORM FLAG-BITS
                   IF FB-DONLY = "Y"
                       ADD 1 TO TA-I
                   END-IF
                   PERFORM TAKE-ALL-ONE
               END-IF
               ADD 1 TO TA-I
           END-PERFORM.
           MOVE TA-FLAGS TO CO-FLAGS.
       TAKE-ALL-ONE.
           MOVE VAR(103) TO TA-V.
           MOVE SPACES TO COM-BUF.
           MOVE ZERO TO COM-LEN.
           IF TA-V > 0 AND TA-V NOT > W-COUNT
               MOVE WT(TA-V) TO CPY-SRC
               PERFORM COM-APPEND-WORD.
           ADD 1 TO COM-LEN.
           MOVE " " TO COM-CH(COM-LEN).
           MOVE WT(TA-I) TO CPY-SRC.
           PERFORM COM-APPEND-WORD.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > COM-LEN
               MOVE COM-CH(K) TO OC-C
               IF OC-C = "^"
                   MOVE " " TO OC-C
               END-IF
               PERFORM OUT-CHAR
           END-PERFORM.
           MOVE " --- " TO STR-BUF.
           MOVE 5 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM WDPARSE-USER.
           PERFORM CARRY-OUT-1 THRU CARRY-OUT-1-EXIT.
           IF CO-RECOG = "Y" MOVE "Y" TO TA-RECOG.
           IF CO-DONE = "Y" MOVE "Y" TO TA-DONE.
           IF CO-DESC = "Y" MOVE "Y" TO TA-DESC.
           IF CO-NDOBJ = "Y" MOVE "Y" TO TA-NDOBJ.
           IF CO-COMPLETE = "Y" MOVE "Y" TO TA-COMPLETE.
       COM-APPEND-WORD.
           PERFORM CPY-LENGTH.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > CPY-LEN
               IF COM-LEN < 80
                   ADD 1 TO COM-LEN
                   MOVE CPY-CH(K) TO COM-CH(COM-LEN)
               END-IF
           END-PERFORM.
      * the length of CPY-SRC without trailing spaces
       CPY-LENGTH.
           MOVE 48 TO CPY-LEN.
           PERFORM UNTIL CPY-LEN = 0 OR CPY-CH(CPY-LEN) NOT = " "
               SUBTRACT 1 FROM CPY-LEN
           END-PERFORM.
       CARRY-OUT-1.
           MOVE "N" TO CO-RECOG CO-DONE CO-DESC CO-NDOBJ CO-COMPLETE.
           IF VAR(108) = 0
               MOVE "I don't understand " TO STR-BUF
               MOVE 19 TO STR-LEN
               PERFORM OUT-STR
               MOVE QUOTE TO OC-C
               PERFORM OUT-CHAR
               PERFORM OUT-COM
               MOVE QUOTE TO OC-C
               PERFORM OUT-CHAR
               MOVE " ..." TO STR-BUF
               MOVE 4 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE
               GO TO CARRY-OUT-1-EXIT.
           MOVE 1 TO CO-AP.
           PERFORM CO-LIST THRU CO-LIST-EXIT.
           IF CO-COMPLETE = "Y" OR QUIT-NOW = "Y"
               GO TO CARRY-OUT-1-EXIT.
           MOVE 135 TO CO-AP.
           PERFORM CO-LIST THRU CO-LIST-EXIT.
           IF CO-COMPLETE = "Y" OR QUIT-NOW = "Y"
               GO TO CARRY-OUT-1-EXIT.
           MOVE 34 TO CO-AP.
           PERFORM CO-LIST THRU CO-LIST-EXIT.
           IF CO-COMPLETE = "Y" OR QUIT-NOW = "Y"
               GO TO CARRY-OUT-1-EXIT.
           PERFORM BUILT-INS THRU BUILT-INS-EXIT.
       CARRY-OUT-1-EXIT.
           EXIT.
      * one action list, from CO-AP, until an action completes
       CO-LIST.
           IF AW(CO-AP, 1) = 0 GO TO CO-LIST-EXIT.
           MOVE CO-AP TO CA-AP.
           PERFORM CHECK-ACT THRU CHECK-ACT-EXIT.
           IF CA-RECOG = "Y" MOVE "Y" TO CO-RECOG.
           IF CA-DONE = "Y" MOVE "Y" TO CO-DONE.
           IF CA-DESC = "Y" MOVE "Y" TO CO-DESC.
           IF CA-NDOBJ = "Y" MOVE "Y" TO CO-NDOBJ.
           IF CA-COMPLETE = "Y" MOVE "Y" TO CO-COMPLETE.
           IF CO-COMPLETE = "Y" OR QUIT-NOW = "Y"
               GO TO CO-LIST-EXIT.
           ADD 1 TO CO-AP.
           GO TO CO-LIST.
       CO-LIST-EXIT.
           EXIT.
      * the built-in actions, after the world's own
       BUILT-INS.
           IF VAR(103) = 1
               PERFORM DO-DROP
               MOVE "Y" TO CO-DONE
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 32
               PERFORM DO-GOTO
               MOVE "N" TO CO-RECOG CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DESC CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 10
               PERFORM DO-HISTORY
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 2
               PERFORM INVENTORY
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 8
               COMPUTE IX = VAR(101) + 1
               IF IX > 0 AND IX < 1025
                   MOVE ZERO TO LSEEN(IX)
               END-IF
               SUBTRACT 1 FROM VAR(125)
               MOVE "N" TO CO-RECOG CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DESC CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 3
               MOVE -2 TO NUM-OUT
               PERFORM DO-QUIT
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 7
               PERFORM DO-RESTORE THRU DO-RESTORE-EXIT
               MOVE "N" TO CO-RECOG CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DESC CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 4
               PERFORM DO-SAVE THRU DO-SAVE-EXIT
               MOVE "N" TO CO-RECOG CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DESC CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 31
               PERFORM DO-SNOOP
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 5
               PERFORM DO-TAKE
               MOVE "Y" TO CO-DONE
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 33
               PERFORM DO-VARS
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DONE
               GO TO BUILT-INS-EXIT.
           IF VAR(103) = 34
               PERFORM DO-VERSION
               MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE
               MOVE "Y" TO CO-DONE
               GO TO BUILT-INS-EXIT.
           IF CO-DONE = "Y"
               GO TO BUILT-INS-EXIT.
           IF CO-NDOBJ = "Y"
               MOVE VAR(103) TO TA-V
               IF TA-V > 0 AND TA-V NOT > W-COUNT
                   MOVE WT(TA-V) TO CPY-SRC
                   PERFORM OUT-CPY
               END-IF
               MOVE " what?" TO STR-BUF
               MOVE 6 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE
               MOVE "Y" TO CO-COMPLETE
               GO TO BUILT-INS-EXIT.
           MOVE "You can't do that " TO STR-BUF.
           MOVE 18 TO STR-LEN.
           PERFORM OUT-STR.
           IF CO-RECOG = "Y"
               MOVE "now." TO STR-BUF
           ELSE
               MOVE "here." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "Y" TO CO-DONE.
           MOVE "N" TO CO-RECOG CO-DESC CO-NDOBJ CO-COMPLETE.
       BUILT-INS-EXIT.
           EXIT.
       DO-DROP.
           MOVE ZERO TO J.
           PERFORM VARYING OBJ-I FROM 1 BY 1 UNTIL OBJ-I > W-COUNT
               MOVE OBJ-I TO CA-W
               MOVE 104 TO IX
               PERFORM ONEOF
               IF OBJ-AT = "Y" AND WA-LOC(OBJ-I) < 0
                   MOVE VAR(101) TO WA-LOC(OBJ-I)
                   SUBTRACT 1 FROM VAR(109)
                   MOVE 1 TO OD-PRE-MODE OD-ART-MODE
                   MOVE ZERO TO OD-PRE-LEN OD-ART-LEN OD-POST-LEN
                   MOVE OBJ-I TO OD-W
                   PERFORM OBJDESC
                   PERFORM OUT-OBJDESC
                   MOVE " dropped." TO STR-BUF
                   MOVE 9 TO STR-LEN
                   PERFORM OUT-STR
                   PERFORM OUT-NEWLINE
                   ADD 1 TO J
               END-IF
           END-PERFORM.
           IF J = 0
               MOVE "I'd like to " TO STR-BUF
               MOVE 12 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-COM
               MOVE ", but ..." TO STR-BUF
               MOVE 9 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE.
       DO-TAKE.
           MOVE ZERO TO J.
           PERFORM VARYING OBJ-I FROM 1 BY 1 UNTIL OBJ-I > W-COUNT
               MOVE OBJ-I TO CA-W
               MOVE 104 TO IX
               PERFORM ONEOF
               IF OBJ-AT = "Y"
                   IF WA-LOC(OBJ-I) = VAR(101) OR WA-LOC(OBJ-I) < 0
                       PERFORM TAKEOBJ
                       ADD 1 TO J
                   END-IF
               END-IF
           END-PERFORM.
           IF J = 0
               MOVE "Can't " TO STR-BUF
               MOVE 6 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-COM
               PERFORM OUT-NEWLINE.
      * ~goto: COM-BUF after its first word: LOC[.STATE]
       DO-GOTO.
           PERFORM GET-ARG.
           MOVE ARG-BUF TO ATOI-BUF.
           PERFORM ATOI.
           MOVE ATOI-VAL TO VAR(101).
           MOVE ZERO TO K.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > ARG-LEN OR K > 0
               IF ARG-CH(J) = "."
                   MOVE J TO K
               END-IF
           END-PERFORM.
           COMPUTE IX = VAR(101) + 1.
           IF K > 0 AND IX > 0 AND IX < 1025
               MOVE SPACES TO ATOI-BUF
               MOVE 1 TO J
               ADD 1 TO K
               PERFORM UNTIL K > ARG-LEN OR J > 48
                   MOVE ARG-CH(K) TO ATOI-CH(J)
                   ADD 1 TO J
                   ADD 1 TO K
               END-PERFORM
               PERFORM ATOI
               MOVE ATOI-VAL TO CHAR-V
               PERFORM CHAR-WRAP
               MOVE CHAR-V TO LSTATE(IX).
           MOVE "Goto loc " TO STR-BUF.
           MOVE 9 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE VAR(101) TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " which is in state " TO STR-BUF.
           MOVE 19 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE ZERO TO NUM-OUT.
           IF IX > 0 AND IX < 1025
               MOVE LSTATE(IX) TO NUM-OUT.
           PERFORM OUT-NUM.
           PERFORM OUT-NEWLINE.
       DO-HISTORY.
           MOVE 1 TO I.
           IF VAR(108) = 2
               COMPUTE I = 128 - VAR(122).
           IF I < 0
               MOVE 0 TO I.
           PERFORM UNTIL I > 127
               COMPUTE K = HISTI + I
               DIVIDE K BY 128 GIVING NUM-Q REMAINDER NUM-R
               COMPUTE K = NUM-R + 1
               IF HIST(K) NOT = SPACES
                   MOVE HIST(K) TO STR-BUF
                   PERFORM OUT-TRIM
                   IF I < 127
                       MOVE "; " TO STR-BUF
                       MOVE 2 TO STR-LEN
                       PERFORM OUT-STR
                   ELSE
                       PERFORM OUT-NEWLINE
                   END-IF
               END-IF
               ADD 1 TO I
           END-PERFORM.
       DO-VARS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 128
               IF VAR(I) NOT = 0
                   MOVE "var[" TO STR-BUF
                   MOVE 4 TO STR-LEN
                   PERFORM OUT-STR
                   COMPUTE NUM-OUT = I - 1
                   MOVE 2 TO NUM-WIDTH
                   PERFORM OUT-NUM-W
                   MOVE "] = " TO STR-BUF
                   MOVE 4 TO STR-LEN
                   PERFORM OUT-STR
                   MOVE VAR(I) TO NUM-OUT
                   PERFORM OUT-NUM
                   PERFORM OUT-NEWLINE
               END-IF
           END-PERFORM.
       DO-VERSION.
           MOVE "Current Wander version:" TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXLOCS:1024^Max # of locations possible." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXACTS:64^Max # of actions per location." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXFIELDS:8^Max # of fields per action." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "BUFSIZE:4096^Size of long descriptions, etc."
               TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "PATHLENGTH:40^Max length of file path names."
               TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXWRDS:600^Max # of words Wander will remember."
               TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXINDEX:768^Max # of location/states, total."
               TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXPREACTS:32^Max # of pre actions." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "MAXPOSTACTS:100^Max # of post actions." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
      * ~snoop: the place's descriptions and actions
       DO-SNOOP.
           MOVE "<==== loc:" TO STR-BUF.
           MOVE 10 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE PLACE-LOC TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE "  state:" TO STR-BUF.
           MOVE 8 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE PLACE-STATE TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " ====>   " TO STR-BUF.
           MOVE 9 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE PLACE-SD TO PT-ID.
           MOVE "Y" TO PT-NL.
           PERFORM PRINT-TEXT.
           MOVE PLACE-LD TO PT-ID.
           MOVE "N" TO PT-NL.
           PERFORM PRINT-TEXT.
           MOVE 135 TO AP.
           PERFORM UNTIL AW(AP, 1) = 0
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > 5
                   IF AW(AP, K) NOT = 0
                       MOVE " " TO OC-C
                       PERFORM OUT-CHAR
                       MOVE AW(AP, K) TO TA-V
                       MOVE WT(TA-V) TO CPY-SRC
                       PERFORM OUT-CPY
                   END-IF
               END-PERFORM
               MOVE " <" TO STR-BUF
               MOVE 2 TO STR-LEN
               PERFORM OUT-STR
               MOVE A-RLOC(AP) TO NUM-OUT
               PERFORM OUT-NUM
               MOVE "> " TO STR-BUF
               MOVE 2 TO STR-LEN
               PERFORM OUT-STR
               IF A-MSG(AP) NOT = 0
                   MOVE "m=" TO STR-BUF
                   MOVE 2 TO STR-LEN
                   PERFORM OUT-STR
                   MOVE A-MSG(AP) TO PT-ID
                   PERFORM LOAD-TEXT
                   PERFORM VARYING MF-I FROM 1 BY 1
                       UNTIL MF-I > MSG-LEN
                       MOVE MSG-CH(MF-I) TO OC-C
                       PERFORM OUT-CHAR
                   END-PERFORM
               END-IF
               PERFORM OUT-NEWLINE
               ADD 1 TO AP
           END-PERFORM.
      *---------------------------------------------------------------
      * check_act(CA-AP): CA-* flags
      *---------------------------------------------------------------
       CHECK-ACT.
           MOVE "N" TO CA-RECOG CA-DONE CA-DESC CA-NDOBJ CA-COMPLETE.
           MOVE 1 TO CA-I.
       CHECK-ACT-WORD.
           IF CA-I > 5 GO TO CHECK-ACT-MATCHED.
           MOVE AW(CA-AP, CA-I) TO CA-W.
           IF CA-W = 0 GO TO CHECK-ACT-MATCHED.
           IF CA-W NOT = 35
               MOVE 103 TO IX
               PERFORM ONEOF
               IF OBJ-AT = "N"
                   IF CA-I > 1
                       MOVE "Y" TO CA-NDOBJ
                   END-IF
                   GO TO CHECK-ACT-EXIT
               END-IF
           END-IF.
           ADD 1 TO CA-I.
           GO TO CHECK-ACT-WORD.
       CHECK-ACT-MATCHED.
           MOVE "Y" TO CA-RECOG.
           IF CA-I > 5 AND A-RLOC(CA-AP) = 35
               MOVE "N" TO CA-RECOG.
           MOVE "N" TO CA-FAIL.
           PERFORM VARYING CA-F FROM 1 BY 1
               UNTIL CA-F > A-NF(CA-AP) OR CA-FAIL = "Y"
               PERFORM FIELD-VALUES
               PERFORM FIELD-TEST
           END-PERFORM.
           IF CA-FAIL = "Y" GO TO CHECK-ACT-EXIT.
           PERFORM VARYING CA-F FROM 1 BY 1
               UNTIL CA-F > A-NF(CA-AP)
               PERFORM FIELD-VALUES
               PERFORM FIELD-RESULT
           END-PERFORM.
           IF A-MSG(CA-AP) NOT = 0
               MOVE A-MSG(CA-AP) TO PT-ID
               MOVE "Y" TO PT-NL
               PERFORM PRINT-TEXT.
           IF A-RLOC(CA-AP) < 0
               MOVE A-RLOC(CA-AP) TO NUM-OUT
               PERFORM DO-QUIT
               GO TO CHECK-ACT-EXIT.
           IF A-RLOC(CA-AP) > 0
               MOVE A-RLOC(CA-AP) TO VAR(101).
           IF A-RCONT(CA-AP) = 1
               MOVE "Y" TO CA-DONE CA-DESC
           ELSE
               IF A-RCONT(CA-AP) NOT = 2
                   MOVE "Y" TO CA-DONE CA-DESC CA-COMPLETE.
       CHECK-ACT-EXIT.
           EXIT.
      * oneof(CA-W, &var[IX-1]): OBJ-AT = Y if found
       ONEOF.
           MOVE "N" TO OBJ-AT.
           MOVE ZERO TO OO-K.
           PERFORM UNTIL OO-K > 4 OR OBJ-AT = "Y"
               COMPUTE OO-J = IX + OO-K
               IF VAR(OO-J) = 0
                   MOVE 5 TO OO-K
               ELSE
                   IF VAR(OO-J) = CA-W
                       MOVE "Y" TO OBJ-AT
                   END-IF
                   ADD 1 TO OO-K
               END-IF
           END-PERFORM.
      * the field's values, with %variables looked up
       FIELD-VALUES.
           MOVE AF-T(CA-AP, CA-F) TO CA-T.
           MOVE AF-V1(CA-AP, CA-F) TO F1V.
           MOVE AF-V2(CA-AP, CA-F) TO F2V.
           IF AF-X1(CA-AP, CA-F) = 1
               COMPUTE IX = F1V + 1
               MOVE ZERO TO F1V
               IF IX > 0 AND IX < 129
                   MOVE VAR(IX) TO F1V
               END-IF
           END-IF.
           IF AF-X2(CA-AP, CA-F) = 1
               COMPUTE IX = F2V + 1
               MOVE ZERO TO F2V
               IF IX > 0 AND IX < 129
                   MOVE VAR(IX) TO F2V
               END-IF
           END-IF.
      * obj_at(F1V, F2V): OBJ-AT
       OBJ-AT-TEST.
           MOVE "N" TO OBJ-AT.
           MOVE ZERO TO OBJ-L.
           IF F1V > 0 AND F1V NOT > W-COUNT
               MOVE WA-LOC(F1V) TO OBJ-L.
           IF OBJ-L < 0
               MOVE VAR(101) TO OBJ-L.
           IF F2V NOT = 0 AND F2V = OBJ-L
               MOVE "Y" TO OBJ-AT.
           IF F2V = 0 AND OBJ-L = VAR(101)
               MOVE "Y" TO OBJ-AT.
      * the location word of F1V, or 0
       WORD-LOC.
           MOVE ZERO TO OBJ-L.
           IF F1V > 0 AND F1V NOT > W-COUNT
               MOVE WA-LOC(F1V) TO OBJ-L.
       FIELD-TEST.
           IF CA-T = 1
               PERFORM OBJ-AT-TEST
               IF OBJ-AT = "N" MOVE "Y" TO CA-FAIL END-IF.
           IF CA-T = 2
               PERFORM OBJ-AT-TEST
               IF OBJ-AT = "Y" MOVE "Y" TO CA-FAIL END-IF.
           IF CA-T = 3
               PERFORM WORD-LOC
               IF OBJ-L NOT < 0
                   OR (F2V NOT = 0 AND VAR(101) NOT = F2V)
                   MOVE "Y" TO CA-FAIL
               END-IF.
           IF CA-T = 4
               PERFORM WORD-LOC
               IF OBJ-L < 0
                   AND (F2V = 0 OR VAR(101) = F2V)
                   MOVE "Y" TO CA-FAIL
               END-IF.
           IF CA-T > 4 AND CA-T < 16 AND CA-T NOT = 11
               PERFORM FIELD-TEST-VALUE.
           IF CA-T = 11
               PERFORM RAND-NEXT
               DIVIDE RAND-X BY 2147483648 GIVING BIG-A
                   REMAINDER BIG-B
               DIVIDE BIG-B BY 8 GIVING BIG-A
               DIVIDE BIG-A BY 100 GIVING BIG-B REMAINDER NUM-R
               IF NUM-R NOT < F1V
                   MOVE "Y" TO CA-FAIL
               END-IF.
      * the tests on a state, a variable or a visit count
       FIELD-TEST-VALUE.
           MOVE ZERO TO NUM-A.
           COMPUTE IX = F1V + 1.
           IF CA-T = 5 OR CA-T = 6
               IF IX > 0 AND IX < 1025
                   MOVE LSTATE(IX) TO NUM-A
               END-IF
           END-IF.
           IF CA-T > 6 AND CA-T < 11
               IF IX > 0 AND IX < 129
                   MOVE VAR(IX) TO NUM-A
               END-IF
           END-IF.
           IF CA-T > 11
               IF IX > 0 AND IX < 1025
                   MOVE LSEEN(IX) TO NUM-A
               END-IF
           END-IF.
           IF CA-T = 5 OR CA-T = 7 OR CA-T = 12
               IF NUM-A NOT = F2V MOVE "Y" TO CA-FAIL END-IF.
           IF CA-T = 6 OR CA-T = 8 OR CA-T = 13
               IF NUM-A = F2V MOVE "Y" TO CA-FAIL END-IF.
           IF CA-T = 9 OR CA-T = 14
               IF NUM-A NOT > F2V MOVE "Y" TO CA-FAIL END-IF.
           IF CA-T = 10 OR CA-T = 15
               IF NUM-A NOT < F2V MOVE "Y" TO CA-FAIL END-IF.
       FIELD-RESULT.
           COMPUTE IX = F1V + 1.
           IF CA-T > 23 AND CA-T < 27
               PERFORM RESULT-STATE.
           IF CA-T > 26 AND CA-T < 32
               PERFORM RESULT-VAR.
           IF CA-T = 21 AND F1V > 0 AND F1V NOT > W-COUNT
               PERFORM OBJ-AT-TEST
               IF OBJ-AT = "Y"
                   IF WA-LOC(F1V) < 0
                       SUBTRACT 1 FROM VAR(109)
                   END-IF
                   MOVE ZERO TO WA-LOC(F1V)
               END-IF.
           IF CA-T = 20 AND F1V > 0 AND F1V NOT > W-COUNT
               IF WA-LOC(F1V) < 0
                   SUBTRACT 1 FROM VAR(109)
               END-IF
               IF F2V = 0
                   MOVE VAR(101) TO WA-LOC(F1V)
               ELSE
                   MOVE F2V TO WA-LOC(F1V)
               END-IF.
           IF CA-T = 23 AND F1V > 0 AND F1V NOT > W-COUNT
               IF WA-LOC(F1V) < 0
                   AND (F2V = 0 OR F2V = VAR(101))
                   MOVE ZERO TO WA-LOC(F1V)
                   SUBTRACT 1 FROM VAR(109)
               END-IF.
           IF CA-T = 22 AND F1V > 0 AND F1V NOT > W-COUNT
               IF WA-LOC(F1V) NOT < 0
                   AND (F2V = 0 OR F2V = VAR(101))
                   ADD 1 TO VAR(109)
                   MOVE -1 TO WA-LOC(F1V)
               END-IF.
           IF CA-T = 32
               MOVE F1V TO VAR(103)
               MOVE F2V TO VAR(104)
               IF F2V = 0
                   MOVE 1 TO VAR(108)
               ELSE
                   MOVE 2 TO VAR(108)
               END-IF.
           IF CA-T > 33 AND CA-T < 37 AND IX > 0 AND IX < 1025
               MOVE LSEEN(IX) TO CHAR-V
               IF CA-T = 34 MOVE F2V TO CHAR-V END-IF
               IF CA-T = 35 ADD F2V TO CHAR-V END-IF
               IF CA-T = 36
                   SUBTRACT F2V FROM CHAR-V
                   PERFORM CHAR-WRAP
                   IF CHAR-V < 0 MOVE 0 TO CHAR-V END-IF
               END-IF
               PERFORM CHAR-WRAP
               MOVE CHAR-V TO LSEEN(IX).
       RESULT-STATE.
           IF IX > 0 AND IX < 1025
               MOVE LSTATE(IX) TO CHAR-V
               IF CA-T = 24 MOVE F2V TO CHAR-V END-IF
               IF CA-T = 25 ADD F2V TO CHAR-V END-IF
               IF CA-T = 26 SUBTRACT F2V FROM CHAR-V END-IF
               PERFORM CHAR-WRAP
               MOVE CHAR-V TO LSTATE(IX)
               IF LSEEN(IX) NOT = 0
                   MOVE 5 TO LSEEN(IX)
               END-IF
           END-IF.
       RESULT-VAR.
           IF IX > 0 AND IX < 129
               IF CA-T = 27 MOVE F2V TO VAR(IX) END-IF
               IF CA-T = 28 ADD F2V TO VAR(IX) END-IF
               IF CA-T = 29
                   SUBTRACT F2V FROM VAR(IX)
                   IF VAR(IX) < 0 MOVE 0 TO VAR(IX) END-IF
               END-IF
               IF CA-T = 30
                   COMPUTE VAR(IX) = VAR(IX) * F2V
               END-IF
               IF CA-T = 31 AND F2V NOT = 0
                   DIVIDE VAR(IX) BY F2V GIVING NUM-Q
                   MOVE NUM-Q TO VAR(IX)
               END-IF
           END-IF.
      * the V7 Unix rand(): RAND-X = RAND-X * 1103515245 + 12345,
      * modulo 2**32, in pieces that fit 18 digits
       RAND-NEXT.
           COMPUTE NUM-Q = RAND-X * 16838.
           DIVIDE NUM-Q BY 65536 GIVING BIG-A REMAINDER NUM-R.
           COMPUTE BIG-A = NUM-R * 65536 + RAND-X * 20077 + 12345.
           DIVIDE BIG-A BY 4294967296 GIVING BIG-B REMAINDER RAND-X.
      *---------------------------------------------------------------
      * wdparse(command, &var[INP_W1], &var[INP_N1], 0)
      *---------------------------------------------------------------
       WDPARSE-USER.
           MOVE ZERO TO VAR(122) VAR(123) NUMNUMS NW.
           MOVE 1 TO WP-POS.
           MOVE "N" TO WP-STOP.
           PERFORM UNTIL NW > 4 OR WP-STOP = "Y"
               PERFORM WP-TOKEN
               IF WK-LEN = 0
                   MOVE "Y" TO WP-STOP
               ELSE
                   PERFORM WP-WORD
               END-IF
           END-PERFORM.
           MOVE NW TO K.
           PERFORM UNTIL K > 4
               ADD 1 TO K
               MOVE ZERO TO WP-W(K)
               MOVE SPACES TO INWRD(K)
           END-PERFORM.
           MOVE WP-W(1) TO VAR(103).
           MOVE WP-W(2) TO VAR(104).
           MOVE WP-W(3) TO VAR(105).
           MOVE WP-W(4) TO VAR(106).
           MOVE WP-W(5) TO VAR(107).
           MOVE NW TO VAR(108).
      * the next word of COM-BUF from WP-POS, into WK-WORD; one
      * delimiter is consumed, as movchars() does
       WP-TOKEN.
           MOVE SPACES TO WK-WORD.
           MOVE ZERO TO WK-LEN.
           MOVE "N" TO WP-END.
           PERFORM UNTIL WP-POS > COM-LEN OR WP-END = "Y"
               MOVE COM-CH(WP-POS) TO IN-C
               ADD 1 TO WP-POS
               IF IN-C = " " OR IN-C = "^" OR IN-C = ","
                   OR IN-C = "." OR IN-C = ";" OR IN-C = "!"
                   OR IN-C = "?"
                   MOVE "Y" TO WP-END
               ELSE
                   IF WK-LEN < 48
                       ADD 1 TO WK-LEN
                       MOVE IN-C TO WK-CH(WK-LEN)
                   END-IF
               END-IF
           END-PERFORM.
       WP-WORD.
           PERFORM WHICH.
           IF WK-RESULT > 0
               ADD 1 TO NW
               MOVE WK-RESULT TO WP-W(NW)
               MOVE WK-WORD TO INWRD(NW)
           ELSE
               IF (WK-CH(1) = "-" OR (WK-CH(1) NOT < "0"
                   AND WK-CH(1) NOT > "9")) AND NUMNUMS < 2
                   ADD 1 TO NW
                   MOVE WK-WORD TO INWRD(NW)
                   MOVE WK-WORD TO ATOI-BUF
                   PERFORM ATOI
                   IF NUMNUMS = 0
                       MOVE 36 TO WP-W(NW)
                       MOVE ATOI-VAL TO VAR(122)
                   ELSE
                       MOVE 37 TO WP-W(NW)
                       MOVE ATOI-VAL TO VAR(123)
                   END-IF
                   ADD 1 TO NUMNUMS
               END-IF
           END-IF.
      * atoi(ATOI-BUF): ATOI-VAL
       ATOI.
           MOVE ZERO TO ATOI-VAL.
           MOVE 1 TO ATOI-POS.
           MOVE "N" TO ATOI-NEG.
           PERFORM UNTIL ATOI-POS > 48 OR ATOI-CH(ATOI-POS) NOT = " "
               ADD 1 TO ATOI-POS
           END-PERFORM.
           IF ATOI-POS NOT > 48
               IF ATOI-CH(ATOI-POS) = "-" OR ATOI-CH(ATOI-POS) = "+"
                   IF ATOI-CH(ATOI-POS) = "-"
                       MOVE "Y" TO ATOI-NEG
                   END-IF
                   ADD 1 TO ATOI-POS
               END-IF
           END-IF.
           PERFORM UNTIL ATOI-POS > 48
               IF ATOI-CH(ATOI-POS) NOT < "0"
                   AND ATOI-CH(ATOI-POS) NOT > "9"
                   MOVE ATOI-CH(ATOI-POS) TO ATOI-DIG
                   IF ATOI-VAL < 99999999
                       COMPUTE ATOI-VAL = ATOI-VAL * 10 + ATOI-DIG
                   END-IF
                   ADD 1 TO ATOI-POS
               ELSE
                   MOVE 99 TO ATOI-POS
               END-IF
           END-PERFORM.
           IF ATOI-NEG = "Y"
               COMPUTE ATOI-VAL = 0 - ATOI-VAL.
      * the command after its first word (movchars(com, com, fldels))
       GET-ARG.
           MOVE SPACES TO ARG-BUF.
           MOVE ZERO TO ARG-LEN.
           MOVE 1 TO K.
           PERFORM UNTIL K > COM-LEN OR COM-CH(K) = " "
               ADD 1 TO K
           END-PERFORM.
           ADD 1 TO K.
           PERFORM UNTIL K > COM-LEN
               ADD 1 TO ARG-LEN
               MOVE COM-CH(K) TO ARG-CH(ARG-LEN)
               ADD 1 TO K
           END-PERFORM.
      *---------------------------------------------------------------
      * objdesc(): OD-BUF/OD-LEN for word OD-W.  OD-PRE-MODE 0 is a
      * location description (pre == 0); OD-ART-MODE 0 the default
      * article (art == 0)
      *---------------------------------------------------------------
       OBJDESC.
           MOVE SPACES TO OD-BUF.
           MOVE ZERO TO OD-LEN.
           MOVE WA-FLG(OD-W) TO FB-FLG.
           PERFORM FLAG-BITS.
           IF FB-ASIS = "Y"
               MOVE WT(OD-W) TO CPY-SRC
               PERFORM OD-APPEND-CPY
           ELSE
               IF OD-PRE-MODE = 0
                   PERFORM WORD-CLASS
                   IF OD-CLASS = 3
                       MOVE "There are " TO STR-BUF
                       MOVE 10 TO STR-LEN
                   ELSE
                       MOVE "There is " TO STR-BUF
                       MOVE 9 TO STR-LEN
                   END-IF
                   PERFORM OD-APPEND-STR
               ELSE
                   MOVE OD-PRE TO STR-BUF
                   MOVE OD-PRE-LEN TO STR-LEN
                   PERFORM OD-APPEND-STR
                   IF FB-DONLY = "Y"
                       ADD 1 TO OD-W
                       MOVE WA-FLG(OD-W) TO FB-FLG
                       PERFORM FLAG-BITS
                   END-IF
               END-IF
               IF FB-NOART = "N" AND FB-ASIS = "N"
                   IF OD-ART-MODE = 1
                       MOVE OD-ART TO STR-BUF
                       MOVE OD-ART-LEN TO STR-LEN
                   ELSE
                       PERFORM WORD-CLASS
                       IF OD-CLASS = 1
                           MOVE "a " TO STR-BUF
                           MOVE 2 TO STR-LEN
                       END-IF
                       IF OD-CLASS = 2
                           MOVE "an " TO STR-BUF
                           MOVE 3 TO STR-LEN
                       END-IF
                       IF OD-CLASS = 3
                           MOVE "some " TO STR-BUF
                           MOVE 5 TO STR-LEN
                       END-IF
                   END-IF
                   PERFORM OD-APPEND-STR
               END-IF
               MOVE WT(OD-W) TO CPY-SRC
               PERFORM OD-APPEND-CPY
               MOVE OD-POST TO STR-BUF
               MOVE OD-POST-LEN TO STR-LEN
               PERFORM OD-APPEND-STR
           END-IF.
           INSPECT OD-BUF REPLACING ALL "^" BY " ".
       OD-APPEND-STR.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > STR-LEN
               IF OD-LEN < 200
                   ADD 1 TO OD-LEN
                   MOVE STR-CH(STR-I) TO OD-CH(OD-LEN)
               END-IF
           END-PERFORM.
       OD-APPEND-CPY.
           PERFORM CPY-LENGTH.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > CPY-LEN
               IF OD-LEN < 200
                   ADD 1 TO OD-LEN
                   MOVE CPY-CH(STR-I) TO OD-CH(OD-LEN)
               END-IF
           END-PERFORM.
      * class(OD-W): 1 singular, consonant; 2 singular, vowel; 3 plural
       WORD-CLASS.
           MOVE WT(OD-W) TO CPY-SRC.
           PERFORM CPY-LENGTH.
           MOVE CPY-CH(1) TO OD-FIRST.
           MOVE " " TO OD-LAST.
           IF CPY-LEN > 0
               MOVE CPY-CH(CPY-LEN) TO OD-LAST.
           MOVE 1 TO OD-CLASS.
           IF OD-FIRST = "a" OR OD-FIRST = "e" OR OD-FIRST = "i"
               OR OD-FIRST = "o" OR OD-FIRST = "u"
               MOVE 2 TO OD-CLASS.
           IF FB-SING = "N" AND OD-LAST = "s"
               MOVE 3 TO OD-CLASS.
           IF FB-PLUR = "Y"
               MOVE 3 TO OD-CLASS.
      * the w_flg bits of FB-FLG
       FLAG-BITS.
           MOVE "N" TO FB-SING FB-PLUR FB-NOART FB-ASIS FB-DONLY.
           DIVIDE FB-FLG BY 32 GIVING NUM-Q REMAINDER FB-REST.
           IF FB-REST > 15
               MOVE "Y" TO FB-DONLY
               SUBTRACT 16 FROM FB-REST.
           IF FB-REST > 7
               MOVE "Y" TO FB-ASIS
               SUBTRACT 8 FROM FB-REST.
           IF FB-REST > 3
               MOVE "Y" TO FB-NOART
               SUBTRACT 4 FROM FB-REST.
           IF FB-REST > 1
               MOVE "Y" TO FB-PLUR
               SUBTRACT 2 FROM FB-REST.
           IF FB-REST > 0
               MOVE "Y" TO FB-SING.
      *---------------------------------------------------------------
      * takeobj(OBJ-I) and inventory()
      *---------------------------------------------------------------
       TAKEOBJ.
           IF WA-LOC(OBJ-I) = VAR(101)
               MOVE ZERO TO CNT
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > W-COUNT
                   IF WA-USED(K) = "Y" AND WA-LOC(K) < 0
                       ADD 1 TO CNT
                   END-IF
               END-PERFORM
               MOVE CNT TO VAR(109)
               IF CNT NOT < VAR(110)
                   MOVE "You can't carry anything more;" TO STR-BUF
                   PERFORM OUT-TRIM
                   MOVE " perhaps you should drop something."
                       TO STR-BUF
                   MOVE 35 TO STR-LEN
                   PERFORM OUT-STR
                   PERFORM OUT-NEWLINE
               ELSE
                   MOVE -1 TO WA-LOC(OBJ-I)
                   ADD 1 TO VAR(109)
                   MOVE "Done" TO STR-BUF
                   PERFORM OUT-TRIM
                   PERFORM OUT-NEWLINE
               END-IF
           ELSE
               MOVE 1 TO OD-PRE-MODE OD-ART-MODE
               MOVE OBJ-I TO OD-W
               IF WA-LOC(OBJ-I) < 0
                   MOVE "You're already carrying " TO OD-PRE
                   MOVE 24 TO OD-PRE-LEN
                   MOVE "the " TO OD-ART
                   MOVE 4 TO OD-ART-LEN
                   MOVE ZERO TO OD-POST-LEN
                   PERFORM OBJDESC
                   PERFORM OUT-OBJDESC
                   MOVE "!" TO OC-C
               ELSE
                   MOVE "I don't see " TO OD-PRE
                   MOVE 12 TO OD-PRE-LEN
                   MOVE "any " TO OD-ART
                   MOVE 4 TO OD-ART-LEN
                   MOVE " here" TO OD-POST
                   MOVE 5 TO OD-POST-LEN
                   PERFORM OBJDESC
                   PERFORM OUT-OBJDESC
                   MOVE "." TO OC-C
               END-IF
               PERFORM OUT-CHAR
               PERFORM OUT-NEWLINE.
       INVENTORY.
           MOVE ZERO TO J.
           PERFORM VARYING OBJ-I FROM 1 BY 1 UNTIL OBJ-I > W-COUNT
               IF WA-LOC(OBJ-I) < 0
                   IF J = 0
                       MOVE "You are carrying " TO STR-BUF
                   ELSE
                       MOVE "             and " TO STR-BUF
                   END-IF
                   MOVE 17 TO STR-LEN
                   PERFORM OUT-STR
                   ADD 1 TO J
                   MOVE 1 TO OD-PRE-MODE
                   MOVE 0 TO OD-ART-MODE
                   MOVE ZERO TO OD-PRE-LEN OD-POST-LEN
                   MOVE OBJ-I TO OD-W
                   PERFORM OBJDESC
                   PERFORM OUT-OBJDESC
                   PERFORM OUT-NEWLINE
               END-IF
           END-PERFORM.
           IF J = 0
               MOVE "You're empty-handed" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE.
      *---------------------------------------------------------------
      * quit(NUM-OUT)
      *---------------------------------------------------------------
       DO-QUIT.
           IF NUM-OUT = -1
               MOVE "You wandered to " TO STR-BUF
               MOVE 16 TO STR-LEN
               PERFORM OUT-STR
               MOVE VAR(125) TO NUM-OUT
               PERFORM OUT-NUM
               MOVE " place" TO STR-BUF
               MOVE 6 TO STR-LEN
               PERFORM OUT-STR
               IF VAR(125) NOT = 1
                   MOVE "s" TO OC-C
                   PERFORM OUT-CHAR
               END-IF
               MOVE " in " TO STR-BUF
               MOVE 4 TO STR-LEN
               PERFORM OUT-STR
               MOVE VAR(124) TO NUM-OUT
               PERFORM OUT-NUM
               MOVE " moves." TO STR-BUF
               MOVE 7 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE.
           MOVE "Y" TO QUIT-NOW.
      *---------------------------------------------------------------
      * save() and restore(): one saved game, in the WSAVE file
      *---------------------------------------------------------------
       SAVE-FILE-NAME.
           PERFORM GET-ARG.
           MOVE SPACES TO SAVE-NAME.
           MOVE ZERO TO SAVE-NAME-LEN.
           IF ARG-LEN = 0
               MOVE WORLD-NAME TO STR-BUF
               INSPECT STR-BUF REPLACING
                   ALL "A" BY "a" ALL "B" BY "b" ALL "C" BY "c"
                   ALL "D" BY "d" ALL "E" BY "e" ALL "F" BY "f"
                   ALL "G" BY "g" ALL "H" BY "h" ALL "I" BY "i"
                   ALL "J" BY "j" ALL "K" BY "k" ALL "L" BY "l"
                   ALL "M" BY "m" ALL "N" BY "n" ALL "O" BY "o"
                   ALL "P" BY "p" ALL "Q" BY "q" ALL "R" BY "r"
                   ALL "S" BY "s" ALL "T" BY "t" ALL "U" BY "u"
                   ALL "V" BY "v" ALL "W" BY "w" ALL "X" BY "x"
                   ALL "Y" BY "y" ALL "Z" BY "z"
               MOVE 1 TO STR-I
               PERFORM UNTIL STR-I > 10 OR STR-CH(STR-I) = " "
                   ADD 1 TO SAVE-NAME-LEN
                   MOVE STR-CH(STR-I) TO SAVE-NAME-CH(SAVE-NAME-LEN)
                   ADD 1 TO STR-I
               END-PERFORM
               MOVE ".save" TO STR-BUF
               PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > 5
                   ADD 1 TO SAVE-NAME-LEN
                   MOVE STR-CH(STR-I) TO SAVE-NAME-CH(SAVE-NAME-LEN)
               END-PERFORM
           ELSE
               PERFORM VARYING STR-I FROM 1 BY 1
                   UNTIL STR-I > ARG-LEN OR STR-I > 40
                   ADD 1 TO SAVE-NAME-LEN
                   MOVE ARG-CH(STR-I) TO SAVE-NAME-CH(SAVE-NAME-LEN)
               END-PERFORM.
       OUT-SAVE-NAME.
           MOVE QUOTE TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM VARYING STR-I FROM 1 BY 1
               UNTIL STR-I > SAVE-NAME-LEN
               MOVE SAVE-NAME-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
           MOVE QUOTE TO OC-C.
           PERFORM OUT-CHAR.
       DO-SAVE.
           PERFORM SAVE-FILE-NAME.
           OPEN OUTPUT SAVE-FILE.
           IF SAVE-STATUS NOT = "00"
               MOVE "Can't open " TO STR-BUF
               MOVE 11 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-SAVE-NAME
               MOVE ", sorry" TO STR-BUF
               MOVE 7 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE
               GO TO DO-SAVE-EXIT.
           MOVE "Saving the current environment under the name "
               TO STR-BUF.
           MOVE 46 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-SAVE-NAME.
           MOVE " ..." TO STR-BUF.
           MOVE 4 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM READ-CLOCK.
           MOVE SPACES TO SREC.
           MOVE "H" TO SREC.
           MOVE SAVE-NAME TO SH-NAME.
           MOVE WORLD-NAME TO SH-WORLD.
           MOVE CTIME-BUF TO SH-TIME.
           PERFORM WRITE-SREC.
           MOVE SPACES TO SREC.
           MOVE "C" TO SREC.
           MOVE W-COUNT TO SC-WCOUNT.
           MOVE HISTI TO SC-HISTI.
           PERFORM WRITE-SREC.
           PERFORM VARYING I FROM 1 BY 6 UNTIL I > 128
               MOVE SPACES TO SREC
               MOVE "V" TO SREC
               MOVE I TO SV-START
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 6
                   COMPUTE K = I + J - 1
                   MOVE "+" TO SV-SIGN(J)
                   MOVE ZERO TO SV-VALUE(J)
                   IF K < 129
                       MOVE VAR(K) TO SV-VALUE(J)
                       IF VAR(K) < 0
                           MOVE "-" TO SV-SIGN(J)
                       END-IF
                   END-IF
               END-PERFORM
               PERFORM WRITE-SREC
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 8 UNTIL I > 1024
               MOVE SPACES TO SREC
               MOVE "L" TO SREC
               MOVE I TO SL-START
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 8
                   COMPUTE K = I + J - 1
                   MOVE LSEEN(K) TO SL-SEEN(J)
                   MOVE "+" TO SL-SSIGN(J)
                   IF LSEEN(K) < 0
                       MOVE "-" TO SL-SSIGN(J)
                   END-IF
                   MOVE LSTATE(K) TO SL-STATE(J)
                   MOVE "+" TO SL-TSIGN(J)
                   IF LSTATE(K) < 0
                       MOVE "-" TO SL-TSIGN(J)
                   END-IF
               END-PERFORM
               PERFORM WRITE-SREC
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > W-COUNT
               MOVE SPACES TO SREC
               MOVE "W" TO SREC
               MOVE I TO SW-IDX
               MOVE WA-USED(I) TO SW-USED
               MOVE WA-SYN(I) TO SW-SYN
               MOVE WA-FLG(I) TO SW-FLG
               MOVE WA-LOC(I) TO SW-LOC
               MOVE "+" TO SW-LSIGN
               IF WA-LOC(I) < 0
                   MOVE "-" TO SW-LSIGN
               END-IF
               MOVE WT(I) TO SW-WORD
               PERFORM WRITE-SREC
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 128
               IF HIST(I) NOT = SPACES
                   MOVE SPACES TO SREC
                   MOVE "Y" TO SREC
                   MOVE I TO SY-IDX
                   MOVE HIST(I) TO SY-TEXT
                   PERFORM WRITE-SREC
               END-IF
           END-PERFORM.
           MOVE "E" TO SREC.
           PERFORM WRITE-SREC.
           CLOSE SAVE-FILE.
           PERFORM OUT-NEWLINE.
       DO-SAVE-EXIT.
           EXIT.
       WRITE-SREC.
           MOVE "000000000000" TO SR-PREFIX.
           MOVE SREC TO SR-DATA.
           WRITE SAVE-RECORD.
       DO-RESTORE.
           PERFORM SAVE-FILE-NAME.
           MOVE "Restoring from the file " TO STR-BUF.
           MOVE 24 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-SAVE-NAME.
           MOVE " " TO OC-C.
           PERFORM OUT-CHAR.
           MOVE "N" TO SAVE-OK.
           OPEN INPUT SAVE-FILE.
           IF SAVE-STATUS = "00"
               PERFORM READ-SREC
               IF SAVE-EOF = "N" AND SREC-T = "H"
                   AND SH-NAME = SAVE-NAME
                   MOVE "Y" TO SAVE-OK
               END-IF
               IF SAVE-OK = "N"
                   CLOSE SAVE-FILE
               END-IF
           END-IF.
           IF SAVE-OK = "N"
               MOVE "Can't open " TO STR-BUF
               MOVE 11 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-SAVE-NAME
               MOVE ", sorry" TO STR-BUF
               MOVE 7 TO STR-LEN
               PERFORM OUT-STR
               PERFORM OUT-NEWLINE
               MOVE "Y" TO QUIT-NOW
               GO TO DO-RESTORE-EXIT.
           MOVE "saved " TO STR-BUF.
           MOVE 6 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE SH-TIME TO STR-BUF.
           MOVE 24 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-NEWLINE.
           MOVE "." TO OC-C.
           PERFORM OUT-CHAR.
           IF SH-WORLD NOT = WORLD-NAME
               PERFORM RESTORE-WORLD.
           MOVE "." TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM READ-SREC.
           PERFORM RESTORE-ONE UNTIL SAVE-EOF = "Y".
           CLOSE SAVE-FILE.
           MOVE "." TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM OUT-NEWLINE.
           MOVE SPACES TO COM-BUF.
           MOVE "restore" TO COM-BUF.
           PERFORM BOSWELL.
           MOVE "N" TO PLACE-VALID.
           PERFORM INVENTORY.
       DO-RESTORE-EXIT.
           EXIT.
      * get_files() for the saved game's world, when it is not this one
       RESTORE-WORLD.
           MOVE "Restoring from a different world, (" TO STR-BUF.
           MOVE 35 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE SH-WORLD TO STR-BUF.
           PERFORM OUT-TRIM.
           MOVE " instead of " TO STR-BUF.
           MOVE 12 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE WORLD-NAME TO STR-BUF.
           PERFORM OUT-TRIM.
           MOVE ")" TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM OUT-NEWLINE.
           MOVE SH-WORLD TO WORLD-NAME.
           MOVE "N" TO INTRO-WANTED.
           PERFORM LOAD-WORLD THRU LOAD-WORLD-EXIT.
       RESTORE-ONE.
           IF SREC-T = "C"
               MOVE SC-WCOUNT TO W-COUNT
               MOVE SC-HISTI TO HISTI.
           IF SREC-T = "V"
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 6
                   COMPUTE K = SV-START + J - 1
                   IF K < 129
                       MOVE SV-VALUE(J) TO VAR(K)
                       IF SV-SIGN(J) = "-"
                           COMPUTE VAR(K) = 0 - VAR(K)
                       END-IF
                   END-IF
               END-PERFORM.
           IF SREC-T = "L"
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 8
                   COMPUTE K = SL-START + J - 1
                   MOVE SL-SEEN(J) TO LSEEN(K)
                   IF SL-SSIGN(J) = "-"
                       COMPUTE LSEEN(K) = 0 - LSEEN(K)
                   END-IF
                   MOVE SL-STATE(J) TO LSTATE(K)
                   IF SL-TSIGN(J) = "-"
                       COMPUTE LSTATE(K) = 0 - LSTATE(K)
                   END-IF
               END-PERFORM.
           IF SREC-T = "W"
               MOVE SW-IDX TO K
               MOVE SW-USED TO WA-USED(K)
               MOVE SW-SYN TO WA-SYN(K)
               MOVE SW-FLG TO WA-FLG(K)
               MOVE SW-LOC TO WA-LOC(K)
               IF SW-LSIGN = "-"
                   COMPUTE WA-LOC(K) = 0 - WA-LOC(K)
               END-IF
               MOVE SW-WORD TO WT(K).
           IF SREC-T = "Y"
               MOVE SY-TEXT TO HIST(SY-IDX).
           IF SREC-T = "E"
               MOVE "Y" TO SAVE-EOF
           ELSE
               PERFORM READ-SREC.
       READ-SREC.
           MOVE "N" TO SAVE-EOF.
           READ SAVE-FILE
               AT END MOVE "Y" TO SAVE-EOF.
           IF SAVE-STATUS NOT = "00"
               MOVE "Y" TO SAVE-EOF.
           MOVE SR-DATA TO SREC.
      *---------------------------------------------------------------
      * the clock: the NOW_ variables and ctime()
      *---------------------------------------------------------------
       READ-CLOCK.
           ACCEPT TODAY FROM DATE.
           ACCEPT NOW-TIME FROM TIME.
           IF TD-YY < 70
               COMPUTE T-YEAR = 2000 + TD-YY
           ELSE
               COMPUTE T-YEAR = 1900 + TD-YY.
           COMPUTE T-SECS = NT-HH * 3600 + NT-MI * 60 + NT-SS.
           MOVE T-YEAR TO Z-Y.
           MOVE TD-MM TO Z-M.
           IF Z-M < 3
               ADD 12 TO Z-M
               SUBTRACT 1 FROM Z-Y.
           DIVIDE Z-Y BY 100 GIVING Z-J REMAINDER Z-K.
           COMPUTE Z-H = TD-DD + ((13 * (Z-M + 1)) / 5) + Z-K
               + (Z-K / 4) + (Z-J / 4) + 5 * Z-J.
           DIVIDE Z-H BY 7 GIVING NUM-Q REMAINDER NUM-R.
           COMPUTE Z-H = NUM-R + 6.
           DIVIDE Z-H BY 7 GIVING NUM-Q REMAINDER NUM-R.
           MOVE NUM-R TO T-DOW.
           COMPUTE K = T-DOW + 1.
           MOVE DOW-NAME(K) TO CT-DOW.
           MOVE MON-NAME(TD-MM) TO CT-MON.
           MOVE TD-DD TO CT-DD.
           MOVE NT-HH TO CT-HH.
           MOVE NT-MI TO CT-MI.
           MOVE NT-SS TO CT-SS.
           MOVE T-YEAR TO CT-YYYY.
       UPDATE-TIME.
           PERFORM READ-CLOCK.
           COMPUTE VAR(111) = T-YEAR - 1900.
           MOVE TD-MM TO VAR(112).
           MOVE TD-DD TO VAR(113).
           MOVE T-DOW TO VAR(114).
           MOVE NT-HH TO VAR(115).
           MOVE NT-MI TO VAR(116).
           MOVE NT-SS TO VAR(117).
           COMPUTE NUM-A = T-SECS - T-THEN.
           IF NUM-A < 0
               ADD 86400 TO NUM-A.
           ADD NUM-A TO VAR(118).
           MOVE T-SECS TO T-THEN.
      *---------------------------------------------------------------
      * getcom(): the next command into COM-BUF; reads the screen
      * when the last line is used up.  boswell(): the history
      *---------------------------------------------------------------
       GET-COMMAND.
           MOVE ZERO TO COM-LEN.
           PERFORM UNTIL COM-LEN > 0 OR QUIT-NOW = "Y"
               IF LINE-PENDING = "N"
                   PERFORM READ-INPUT
               END-IF
               IF QUIT-NOW = "N"
                   PERFORM NEXT-SEGMENT
               END-IF
           END-PERFORM.
       GET-COMMAND-EXIT.
           EXIT.
       READ-INPUT.
           IF OUT-LEN > 0
               PERFORM OUT-NEWLINE.
           MOVE SPACES TO RAW-INPUT.
5250       MOVE "F3=Quit" TO SCR-INFO.
5250       PERFORM SCREEN-SHOW.
5250       IF SCR-F3 = "Y"
5250           MOVE "Y" TO QUIT-NOW.
5250       MOVE CMD OF SCREEN-I TO RAW-INPUT.
HOST       IF HOST-MARK NOT = SPACES
HOST           DISPLAY "@@PROMPT@@".
HOST       IF HOST-EOF = "N"
HOST           ACCEPT RAW-INPUT
HOST               ON EXCEPTION MOVE "Y" TO HOST-EOF
HOST           END-ACCEPT
HOST       END-IF.
HOST       IF HOST-EOF = "Y"
HOST           MOVE "quit" TO RAW-INPUT.
           PERFORM CLEAN-INPUT.
           MOVE 1 TO LINE-POS.
           MOVE "Y" TO LINE-PENDING.
      * getlin() on the input line: quotes, escapes, runs of spaces
       CLEAN-INPUT.
           MOVE 80 TO RAW-LEN.
           PERFORM UNTIL RAW-LEN = 0 OR RAW-CH(RAW-LEN) NOT = " "
               SUBTRACT 1 FROM RAW-LEN
           END-PERFORM.
           MOVE SPACES TO LINE-BUF.
           MOVE ZERO TO LINE-LEN.
           MOVE "N" TO IN-QUOTE IN-ESC.
           IF RAW-LEN > 0 AND RAW-CH(1) = ":"
               MOVE ZERO TO RAW-LEN.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > RAW-LEN
               MOVE RAW-CH(K) TO IN-C
               IF IN-ESC = "Y"
                   MOVE "N" TO IN-ESC
                   IF IN-C = " " OR IN-C = "n" OR IN-C = "t"
                       MOVE "^" TO IN-C
                   END-IF
                   IF IN-C NOT = "r" AND IN-C NOT = "b"
                       PERFORM LINE-ADD
                   END-IF
               ELSE
                   IF IN-C = QUOTE
                       IF IN-QUOTE = "Y"
                           MOVE "N" TO IN-QUOTE
                       ELSE
                           MOVE "Y" TO IN-QUOTE
                       END-IF
                   ELSE
                       IF IN-C = "\"
                           MOVE "Y" TO IN-ESC
                       ELSE
                           IF IN-C = "^"
                               MOVE " " TO IN-C
                           END-IF
                           IF IN-QUOTE = "Y" AND IN-C = " "
                               MOVE "^" TO IN-C
                           END-IF
                           IF IN-C NOT = " " OR LINE-LEN = 0
                               OR LINE-CH(LINE-LEN) NOT = " "
                               PERFORM LINE-ADD
                           END-IF
                       END-IF
                   END-IF
               END-IF
           END-PERFORM.
       LINE-ADD.
           IF LINE-LEN < 80
               ADD 1 TO LINE-LEN
               MOVE IN-C TO LINE-CH(LINE-LEN).
      * the next ;-separated command of the line, lower-cased, with
      * its leading spaces skipped
       NEXT-SEGMENT.
           MOVE SPACES TO COM-BUF.
           MOVE ZERO TO COM-LEN.
           PERFORM UNTIL LINE-POS > LINE-LEN
               OR LINE-CH(LINE-POS) = ";"
               IF COM-LEN > 0 OR LINE-CH(LINE-POS) NOT = " "
                   ADD 1 TO COM-LEN
                   MOVE LINE-CH(LINE-POS) TO COM-CH(COM-LEN)
               END-IF
               ADD 1 TO LINE-POS
           END-PERFORM.
           IF LINE-POS > LINE-LEN
               MOVE "N" TO LINE-PENDING
           ELSE
               ADD 1 TO LINE-POS.
           INSPECT COM-BUF REPLACING
               ALL "A" BY "a" ALL "B" BY "b" ALL "C" BY "c"
               ALL "D" BY "d" ALL "E" BY "e" ALL "F" BY "f"
               ALL "G" BY "g" ALL "H" BY "h" ALL "I" BY "i"
               ALL "J" BY "j" ALL "K" BY "k" ALL "L" BY "l"
               ALL "M" BY "m" ALL "N" BY "n" ALL "O" BY "o"
               ALL "P" BY "p" ALL "Q" BY "q" ALL "R" BY "r"
               ALL "S" BY "s" ALL "T" BY "t" ALL "U" BY "u"
               ALL "V" BY "v" ALL "W" BY "w" ALL "X" BY "x"
               ALL "Y" BY "y" ALL "Z" BY "z".
       BOSWELL.
           COMPUTE K = HISTI + 1.
           MOVE COM-BUF TO HIST(K).
           ADD 1 TO HISTI.
           IF HISTI > 127
               MOVE ZERO TO HISTI.
      *---------------------------------------------------------------
      * texts: msglin()/msgpara() and msgfmt()
      *---------------------------------------------------------------
       PRINT-TEXT.
           PERFORM LOAD-TEXT.
           PERFORM MSGFMT.
           PERFORM VARYING MF-I FROM 1 BY 1 UNTIL MF-I > FMT-LEN
               MOVE FMT-CH(MF-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
           IF PT-NL = "Y"
               PERFORM OUT-NEWLINE.
      * the fragments of text PT-ID into MSG-BUF
       LOAD-TEXT.
           MOVE ZERO TO MSG-LEN.
           MOVE PT-ID TO TX-RRN.
           MOVE "N" TO MF-DONE.
           PERFORM UNTIL MF-DONE = "Y"
               PERFORM READ-TEXT-REC
               IF REC-CH(1) NOT = "T"
                   MOVE "Y" TO MF-DONE
               ELSE
                   PERFORM VARYING K FROM 1 BY 1 UNTIL K > RT-LEN
                       IF MSG-LEN < 4096
                           ADD 1 TO MSG-LEN
                           MOVE RT-CH(K) TO MSG-CH(MSG-LEN)
                       END-IF
                   END-PERFORM
                   IF RT-FLAG = "N" AND MSG-LEN < 4096
                       ADD 1 TO MSG-LEN
                       MOVE LOW-VALUE TO MSG-CH(MSG-LEN)
                   END-IF
                   IF RT-FLAG = "Z"
                       MOVE "Y" TO MF-DONE
                   END-IF
                   ADD 1 TO TX-RRN
               END-IF
           END-PERFORM.
       MSGFMT.
           MOVE ZERO TO FMT-LEN.
           MOVE 1 TO MF-I.
           PERFORM UNTIL MF-I > MSG-LEN
               MOVE MSG-CH(MF-I) TO MF-C
               ADD 1 TO MF-I
               IF MF-C = "%"
                   PERFORM MSGFMT-VAR
               ELSE
                   PERFORM FMT-ADD
               END-IF
           END-PERFORM.
      * after a %: %%, %NAME% or %N%
       MSGFMT-VAR.
           IF MF-I NOT > MSG-LEN AND MSG-CH(MF-I) = "%"
               ADD 1 TO MF-I
               PERFORM FMT-ADD
           ELSE
               MOVE SPACES TO WK-WORD
               MOVE ZERO TO WK-LEN
               MOVE MF-I TO K
               PERFORM UNTIL K > MSG-LEN OR MSG-CH(K) = "%"
                   IF WK-LEN < 48
                       ADD 1 TO WK-LEN
                       MOVE MSG-CH(K) TO WK-CH(WK-LEN)
                   END-IF
                   ADD 1 TO K
               END-PERFORM
               IF MF-I > MSG-LEN
                   MOVE "x" TO IN-C
               ELSE
                   MOVE MSG-CH(MF-I) TO IN-C
               END-IF
               IF IN-C NOT < "0" AND IN-C NOT > "9"
                   MOVE WK-WORD TO ATOI-BUF
                   PERFORM ATOI
                   COMPUTE IX = ATOI-VAL + 1
                   MOVE ZERO TO NUM-OUT
                   IF IX > 0 AND IX < 129
                       MOVE VAR(IX) TO NUM-OUT
                   END-IF
                   PERFORM FMT-NUM
               ELSE
                   MOVE WK-WORD TO WK-SPV
                   IF WK-LEN > 10
                       MOVE SPACES TO WK-SPV
                   END-IF
                   PERFORM WHICH-SPVAR
                   IF WK-SPRESULT > 101 AND WK-SPRESULT < 108
                       COMPUTE K = WK-SPRESULT - 101
                       MOVE INWRD(K) TO CPY-SRC
                       PERFORM CPY-LENGTH
                       PERFORM VARYING K FROM 1 BY 1
                           UNTIL K > CPY-LEN
                           MOVE CPY-CH(K) TO MF-C
                           PERFORM FMT-ADD
                       END-PERFORM
                   ELSE
                       IF WK-SPRESULT > 0
                           COMPUTE IX = WK-SPRESULT + 1
                           MOVE VAR(IX) TO NUM-OUT
                           PERFORM FMT-NUM
                       END-IF
                   END-IF
               END-IF
               PERFORM UNTIL MF-I > MSG-LEN OR MSG-CH(MF-I) = "%"
                   ADD 1 TO MF-I
               END-PERFORM
               ADD 1 TO MF-I
           END-IF.
       FMT-ADD.
           IF FMT-LEN < 4096
               ADD 1 TO FMT-LEN
               MOVE MF-C TO FMT-CH(FMT-LEN).
       FMT-NUM.
           MOVE NUM-OUT TO NUM-EDIT.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 10
               IF NUM-EDIT-CH(K) NOT = " "
                   MOVE NUM-EDIT-CH(K) TO MF-C
                   PERFORM FMT-ADD
               END-IF
           END-PERFORM.
      *---------------------------------------------------------------
      * output: printf() into OUT-LINE; OUT-NEWLINE ends the line.
      * In texts ^ is a tab; in words a space (OUT-CPY, OUT-OBJDESC)
      *---------------------------------------------------------------
       OUT-CHAR.
           IF OC-C = LOW-VALUE
               PERFORM OUT-NEWLINE
           ELSE
               IF OUT-LEN < 600
                   ADD 1 TO OUT-LEN
                   MOVE OC-C TO OUT-CH(OUT-LEN)
               END-IF
           END-IF.
       OUT-STR.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > STR-LEN
               MOVE STR-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
      * STR-BUF without its trailing spaces
       OUT-TRIM.
           MOVE 100 TO STR-LEN.
           PERFORM UNTIL STR-LEN = 0 OR STR-CH(STR-LEN) NOT = " "
               SUBTRACT 1 FROM STR-LEN
           END-PERFORM.
           PERFORM OUT-STR.
       OUT-COM.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > COM-LEN
               MOVE COM-CH(STR-I) TO OC-C
               IF OC-C = "^"
                   MOVE " " TO OC-C
               END-IF
               PERFORM OUT-CHAR
           END-PERFORM.
       OUT-CPY.
           PERFORM CPY-LENGTH.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > CPY-LEN
               MOVE CPY-CH(STR-I) TO OC-C
               IF OC-C = "^"
                   MOVE " " TO OC-C
               END-IF
               PERFORM OUT-CHAR
           END-PERFORM.
       OUT-OBJDESC.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > OD-LEN
               MOVE OD-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
       OUT-NUM.
           MOVE NUM-OUT TO NUM-EDIT.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 10
               IF NUM-EDIT-CH(K) NOT = " "
                   MOVE NUM-EDIT-CH(K) TO OC-C
                   PERFORM OUT-CHAR
               END-IF
           END-PERFORM.
      * printf("%2d"): right-justified in NUM-WIDTH
       OUT-NUM-W.
           MOVE NUM-OUT TO NUM-EDIT.
           MOVE 1 TO NE-K.
           PERFORM UNTIL NE-K > 10 OR NUM-EDIT-CH(NE-K) NOT = " "
               ADD 1 TO NE-K
           END-PERFORM.
           IF NE-K > 11 - NUM-WIDTH
               COMPUTE NE-K = 11 - NUM-WIDTH.
           PERFORM UNTIL NE-K > 10
               MOVE NUM-EDIT-CH(NE-K) TO OC-C
               PERFORM OUT-CHAR
               ADD 1 TO NE-K
           END-PERFORM.
       OUT-NEWLINE.
           IF QUIT-NOW = "Y" AND SCR-F3 = "Y"
               MOVE ZERO TO OUT-LEN
           ELSE
HOST           PERFORM HOST-LINE
5250           PERFORM SCREEN-ADD-LINE
               MOVE ZERO TO OUT-LEN.
HOST   HOST-LINE.
HOST       INSPECT OUT-LINE REPLACING ALL "^" BY TAB-CHAR.
HOST       IF OUT-LEN = 0
HOST           DISPLAY " "
HOST       ELSE
HOST           DISPLAY OUT-LINE(1:OUT-LEN)
HOST       END-IF.
      *---------------------------------------------------------------
      * the 5250 screen: 22 lines of transcript, a command line
      *---------------------------------------------------------------
5250  * expand tabs, then wrap OUT-LINE into lines of 79
5250   SCREEN-ADD-LINE.
5250       MOVE ZERO TO EXP-LEN.
5250       PERFORM VARYING SC-K FROM 1 BY 1 UNTIL SC-K > OUT-LEN
5250           IF OUT-CH(SC-K) = "^"
5250               ADD 1 TO EXP-LEN
5250               MOVE " " TO EXP-CH(EXP-LEN)
5250               DIVIDE EXP-LEN BY 8 GIVING NUM-Q REMAINDER NUM-R
5250               PERFORM UNTIL NUM-R = 0
5250                   ADD 1 TO EXP-LEN
5250                   MOVE " " TO EXP-CH(EXP-LEN)
5250                   DIVIDE EXP-LEN BY 8 GIVING NUM-Q
5250                       REMAINDER NUM-R
5250               END-PERFORM
5250           ELSE
5250               ADD 1 TO EXP-LEN
5250               MOVE OUT-CH(SC-K) TO EXP-CH(EXP-LEN)
5250           END-IF
5250       END-PERFORM.
5250       IF EXP-LEN = 0
5250           MOVE SPACES TO PIECE
5250           PERFORM SCREEN-PUSH.
5250       MOVE 1 TO WRAP-POS.
5250       PERFORM UNTIL WRAP-POS > EXP-LEN
5250           COMPUTE WRAP-END = WRAP-POS + 78
5250           IF WRAP-END NOT < EXP-LEN
5250               MOVE EXP-LEN TO WRAP-CUT
5250           ELSE
5250               MOVE WRAP-END TO WRAP-CUT
5250               PERFORM UNTIL WRAP-CUT < WRAP-POS
5250                   OR EXP-CH(WRAP-CUT) = " "
5250                   SUBTRACT 1 FROM WRAP-CUT
5250               END-PERFORM
5250               IF WRAP-CUT < WRAP-POS
5250                   MOVE WRAP-END TO WRAP-CUT
5250               END-IF
5250           END-IF
5250           MOVE SPACES TO PIECE
5250           MOVE ZERO TO PC-LEN
5250           PERFORM UNTIL WRAP-POS > WRAP-CUT
5250               ADD 1 TO PC-LEN
5250               MOVE EXP-CH(WRAP-POS) TO PIECE-CH(PC-LEN)
5250               ADD 1 TO WRAP-POS
5250           END-PERFORM
5250           PERFORM SCREEN-PUSH
5250       END-PERFORM.
5250  * one line onto the transcript; a full page waits for Enter
5250   SCREEN-PUSH.
5250       IF SCR-NEW NOT < 22 AND QUIT-NOW = "N"
5250           MOVE "-- More --   Enter=continue   F3=Quit"
5250               TO SCR-INFO
5250           PERFORM SCREEN-SHOW
5250           IF SCR-F3 = "Y"
5250               MOVE "Y" TO QUIT-NOW
5250           END-IF
5250           MOVE ZERO TO SCR-NEW.
5250       PERFORM VARYING SC-K FROM 1 BY 1 UNTIL SC-K > 21
5250           COMPUTE SC-J = SC-K + 1
5250           MOVE SCR-L(SC-J) TO SCR-L(SC-K)
5250       END-PERFORM.
5250       MOVE PIECE TO SCR-L(22).
5250       ADD 1 TO SCR-NEW.
5250   SCREEN-SHOW.
5250       MOVE SCR-L(1) TO L01 OF SCREEN-O.
5250       MOVE SCR-L(2) TO L02 OF SCREEN-O.
5250       MOVE SCR-L(3) TO L03 OF SCREEN-O.
5250       MOVE SCR-L(4) TO L04 OF SCREEN-O.
5250       MOVE SCR-L(5) TO L05 OF SCREEN-O.
5250       MOVE SCR-L(6) TO L06 OF SCREEN-O.
5250       MOVE SCR-L(7) TO L07 OF SCREEN-O.
5250       MOVE SCR-L(8) TO L08 OF SCREEN-O.
5250       MOVE SCR-L(9) TO L09 OF SCREEN-O.
5250       MOVE SCR-L(10) TO L10 OF SCREEN-O.
5250       MOVE SCR-L(11) TO L11 OF SCREEN-O.
5250       MOVE SCR-L(12) TO L12 OF SCREEN-O.
5250       MOVE SCR-L(13) TO L13 OF SCREEN-O.
5250       MOVE SCR-L(14) TO L14 OF SCREEN-O.
5250       MOVE SCR-L(15) TO L15 OF SCREEN-O.
5250       MOVE SCR-L(16) TO L16 OF SCREEN-O.
5250       MOVE SCR-L(17) TO L17 OF SCREEN-O.
5250       MOVE SCR-L(18) TO L18 OF SCREEN-O.
5250       MOVE SCR-L(19) TO L19 OF SCREEN-O.
5250       MOVE SCR-L(20) TO L20 OF SCREEN-O.
5250       MOVE SCR-L(21) TO L21 OF SCREEN-O.
5250       MOVE SCR-L(22) TO L22 OF SCREEN-O.
5250       MOVE SCR-INFO TO INFO OF SCREEN-O.
5250       MOVE SPACES TO CMD OF SCREEN-O.
5250       MOVE "N" TO SCR-F3.
5250       WRITE SCREEN-RECORD FORMAT IS "SCREEN".
5250       READ SCREEN-FILE FORMAT IS "SCREEN".
5250       IF SCREEN-STATUS NOT = "00"
5250           MOVE "Y" TO SCR-F3.
5250       IF IN03 OF SCREEN-I = B"1"
5250           MOVE "Y" TO SCR-F3.
5250       MOVE ZERO TO SCR-NEW.
