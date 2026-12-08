       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADVENT.
      *****************************************************************
      * ADVENTURE/400 - the original 350-point Colossal Cave Adventure
      * (Will Crowther and Don Woods; C version by Jim Gillogly) for
      * OS/400 V1R1, OPM COBOL/400.
      *
      * A label-for-label translation of the Berkeley C version as
      * kept in NetBSD (src/games/adventure, revision 051ba035c1fa):
      * main.c, subr.c, vocab.c, io.c, done.c, init.c, wizard.c and
      * save.c.  Paragraphs carry the C function names and the
      * Fortran statement labels (L2000, L8000 ...) the C code keeps;
      * GO TO is used where the C code uses goto.  The database is the
      * reference's own (CAVEDB, built by tools/advent_db.py from what
      * reference/dumpdb exports).
      *
      * Copyright (c) 1991, 1993 The Regents of the University of
      * California.  All rights reserved.  This code is derived from
      * software contributed to Berkeley by Jim Gillogly at The Rand
      * Corporation.  The game was originally written in Fortran by
      * Will Crowther and Don Woods.  Redistribution and use subject
      * to the conditions in adventure/LICENSE-BSD-ADVENTURE.txt.
      *
      * V1R1 COBOL/400: no data item over 32767 bytes, no reference
      * modification, no INSPECT CONVERTING, no EVALUATE, no OCCURS
      * at level 01.  Lines tagged 5250 or HOST in columns 1-6 belong
      * to the AS/400 build or the GnuCOBOL test build only.
      *****************************************************************
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
5250       SELECT DB-FILE ASSIGN TO DATABASE-CAVEDB
HOST       SELECT DB-FILE ASSIGN TO "cavedb.rel"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY
               FILE STATUS IS REL-STATUS.
5250       SELECT SAVE-FILE ASSIGN TO DATABASE-ASAVE
HOST       SELECT SAVE-FILE ASSIGN TO "asave.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SAVE-STATUS.
5250       SELECT SCREEN-FILE ASSIGN TO WORKSTATION-ADVENTD
5250           ORGANIZATION IS TRANSACTION
5250           ACCESS MODE IS SEQUENTIAL
5250           FILE STATUS IS SCREEN-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  DB-FILE LABEL RECORDS ARE STANDARD.
       01  DB-RECORD.
           02 DB-PREFIX             PIC X(12).
           02 DB-DATA               PIC X(80).
       FD  SAVE-FILE LABEL RECORDS ARE STANDARD.
       01  SAVE-RECORD.
           02 SR-PREFIX             PIC X(12).
           02 SR-DATA               PIC X(80).
5250   FD  SCREEN-FILE.
5250   01  SCREEN-RECORD.
5250       COPY DDS-ALL-FORMATS OF ADVENTD.
       WORKING-STORAGE SECTION.
      *---------------------------------------------------------------
      * files and the database record layouts
      *---------------------------------------------------------------
       01 REL-KEY                   PIC 9(7).
       01 REL-STATUS                PIC XX.
       01 SAVE-STATUS               PIC XX.
       01 SCREEN-STATUS             PIC XX.
       01 RD-RRN                    PIC 9(7).
       01 TX-RRN                    PIC 9(7).
       01 REC                       PIC X(80).
       01 REC-CHARS REDEFINES REC.
           02 REC-CH                PIC X OCCURS 80 TIMES.
       01 REC-K REDEFINES REC.
           02 FILLER                PIC X.
           02 RK-NAME               PIC X(8).
           02 RK-SIGN               PIC X.
           02 RK-VALUE              PIC 9(9).
           02 FILLER                PIC X(61).
       01 REC-A REDEFINES REC.
           02 FILLER                PIC X.
           02 RA-NAME               PIC X(6).
           02 RA-INDEX              PIC 9(4).
           02 RA-SIGN               PIC X.
           02 RA-VALUE              PIC 9(9).
           02 FILLER                PIC X(59).
       01 REC-T REDEFINES REC.
           02 FILLER                PIC X.
           02 RT-LOC                PIC 9(3).
           02 RT-COND               PIC 9(5).
           02 RT-TLOC               PIC 9(4).
           02 RT-TVERB              PIC 9(4).
           02 FILLER                PIC X(63).
       01 REC-V REDEFINES REC.
           02 FILLER                PIC X.
           02 RV-SLOT               PIC 9(3).
           02 RV-VALUE              PIC 9(5).
           02 RV-WORD               PIC X(5).
           02 FILLER                PIC X(66).
       01 REC-D REDEFINES REC.
           02 FILLER                PIC X.
           02 RD-KIND               PIC X.
           02 RD-ID                 PIC 9(3).
           02 RD-SSIGN              PIC X.
           02 RD-SKIP               PIC 9.
           02 RD-REC                PIC 9(7).
           02 FILLER                PIC X(66).
       01 REC-F REDEFINES REC.
           02 FILLER                PIC X.
           02 RF-FLAG               PIC X.
           02 RF-LEN                PIC 9(2).
           02 FILLER                PIC X(76).
       01 RF-CHARS REDEFINES REC.
           02 FILLER                PIC X(4).
           02 RF-CH                 PIC X OCCURS 76 TIMES.
      *---------------------------------------------------------------
      * object and word numbers (init.c mnemonics; tools/advent_db.py
      * checks them against the reference)
      *---------------------------------------------------------------
       01 O-KEYS                    PIC S9(3) COMP-3 VALUE 1.
       01 O-LAMP                    PIC S9(3) COMP-3 VALUE 2.
       01 O-GRATE                   PIC S9(3) COMP-3 VALUE 3.
       01 O-CAGE                    PIC S9(3) COMP-3 VALUE 4.
       01 O-ROD                     PIC S9(3) COMP-3 VALUE 5.
       01 O-ROD2                    PIC S9(3) COMP-3 VALUE 6.
       01 O-STEPS                   PIC S9(3) COMP-3 VALUE 7.
       01 O-BIRD                    PIC S9(3) COMP-3 VALUE 8.
       01 O-DOOR                    PIC S9(3) COMP-3 VALUE 9.
       01 O-PILLOW                  PIC S9(3) COMP-3 VALUE 10.
       01 O-SNAKE                   PIC S9(3) COMP-3 VALUE 11.
       01 O-FISSUR                  PIC S9(3) COMP-3 VALUE 12.
       01 O-TABLET                  PIC S9(3) COMP-3 VALUE 13.
       01 O-CLAM                    PIC S9(3) COMP-3 VALUE 14.
       01 O-OYSTER                  PIC S9(3) COMP-3 VALUE 15.
       01 O-MAGZIN                  PIC S9(3) COMP-3 VALUE 16.
       01 O-DWARF                   PIC S9(3) COMP-3 VALUE 17.
       01 O-KNIFE                   PIC S9(3) COMP-3 VALUE 18.
       01 O-FOOD                    PIC S9(3) COMP-3 VALUE 19.
       01 O-BOTTLE                  PIC S9(3) COMP-3 VALUE 20.
       01 O-WATER                   PIC S9(3) COMP-3 VALUE 21.
       01 O-OIL                     PIC S9(3) COMP-3 VALUE 22.
       01 O-MIRROR                  PIC S9(3) COMP-3 VALUE 23.
       01 O-PLANT                   PIC S9(3) COMP-3 VALUE 24.
       01 O-PLANT2                  PIC S9(3) COMP-3 VALUE 25.
       01 O-AXE                     PIC S9(3) COMP-3 VALUE 28.
       01 O-DRAGON                  PIC S9(3) COMP-3 VALUE 31.
       01 O-CHASM                   PIC S9(3) COMP-3 VALUE 32.
       01 O-TROLL                   PIC S9(3) COMP-3 VALUE 33.
       01 O-TROLL2                  PIC S9(3) COMP-3 VALUE 34.
       01 O-BEAR                    PIC S9(3) COMP-3 VALUE 35.
       01 O-MESSAG                  PIC S9(3) COMP-3 VALUE 36.
       01 O-VEND                    PIC S9(3) COMP-3 VALUE 38.
       01 O-BATTER                  PIC S9(3) COMP-3 VALUE 39.
       01 O-NUGGET                  PIC S9(3) COMP-3 VALUE 50.
       01 O-COINS                   PIC S9(3) COMP-3 VALUE 54.
       01 O-CHEST                   PIC S9(3) COMP-3 VALUE 55.
       01 O-EGGS                    PIC S9(3) COMP-3 VALUE 56.
       01 O-TRIDNT                  PIC S9(3) COMP-3 VALUE 57.
       01 O-VASE                    PIC S9(3) COMP-3 VALUE 58.
       01 O-EMRALD                  PIC S9(3) COMP-3 VALUE 59.
       01 O-PYRAM                   PIC S9(3) COMP-3 VALUE 60.
       01 O-PEARL                   PIC S9(3) COMP-3 VALUE 61.
       01 O-RUG                     PIC S9(3) COMP-3 VALUE 62.
       01 O-SPICES                  PIC S9(3) COMP-3 VALUE 63.
       01 O-CHAIN                   PIC S9(3) COMP-3 VALUE 64.
       01 M-BACK                    PIC S9(3) COMP-3 VALUE 8.
       01 M-LOOK                    PIC S9(3) COMP-3 VALUE 57.
       01 M-CAVE                    PIC S9(3) COMP-3 VALUE 67.
       01 M-NULL                    PIC S9(3) COMP-3 VALUE 21.
       01 M-ENTRNC                  PIC S9(3) COMP-3 VALUE 64.
       01 M-DPRSSN                  PIC S9(3) COMP-3 VALUE 63.
       01 V-POUR                    PIC S9(3) COMP-3 VALUE 13.
       01 V-SAY                     PIC S9(3) COMP-3 VALUE 3.
       01 V-LOCK                    PIC S9(3) COMP-3 VALUE 6.
       01 V-THROW                   PIC S9(3) COMP-3 VALUE 17.
       01 V-FIND                    PIC S9(3) COMP-3 VALUE 19.
       01 V-INVENT                  PIC S9(3) COMP-3 VALUE 20.
      *---------------------------------------------------------------
      * the game state: the C globals (hdr.h, init.c).  Arrays keep
      * the C indices; element 0 of a C array is the separate field
      * named ...-0 where the C code can reach it.
      *---------------------------------------------------------------
      * the number of scalars below RANDX, for the save records
       01 G-SCALARS                 PIC 9(3) COMP-3 VALUE 51.
       01 G-STATE.
           02 LOC                   PIC S9(9) COMP-3.
           02 NEWLOC                PIC S9(9) COMP-3.
           02 OLDLOC                PIC S9(9) COMP-3.
           02 OLDLC2                PIC S9(9) COMP-3.
           02 WZDARK                PIC S9(9) COMP-3.
           02 GAVEUP                PIC S9(9) COMP-3.
           02 KQ                    PIC S9(9) COMP-3.
           02 K                     PIC S9(9) COMP-3.
           02 K2                    PIC S9(9) COMP-3.
           02 VERB                  PIC S9(9) COMP-3.
           02 OBJ                   PIC S9(9) COMP-3.
           02 SPK                   PIC S9(9) COMP-3.
           02 BLKLIN                PIC S9(9) COMP-3.
           02 SAVEDAY               PIC S9(9) COMP-3.
           02 SAVET                 PIC S9(9) COMP-3.
           02 MXSCOR                PIC S9(9) COMP-3.
           02 LATNCY                PIC S9(9) COMP-3.
           02 CLSSES                PIC S9(9) COMP-3.
           02 HNTMAX                PIC S9(9) COMP-3.
           02 MAXTRS                PIC S9(9) COMP-3.
           02 TALLY-N                 PIC S9(9) COMP-3.
           02 TALLY2                PIC S9(9) COMP-3.
           02 CHLOC                 PIC S9(9) COMP-3.
           02 CHLOC2                PIC S9(9) COMP-3.
           02 DFLAG                 PIC S9(9) COMP-3.
           02 DALTLC                PIC S9(9) COMP-3.
           02 STICK                 PIC S9(9) COMP-3.
           02 DTOTAL                PIC S9(9) COMP-3.
           02 ATTACK                PIC S9(9) COMP-3.
           02 TURNS                 PIC S9(9) COMP-3.
           02 LMWARN                PIC S9(9) COMP-3.
           02 IWEST                 PIC S9(9) COMP-3.
           02 KNFLOC                PIC S9(9) COMP-3.
           02 DETAIL-N                PIC S9(9) COMP-3.
           02 ABBNUM                PIC S9(9) COMP-3.
           02 MAXDIE                PIC S9(9) COMP-3.
           02 NUMDIE                PIC S9(9) COMP-3.
           02 HOLDNG                PIC S9(9) COMP-3.
           02 DKILL                 PIC S9(9) COMP-3.
           02 FOOBAR                PIC S9(9) COMP-3.
           02 BONUS                 PIC S9(9) COMP-3.
           02 CLOCK1                PIC S9(9) COMP-3.
           02 CLOCK2                PIC S9(9) COMP-3.
           02 SAVED                 PIC S9(9) COMP-3.
           02 CLOSNG                PIC S9(9) COMP-3.
           02 PANIC                 PIC S9(9) COMP-3.
           02 CLOSED                PIC S9(9) COMP-3.
           02 SCORNG                PIC S9(9) COMP-3.
           02 DEMO                  PIC S9(9) COMP-3.
           02 LAMP-LIMIT                 PIC S9(9) COMP-3.
           02 YEA                   PIC S9(9) COMP-3.
           02 RANDX                 PIC S9(18) COMP-3.
       01 G-STATE-TABLE REDEFINES G-STATE.
           02 G-SCALAR              PIC S9(9) COMP-3 OCCURS 51 TIMES.
           02 FILLER                PIC X(10).
       01 OBJ-TABLES.
           02 PLACE                 PIC S9(5) COMP-3 OCCURS 100 TIMES.
           02 PROP                  PIC S9(5) COMP-3 OCCURS 100 TIMES.
           02 FIXED-AT              PIC S9(5) COMP-3 OCCURS 100 TIMES.
           02 PLAC                  PIC S9(5) COMP-3 OCCURS 100 TIMES.
           02 FIXD                  PIC S9(5) COMP-3 OCCURS 100 TIMES.
           02 PTXT                  PIC 9 OCCURS 100 TIMES.
           02 LINKS                 PIC S9(5) COMP-3 OCCURS 200 TIMES.
       01 LOC-TABLES.
           02 ATLOC                 PIC S9(5) COMP-3 OCCURS 140 TIMES.
           02 CONDB                 PIC S9(7) COMP-3 OCCURS 140 TIMES.
           02 ABB                   PIC S9(7) COMP-3 OCCURS 140 TIMES.
           02 STXT                  PIC 9 OCCURS 140 TIMES.
           02 TRV-FIRST             PIC 9(4) COMP-3 OCCURS 140 TIMES.
       01 MISC-TABLES.
           02 ACTSPK                PIC S9(5) COMP-3 OCCURS 34 TIMES.
           02 CVAL                  PIC S9(5) COMP-3 OCCURS 11 TIMES.
           02 DSEEN                 PIC S9(3) COMP-3 OCCURS 6 TIMES.
           02 DLOC                  PIC S9(5) COMP-3 OCCURS 6 TIMES.
           02 ODLOC                 PIC S9(5) COMP-3 OCCURS 6 TIMES.
           02 TK                    PIC S9(5) COMP-3 OCCURS 20 TIMES.
           02 HINTS                 PIC S9(5) COMP-3 OCCURS 99 TIMES.
           02 HINTED                PIC S9(3) COMP-3 OCCURS 19 TIMES.
           02 HINTLC                PIC S9(5) COMP-3 OCCURS 19 TIMES.
           02 SETBIT                PIC S9(7) COMP-3 OCCURS 15 TIMES.
      * index 0 of the C arrays that the C code can reach
       01 ZERO-SLOTS.
           02 ATLOC-0               PIC S9(5) COMP-3.
           02 CONDB-0               PIC S9(7) COMP-3.
           02 ABB-0                 PIC S9(7) COMP-3.
           02 LINKS-0               PIC S9(5) COMP-3.
           02 TK-0                  PIC S9(5) COMP-3.
           02 HINTS-0               PIC S9(5) COMP-3.
           02 HINTED-0              PIC S9(3) COMP-3.
           02 HINTLC-0              PIC S9(5) COMP-3.
           02 SETBIT-0              PIC S9(7) COMP-3.
      * travel[]: the lists, one after another; TRV-NEXT 0 ends one
       01 TRAVEL-TABLE.
           02 TRV OCCURS 750 TIMES.
              03 TRV-COND           PIC S9(5) COMP-3.
              03 TRV-TLOC           PIC S9(5) COMP-3.
              03 TRV-TVERB          PIC S9(5) COMP-3.
              03 TRV-NEXT           PIC 9(4) COMP-3.
       01 TRV-COUNT                 PIC 9(4) COMP-3.
       01 TKK                       PIC 9(4) COMP-3.
      * voc[]: the vocabulary hash table, slots 0-511 as 1-512
       01 VOC-TABLE.
           02 VOC OCCURS 512 TIMES.
              03 VOC-VAL            PIC S9(5) COMP-3.
              03 VOC-WORD           PIC X(5).
      * the text directory: record numbers of each text's first
      * fragment (0: no text).  P texts by object and skip -1..9.
       01 TEXT-DIR.
           02 TD-L                  PIC 9(7) COMP-3 OCCURS 140 TIMES.
           02 TD-S                  PIC 9(7) COMP-3 OCCURS 140 TIMES.
           02 TD-R                  PIC 9(7) COMP-3 OCCURS 204 TIMES.
           02 TD-M                  PIC 9(7) COMP-3 OCCURS 34 TIMES.
           02 TD-C                  PIC 9(7) COMP-3 OCCURS 11 TIMES.
       01 TEXT-DIR-P.
           02 TD-POBJ OCCURS 100 TIMES.
              03 TD-P               PIC 9(7) COMP-3 OCCURS 11 TIMES.
      *---------------------------------------------------------------
      * work fields: arguments and results of the C functions
      *---------------------------------------------------------------
       01 FN-FIELDS.
           02 TOT-OBJ               PIC S9(9) COMP-3.
           02 TOT-RES               PIC 9.
           02 HERE-OBJ              PIC S9(9) COMP-3.
           02 HERE-RES              PIC 9.
           02 AT-OBJ                PIC S9(9) COMP-3.
           02 AT-RES                PIC 9.
           02 LIQ-I                 PIC S9(9) COMP-3.
           02 LIQ-RES               PIC S9(9) COMP-3.
           02 LIQ2-P                PIC S9(9) COMP-3.
           02 LIQ2-RES              PIC S9(9) COMP-3.
           02 LQL-LOC               PIC S9(9) COMP-3.
           02 LQL-RES               PIC S9(9) COMP-3.
           02 LQL-I                 PIC S9(9) COMP-3.
           02 LQL-J                 PIC S9(9) COMP-3.
           02 LQL-L                 PIC S9(9) COMP-3.
           02 LQL-C                 PIC S9(9) COMP-3.
           02 BS-L                  PIC S9(9) COMP-3.
           02 BS-N                  PIC S9(9) COMP-3.
           02 BS-RES                PIC 9.
           02 FC-LOC                PIC S9(9) COMP-3.
           02 FC-RES                PIC 9.
           02 DK-RES                PIC 9.
           02 PCT-N                 PIC S9(9) COMP-3.
           02 PCT-RES               PIC 9.
           02 RAN-RANGE             PIC S9(9) COMP-3.
           02 RAN-RES               PIC S9(9) COMP-3.
           02 CA-OBJ                PIC S9(9) COMP-3.
           02 CA-WHERE              PIC S9(9) COMP-3.
           02 CA-TEMP               PIC S9(9) COMP-3.
           02 DR-OBJ                PIC S9(9) COMP-3.
           02 DR-WHERE              PIC S9(9) COMP-3.
           02 MV-OBJ                PIC S9(9) COMP-3.
           02 MV-WHERE              PIC S9(9) COMP-3.
           02 MV-FROM               PIC S9(9) COMP-3.
           02 JG-OBJ                PIC S9(9) COMP-3.
           02 JG-I                  PIC S9(9) COMP-3.
           02 JG-J                  PIC S9(9) COMP-3.
           02 PU-RES                PIC S9(9) COMP-3.
           02 FD-RC                 PIC S9(9) COMP-3.
           02 FD-I                  PIC S9(9) COMP-3.
           02 FD-J                  PIC S9(9) COMP-3.
           02 FD-KK                 PIC 9(4) COMP-3.
           02 MR-RC                 PIC S9(9) COMP-3.
           02 MR-LL1                PIC S9(9) COMP-3.
           02 MR-LL2                PIC S9(9) COMP-3.
           02 MB-RC                 PIC S9(9) COMP-3.
           02 MB-TK2                PIC 9(4) COMP-3.
           02 MB-J                  PIC 9(4) COMP-3.
           02 MB-LL                 PIC S9(9) COMP-3.
           02 SPC-RC                PIC S9(9) COMP-3.
           02 TR-RC                 PIC S9(9) COMP-3.
           02 TR-I                  PIC S9(9) COMP-3.
           02 CH-HINT               PIC S9(9) COMP-3.
           02 CH-IX                 PIC S9(9) COMP-3.
           02 CH-GO                 PIC X.
           02 SC-RES                PIC S9(9) COMP-3.
           02 SC-I                  PIC S9(9) COMP-3.
           02 SC-K                  PIC S9(9) COMP-3.
           02 SC-IX                 PIC S9(9) COMP-3.
           02 DIE-ENTRY             PIC S9(9) COMP-3.
           02 DIE-I                 PIC S9(9) COMP-3.
           02 DONE-ENTRY            PIC S9(9) COMP-3.
           02 DONE-I                PIC S9(9) COMP-3.
           02 YS-X                  PIC S9(9) COMP-3.
           02 YS-Y                  PIC S9(9) COMP-3.
           02 YS-Z                  PIC S9(9) COMP-3.
           02 YS-RES                PIC S9(9) COMP-3.
           02 YS-CH                 PIC X.
           02 YS-CHNL               PIC X.
           02 VB-TYPE               PIC S9(9) COMP-3.
           02 VB-RES                PIC S9(9) COMP-3.
           02 VB-HASH               PIC S9(9) COMP-3.
           02 VB-ADR                PIC S9(9) COMP-3.
           02 VB-SLEN               PIC S9(9) COMP-3.
           02 VB-MATCH              PIC X.
           02 VB-DONE               PIC X.
           02 VB-I                  PIC S9(9) COMP-3.
           02 VB-CODE               PIC S9(9) COMP-3.
           02 I                     PIC S9(9) COMP-3.
           02 J                     PIC S9(9) COMP-3.
           02 LL                    PIC S9(9) COMP-3.
           02 IX                    PIC S9(9) COMP-3.
           02 NQ                    PIC S9(18) COMP-3.
           02 NR                    PIC S9(18) COMP-3.
           02 BIG-A                 PIC S9(18) COMP-3.
           02 BIG-B                 PIC S9(18) COMP-3.
           02 KK-KIND               PIC X.
           02 KK-ID                 PIC S9(9) COMP-3.
       01 VB-WORD                   PIC X(20).
       01 VB-CHARS REDEFINES VB-WORD.
           02 VB-CH                 PIC X OCCURS 20 TIMES.
       01 VB-STORED                 PIC X(5).
       01 VB-STORED-CHARS REDEFINES VB-STORED.
           02 VB-SCH                PIC X OCCURS 5 TIMES.
      * the printable ASCII characters in code order, for vocab()'s
      * hash, which adds the ASCII codes of a word's characters
       01 ASCII-CHARS.
           02 FILLER PIC X(48) VALUE
               " !""#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNO".
           02 FILLER PIC X(47) VALUE
               "PQRSTUVWXYZ[\]^_`abcdefghijklmnopqrstuvwxyz{|}~".
       01 ASCII-TABLE REDEFINES ASCII-CHARS.
           02 ASCII-CH              PIC X OCCURS 95 TIMES.
      *---------------------------------------------------------------
      * the words of a command: getin()
      *---------------------------------------------------------------
       01 WD1                       PIC X(20).
       01 WD1-CHARS REDEFINES WD1.
           02 WD1-CH                PIC X OCCURS 20 TIMES.
       01 WD1-5 REDEFINES WD1.
           02 WD1-FIRST5            PIC X(5).
           02 FILLER                PIC X(15).
       01 WD1-LEN                   PIC S9(5) COMP-3.
       01 WD2                       PIC X(20).
       01 WD2-CHARS REDEFINES WD2.
           02 WD2-CH                PIC X OCCURS 20 TIMES.
       01 WD2-5 REDEFINES WD2.
           02 WD2-FIRST5            PIC X(5).
           02 FILLER                PIC X(15).
       01 WD2-LEN                   PIC S9(5) COMP-3.
       01 GI-FIRST                  PIC 9.
       01 GI-NUMCH                  PIC S9(5) COMP-3.
       01 GI-DONE                   PIC X.
       01 GI-MAIN                   PIC X.
       01 GI-RESTORED               PIC X.
      * the input line, read a character at a time (getchar())
       01 IN-LINE                   PIC X(80).
       01 IN-CHARS REDEFINES IN-LINE.
           02 IN-CH                 PIC X OCCURS 80 TIMES.
       01 IN-LEN                    PIC S9(5) COMP-3.
       01 IN-POS                    PIC S9(5) COMP-3.
       01 IN-HAVE                   PIC X.
       01 IN-EOF                    PIC X.
       01 GC                        PIC X.
       01 GC-NL                     PIC X.
       01 GC-EOF                    PIC X.
       01 LOWER-CHARS               PIC X(26)
           VALUE "abcdefghijklmnopqrstuvwxyz".
       01 LOWER-TABLE REDEFINES LOWER-CHARS.
           02 LOWER-CH              PIC X OCCURS 26 TIMES.
       01 UPPER-CHARS               PIC X(26)
           VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZ".
       01 UPPER-TABLE REDEFINES UPPER-CHARS.
           02 UPPER-CH              PIC X OCCURS 26 TIMES.
      *---------------------------------------------------------------
      * output: printf() into OUT-LINE; LOW-VALUE in text is a newline
      *---------------------------------------------------------------
       01 PT-KIND                   PIC X.
       01 PT-ID                     PIC S9(9) COMP-3.
       01 PT-SKIP                   PIC S9(9) COMP-3.
       01 PT-RRN                    PIC 9(7) COMP-3.
       01 PT-DONE                   PIC X.
       01 SP-MSG                    PIC S9(9) COMP-3.
       01 PS-OBJ                    PIC S9(9) COMP-3.
       01 PS-SKIP                   PIC S9(9) COMP-3.
       01 OUT-LINE.
           02 OUT-CH                PIC X OCCURS 300 TIMES.
       01 OUT-LEN                   PIC S9(5) COMP-3.
       01 OC-C                      PIC X.
       01 STR-BUF                   PIC X(80).
       01 STR-CHARS REDEFINES STR-BUF.
           02 STR-CH                PIC X OCCURS 80 TIMES.
       01 STR-LEN                   PIC S9(5) COMP-3.
       01 STR-I                     PIC S9(5) COMP-3.
       01 NUM-OUT                   PIC S9(9) COMP-3.
       01 NUM-EDIT                  PIC -(9)9.
       01 NUM-EDIT-X REDEFINES NUM-EDIT.
           02 NUM-EDIT-CH           PIC X OCCURS 10 TIMES.
       01 NE-K                      PIC S9(5) COMP-3.
       01 GAME-OVER                 PIC X.
       01 QUIT-QUIET                PIC X.
      *---------------------------------------------------------------
      * saved games: ASAVE records and two snapshot buffers
      *---------------------------------------------------------------
       01 SAVE-NAME                 PIC X(20).
       01 SAVE-NAME-CHARS REDEFINES SAVE-NAME.
           02 SAVE-NAME-CH          PIC X OCCURS 20 TIMES.
       01 SAVE-NAME-LEN             PIC S9(5) COMP-3.
       01 SV-REC                    PIC X(80).
       01 SV-REC-T REDEFINES SV-REC.
           02 SV-TYPE               PIC X.
           02 FILLER                PIC X(79).
       01 SV-REC-H REDEFINES SV-REC.
           02 FILLER                PIC X.
           02 SH-MAGIC              PIC X(8).
           02 SH-VERSION            PIC X(2).
           02 SH-NAME               PIC X(20).
           02 SH-WHEN               PIC X(24).
           02 SH-COUNT              PIC 9(4).
           02 SH-DBVER              PIC X(2).
           02 FILLER                PIC X(19).
       01 SV-REC-S REDEFINES SV-REC.
           02 FILLER                PIC X.
           02 SS-SEQ                PIC 9(4).
           02 SS-ENTRY OCCURS 7 TIMES.
              03 SS-SIGN            PIC X.
              03 SS-VALUE           PIC 9(9).
           02 FILLER                PIC X(5).
       01 SV-REC-E REDEFINES SV-REC.
           02 FILLER                PIC X.
           02 SE-NAME               PIC X(20).
           02 SE-COUNT              PIC 9(4).
           02 SE-SUM                PIC 9(15).
           02 FILLER                PIC X(40).
       01 SV-MAGIC                  PIC X(8) VALUE "ADV400SV".
       01 SV-VERSION                PIC X(2) VALUE "01".
       01 DB-VERSION                PIC X(2) VALUE "01".
      * a snapshot: the values in the order SNAP-STATE/LOAD-STATE
      * walk the game state
       01 SNAP-COUNT                PIC 9(4) COMP-3 VALUE 909.
       01 SNAP-A.
           02 SNA                   PIC S9(9) COMP-3 OCCURS 910 TIMES.
       01 SNAP-B.
           02 SNB                   PIC S9(9) COMP-3 OCCURS 910 TIMES.
       01 SN-I                      PIC 9(4) COMP-3.
       01 SN-J                      PIC 9(4) COMP-3.
       01 SN-K                      PIC 9(4) COMP-3.
       01 SN-SUM                    PIC 9(15) COMP-3.
       01 SN-W                      PIC 9(18) COMP-3.
       01 SN-IN                     PIC X.
       01 SN-OK                     PIC X.
       01 SN-FOUND                  PIC X.
       01 SN-EOF                    PIC X.
       01 SN-SEQ                    PIC 9(4) COMP-3.
       01 SN-WHEN                   PIC X(24).
       01 SN-LIST                   PIC X(76).
       01 SN-LIST-CHARS REDEFINES SN-LIST.
           02 SN-LIST-CH            PIC X OCCURS 76 TIMES.
       01 SN-LIST-LEN               PIC S9(5) COMP-3.
       01 SN-BAD                    PIC X.
       01 SN-WHEN-B                 PIC X(24).
       01 SN-NCOUNT                 PIC 9(4) COMP-3.
       01 SN-NAMES.
           02 SN-NAME               PIC X(20) OCCURS 30 TIMES.
      * the clock: seeding srand() and dating saves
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
       01 WHEN-TEXT.
           02 WT-CC                 PIC 99.
           02 WT-YY                 PIC 99.
           02 FILLER                PIC X VALUE "-".
           02 WT-MM                 PIC 99.
           02 FILLER                PIC X VALUE "-".
           02 WT-DD                 PIC 99.
           02 FILLER                PIC X VALUE SPACE.
           02 WT-HH                 PIC 99.
           02 FILLER                PIC X VALUE ":".
           02 WT-MI                 PIC 99.
           02 FILLER                PIC X VALUE ":".
           02 WT-SS                 PIC 99.
           02 FILLER                PIC X(5) VALUE SPACES.
      *---------------------------------------------------------------
      * the 5250 screen: 20 transcript lines and a command line
      *---------------------------------------------------------------
       01 SCR-TABLE.
           02 SCR-L                 PIC X(78) OCCURS 20 TIMES.
       01 SCR-NEW                   PIC S9(5) COMP-3.
       01 SCR-TITLE                 PIC X(78).
       01 SCR-NOTE                  PIC X(78).
       01 SCR-KEYS                  PIC X(78).
       01 SCR-CMD                   PIC X(74).
       01 FKEY                      PIC XX.
       01 TITLE-TEXT.
           02 FILLER PIC X(40) VALUE
               "Adventure/400   Colossal Cave Adventure ".
           02 FILLER PIC X(38) VALUE
               "(Crowther and Woods, 350 points)".
       01 PIECE                     PIC X(78).
       01 PIECE-CHARS REDEFINES PIECE.
           02 PIECE-CH              PIC X OCCURS 78 TIMES.
       01 PC-LEN                    PIC S9(5) COMP-3.
       01 WRAP-POS                  PIC S9(5) COMP-3.
       01 WRAP-END                  PIC S9(5) COMP-3.
       01 WRAP-CUT                  PIC S9(5) COMP-3.
       01 SC-J                      PIC S9(5) COMP-3.
       01 SC-M                      PIC S9(5) COMP-3.
       01 CI-N                      PIC S9(5) COMP-3.
       01 KEYS-MAIN.
           02 FILLER PIC X(40) VALUE
               "F3=Exit  F5=Look  F6=Inventory  F10=Save".
           02 FILLER PIC X(38) VALUE
               "  F11=Restore  (name on command line)".
       01 KEYS-ASK                  PIC X(78) VALUE
               "F3=Exit  F5=Look  F6=Inventory".
      * F5 and F6
       01 SL-I                      PIC S9(9) COMP-3.
       01 SL-OBJ                    PIC S9(9) COMP-3.
       01 SL-LL                     PIC S9(9) COMP-3.
       01 SL-SPK                    PIC S9(9) COMP-3.
       01 SL-BLK                    PIC S9(9) COMP-3.
       01 DB-OPEN                   PIC X.
       01 DB-HEADER                 PIC X(80) VALUE "HADV400DB01".
HOST   01 TAB-CHAR                  PIC X VALUE X"09".
HOST   01 HOST-SEED                 PIC X(12).
HOST   01 HOST-GAME                 PIC X(20).
HOST   01 HOST-MARK                 PIC X(8).
       01 START-GAME                PIC X(20).
       01 SEED-VALUE                PIC 9(10).
       01 SEED-TEXT                 PIC X(10).
       01 SEED-CHARS REDEFINES SEED-TEXT.
           02 SEED-CH               PIC X OCCURS 10 TIMES.
       01 SEED-DIGIT                PIC 9.
       01 SEED-SET                  PIC X.
5250   LINKAGE SECTION.
5250   01 PARM-GAME                 PIC X(20).
5250   01 PARM-SEED                 PIC X(10).
5250   PROCEDURE DIVISION USING PARM-GAME PARM-SEED.
HOST   PROCEDURE DIVISION.
      *===============================================================
      * main.c: main()
      *===============================================================
       MAIN-LOGIC.
           PERFORM INIT THRU INIT-EXIT.
           IF START-GAME NOT = SPACES
               PERFORM RESUME-START THRU RESUME-START-EXIT
               MOVE M-NULL TO K
               GO TO L8.
           PERFORM STARTUP.
       L2.
           IF NEWLOC < 9 AND NEWLOC NOT = 0 AND CLOSNG NOT = 0
               MOVE 130 TO SP-MSG
               PERFORM RSPEAK
               MOVE LOC TO NEWLOC
               IF PANIC = 0
                   MOVE 15 TO CLOCK2
               END-IF
               MOVE 1 TO PANIC.
           PERFORM FDWARF THRU FDWARF-EXIT.
           IF FD-RC = 99
               MOVE 99 TO DIE-ENTRY
               PERFORM DIE THRU DIE-EXIT.
       L2000.
           IF LOC = 0
               MOVE 99 TO DIE-ENTRY
               PERFORM DIE THRU DIE-EXIT.
           MOVE "S" TO KK-KIND.
           MOVE LOC TO KK-ID.
           DIVIDE ABB(LOC) BY ABBNUM GIVING NQ REMAINDER NR.
           IF NR = 0 OR STXT(LOC) = 0
               MOVE "L" TO KK-KIND.
           MOVE LOC TO FC-LOC.
           PERFORM FORCED.
           IF FC-RES = 0
               PERFORM DARK
               IF DK-RES = 1
                   IF WZDARK NOT = 0
                       MOVE 35 TO PCT-N
                       PERFORM PCT
                       IF PCT-RES = 1
                           MOVE 90 TO DIE-ENTRY
                           PERFORM DIE THRU DIE-EXIT
                           GO TO L2000
                       END-IF
                   END-IF
                   MOVE "R" TO KK-KIND
                   MOVE 16 TO KK-ID
               END-IF
           END-IF.
           MOVE O-BEAR TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1
               MOVE 141 TO SP-MSG
               PERFORM RSPEAK.
           MOVE KK-KIND TO PT-KIND.
           MOVE KK-ID TO PT-ID.
           MOVE 0 TO PT-SKIP.
           PERFORM SPEAK THRU SPEAK-EXIT.
           MOVE 1 TO K.
           MOVE LOC TO FC-LOC.
           PERFORM FORCED.
           IF FC-RES = 1
               GO TO L8.
           IF LOC = 33
               MOVE 25 TO PCT-N
               PERFORM PCT
               IF PCT-RES = 1 AND CLOSNG = 0
                   MOVE 8 TO SP-MSG
                   PERFORM RSPEAK
               END-IF
           END-IF.
           PERFORM DARK.
           IF DK-RES = 0
               ADD 1 TO ABB(LOC)
               MOVE ATLOC(LOC) TO I
               PERFORM L2004 UNTIL I = 0
           END-IF.
           GO TO L2012.
      * the objects here (2004-2008)
       L2004.
           MOVE I TO OBJ.
           IF OBJ > 100
               SUBTRACT 100 FROM OBJ.
           MOVE "Y" TO CH-GO.
           IF OBJ = O-STEPS
               MOVE O-NUGGET TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE "N" TO CH-GO
               END-IF
           END-IF.
           IF CH-GO = "Y" AND PROP(OBJ) < 0
               IF CLOSED NOT = 0
                   MOVE "N" TO CH-GO
               ELSE
                   MOVE 0 TO PROP(OBJ)
                   IF OBJ = O-RUG OR OBJ = O-CHAIN
                       MOVE 1 TO PROP(OBJ)
                   END-IF
                   SUBTRACT 1 FROM TALLY-N
                   IF TALLY-N = TALLY2 AND TALLY-N NOT = 0
                       IF LAMP-LIMIT > 35
                           MOVE 35 TO LAMP-LIMIT
                       END-IF
                   END-IF
               END-IF
           END-IF.
           IF CH-GO = "Y"
               MOVE PROP(OBJ) TO LL
               IF OBJ = O-STEPS AND LOC = FIXED-AT(O-STEPS)
                   MOVE 1 TO LL
               END-IF
               MOVE OBJ TO PS-OBJ
               MOVE LL TO PS-SKIP
               PERFORM PSPEAK
           END-IF.
           MOVE LINKS(I) TO I.
       L2009.
           MOVE 54 TO K.
       L2010.
           MOVE K TO SPK.
       L2011.
           MOVE SPK TO SP-MSG.
           PERFORM RSPEAK.
       L2012.
           MOVE 0 TO VERB OBJ.
       L2600.
           PERFORM CHECKHINTS THRU CHECKHINTS-EXIT.
           IF CLOSED NOT = 0
               IF PROP(O-OYSTER) < 0
                   MOVE O-OYSTER TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 1
                       MOVE O-OYSTER TO PS-OBJ
                       MOVE 1 TO PS-SKIP
                       PERFORM PSPEAK
                   END-IF
               END-IF
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > 99
                   MOVE I TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 1 AND PROP(I) < 0
                       COMPUTE PROP(I) = -1 - PROP(I)
                   END-IF
               END-PERFORM
           END-IF.
           PERFORM DARK.
           MOVE DK-RES TO WZDARK.
           IF KNFLOC > 0 AND KNFLOC NOT = LOC
               MOVE 1 TO KNFLOC.
           MOVE "Y" TO GI-MAIN.
           PERFORM GETIN THRU GETIN-EXIT.
           MOVE "N" TO GI-MAIN.
           IF GI-RESTORED = "Y"
               MOVE M-NULL TO K
               GO TO L8.
       L2608.
           COMPUTE FOOBAR = 0 - FOOBAR.
           IF FOOBAR > 0
               MOVE 0 TO FOOBAR.
           ADD 1 TO TURNS.
           IF VERB = V-SAY AND WD2-LEN > 0
               MOVE 0 TO VERB.
           IF VERB = V-SAY
               GO TO L4090.
           IF TALLY-N = 0 AND LOC NOT < 15 AND LOC NOT = 33
               SUBTRACT 1 FROM CLOCK1.
           IF CLOCK1 = 0
               PERFORM CLOSING
               GO TO L19999.
           IF CLOCK1 < 0
               SUBTRACT 1 FROM CLOCK2.
           IF CLOCK2 = 0
               PERFORM CAVECLOSE
               GO TO L2.
           IF PROP(O-LAMP) = 1
               SUBTRACT 1 FROM LAMP-LIMIT.
           IF LAMP-LIMIT NOT > 30
               MOVE O-BATTER TO HERE-OBJ
               PERFORM HERE
               IF HERE-RES = 1 AND PROP(O-BATTER) = 0
                   MOVE O-LAMP TO HERE-OBJ
                   PERFORM HERE
                   IF HERE-RES = 1
                       MOVE 188 TO SP-MSG
                       PERFORM RSPEAK
                       MOVE 1 TO PROP(O-BATTER)
                       MOVE O-BATTER TO TOT-OBJ
                       PERFORM TOTING
                       IF TOT-RES = 1
                           MOVE O-BATTER TO DR-OBJ
                           MOVE LOC TO DR-WHERE
                           PERFORM DROP-OBJ
                       END-IF
                       ADD 2500 TO LAMP-LIMIT
                       MOVE 0 TO LMWARN
                       GO TO L19999
                   END-IF
               END-IF
           END-IF.
           IF LAMP-LIMIT = 0
               MOVE -1 TO LAMP-LIMIT
               MOVE 0 TO PROP(O-LAMP)
               MOVE 184 TO SP-MSG
               PERFORM RSPEAK
               GO TO L19999.
           IF LAMP-LIMIT < 0 AND LOC NOT > 8
               MOVE 185 TO SP-MSG
               PERFORM RSPEAK
               MOVE 1 TO GAVEUP
               MOVE 2 TO DONE-ENTRY
               GO TO GAME-DONE.
           IF LAMP-LIMIT NOT > 30
               IF LMWARN NOT = 0
                   GO TO L19999
               END-IF
               MOVE O-LAMP TO HERE-OBJ
               PERFORM HERE
               IF HERE-RES = 0
                   GO TO L19999
               END-IF
               MOVE 1 TO LMWARN
               MOVE 187 TO SPK
               IF PLACE(O-BATTER) = 0
                   MOVE 183 TO SPK
               END-IF
               IF PROP(O-BATTER) = 1
                   MOVE 189 TO SPK
               END-IF
               MOVE SPK TO SP-MSG
               PERFORM RSPEAK.
       L19999.
           MOVE 43 TO K.
           MOVE LOC TO LQL-LOC.
           PERFORM LIQLOC.
           IF LQL-RES = O-WATER
               MOVE 70 TO K.
           IF WD1-FIRST5 = "enter"
               AND (WD2-FIRST5 = "strea" OR WD2-FIRST5 = "water")
               GO TO L2010.
           IF WD1-FIRST5 = "enter" AND WD2-LEN > 0
               GO TO L2800.
           IF (WD1-FIRST5 NOT = "water" AND WD1-FIRST5 NOT = "oil  ")
               OR (WD2-FIRST5 NOT = "plant"
                   AND WD2-FIRST5 NOT = "door ")
               GO TO L2610.
           MOVE WD2 TO VB-WORD.
           MOVE 1 TO VB-TYPE.
           PERFORM VOCAB THRU VOCAB-EXIT.
           MOVE VB-RES TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1
               MOVE "pour" TO WD2
               MOVE 4 TO WD2-LEN.
       L2610.
           IF WD1-FIRST5 = "west "
               ADD 1 TO IWEST
               IF IWEST = 10
                   MOVE 17 TO SP-MSG
                   PERFORM RSPEAK
               END-IF
           END-IF.
       L2630.
           MOVE WD1 TO VB-WORD.
           MOVE -1 TO VB-TYPE.
           PERFORM VOCAB THRU VOCAB-EXIT.
           MOVE VB-RES TO I.
           IF I = -1
               MOVE 60 TO SPK
               MOVE 20 TO PCT-N
               PERFORM PCT
               IF PCT-RES = 1
                   MOVE 61 TO SPK
               END-IF
               PERFORM PCT
               IF PCT-RES = 1
                   MOVE 13 TO SPK
               END-IF
               MOVE SPK TO SP-MSG
               PERFORM RSPEAK
               GO TO L2600.
           DIVIDE I BY 1000 GIVING NQ REMAINDER NR.
           MOVE NR TO K.
           COMPUTE KQ = NQ + 1.
           IF KQ = 1 GO TO L8.
           IF KQ = 2 GO TO L5000.
           IF KQ = 3 GO TO L4000.
           IF KQ = 4 GO TO L2010.
           MOVE 22 TO NUM-OUT.
           GO TO GAME-BUG.
       L8.
           PERFORM MARCH THRU MARCH-EXIT.
           IF MR-RC = 2 GO TO L2.
           IF MR-RC = 99
               MOVE 99 TO DIE-ENTRY
               PERFORM DIE THRU DIE-EXIT
               GO TO L2000.
           MOVE 110 TO NUM-OUT.
           GO TO GAME-BUG.
       L2800.
           MOVE WD2 TO WD1.
           MOVE WD2-LEN TO WD1-LEN.
           MOVE SPACES TO WD2.
           MOVE 0 TO WD2-LEN.
           GO TO L2610.
      * a verb (4000)
       L4000.
           MOVE K TO VERB.
           MOVE ACTSPK(VERB) TO SPK.
           IF WD2-LEN > 0 AND VERB NOT = V-SAY
               GO TO L2800.
           IF VERB = V-SAY
               MOVE 0 TO OBJ
               IF WD2-LEN > 0
                   MOVE WD2-CH(1) TO OC-C
                   PERFORM ASCII-CODE
                   MOVE VB-CODE TO OBJ
               END-IF
           END-IF.
           IF OBJ NOT = 0
               GO TO L4090.
      * the verb alone (4080)
           IF VERB = 1 GO TO L8010.
           IF VERB = 2 OR VERB = 3 OR VERB = 9 OR VERB = 10
               OR VERB = 16 OR VERB = 17 OR VERB = 19 OR VERB = 21
               OR VERB = 28 OR VERB = 29
               GO TO L8000.
           IF VERB = 4 OR VERB = 6 GO TO L8040.
           IF VERB = 5 GO TO L2009.
           IF VERB = 7 GO TO L9070.
           IF VERB = 8 GO TO L9080.
           IF VERB = 11 GO TO L8000.
           IF VERB = 12 GO TO L9120.
           IF VERB = 13 GO TO L9130.
           IF VERB = 14 GO TO L8140.
           IF VERB = 15 GO TO L9150.
           IF VERB = 18 GO TO L8180.
           IF VERB = 20 GO TO L8200.
           IF VERB = 22 GO TO L9220.
           IF VERB = 23 GO TO L9230.
           IF VERB = 24 GO TO L8240.
           IF VERB = 25 GO TO L8250.
           IF VERB = 26 GO TO L8260.
           IF VERB = 27 GO TO L8270.
           IF VERB = 30 GO TO L8300.
           IF VERB = 31 GO TO L8310.
           MOVE 23 TO NUM-OUT.
           GO TO GAME-BUG.
      * take = 8010
       L8010.
           IF ATLOC(LOC) = 0 GO TO L8000.
           MOVE ATLOC(LOC) TO I.
           IF LINKS(I) NOT = 0 GO TO L8000.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF DLOC(I) = LOC AND DFLAG NOT < 2
                   MOVE 99 TO I
               END-IF
           END-PERFORM.
           IF I > 99 GO TO L8000.
           MOVE ATLOC(LOC) TO OBJ.
           GO TO L9010.
      * 8000
       L8000.
           PERFORM OUT-WD1.
           MOVE " what?" TO STR-BUF.
           MOVE 6 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-NEWLINE.
           MOVE 0 TO OBJ.
           GO TO L2600.
      * open, lock = 8040
       L8040.
           MOVE 28 TO SPK.
           MOVE O-CLAM TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 MOVE O-CLAM TO OBJ.
           MOVE O-OYSTER TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 MOVE O-OYSTER TO OBJ.
           MOVE O-DOOR TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1 MOVE O-DOOR TO OBJ.
           MOVE O-GRATE TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1 MOVE O-GRATE TO OBJ.
           MOVE O-CHAIN TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ NOT = 0 AND HERE-RES = 1 GO TO L8000.
           IF HERE-RES = 1 MOVE O-CHAIN TO OBJ.
           IF OBJ = 0 GO TO L2011.
           GO TO L9040.
      * eat = 8140
       L8140.
           MOVE O-FOOD TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 0 GO TO L8000.
       L8142.
           MOVE O-FOOD TO MV-OBJ.
           PERFORM DSTROY.
           MOVE 72 TO SPK.
           GO TO L2011.
      * quit = 8180
       L8180.
           MOVE 22 TO YS-X.
           MOVE 54 TO YS-Y YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO GAVEUP.
           IF GAVEUP NOT = 0
               MOVE 2 TO DONE-ENTRY
               GO TO GAME-DONE.
           GO TO L2012.
      * invent = 8200
       L8200.
           MOVE 98 TO SPK.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 100
               MOVE J TO TOT-OBJ
               PERFORM TOTING
               IF J NOT = O-BEAR AND TOT-RES = 1
                   IF SPK = 98
                       MOVE 99 TO SP-MSG
                       PERFORM RSPEAK
                   END-IF
                   MOVE 0 TO BLKLIN
                   MOVE J TO PS-OBJ
                   MOVE -1 TO PS-SKIP
                   PERFORM PSPEAK
                   MOVE 1 TO BLKLIN
                   MOVE 0 TO SPK
               END-IF
           END-PERFORM.
           MOVE O-BEAR TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1 MOVE 141 TO SPK.
           GO TO L2011.
      * score = 8240
       L8240.
           MOVE 1 TO SCORNG.
           MOVE "If you were to quit now, you would score" TO STR-BUF.
           MOVE 40 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE " " TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM SCORE.
           MOVE SC-RES TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " out of a possible " TO STR-BUF.
           MOVE 19 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE MXSCOR TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE "." TO OC-C.
           PERFORM OUT-CHAR.
           MOVE 0 TO SCORNG.
           MOVE 143 TO YS-X.
           MOVE 54 TO YS-Y YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO GAVEUP.
           IF GAVEUP NOT = 0
               MOVE 2 TO DONE-ENTRY
               GO TO GAME-DONE.
           GO TO L2012.
      * foo = 8250
       L8250.
           MOVE WD1 TO VB-WORD.
           MOVE 3 TO VB-TYPE.
           PERFORM VOCAB THRU VOCAB-EXIT.
           MOVE VB-RES TO K.
           MOVE 42 TO SPK.
           IF FOOBAR = 1 - K GO TO L8252.
           IF FOOBAR NOT = 0 MOVE 151 TO SPK.
           GO TO L2011.
       L8252.
           MOVE K TO FOOBAR.
           IF K NOT = 4 GO TO L2009.
           MOVE 0 TO FOOBAR.
           IF PLACE(O-EGGS) = PLAC(O-EGGS) GO TO L2011.
           MOVE O-EGGS TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1 AND LOC = PLAC(O-EGGS) GO TO L2011.
           IF PLACE(O-EGGS) = 0 AND PLACE(O-TROLL) = 0
               AND PROP(O-TROLL) = 0
               MOVE 1 TO PROP(O-TROLL).
           MOVE 2 TO K.
           MOVE O-EGGS TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 MOVE 1 TO K.
           IF LOC = PLAC(O-EGGS) MOVE 0 TO K.
           MOVE O-EGGS TO MV-OBJ.
           MOVE PLAC(O-EGGS) TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-EGGS TO PS-OBJ.
           MOVE K TO PS-SKIP.
           PERFORM PSPEAK.
           GO TO L2012.
      * brief = 8260
       L8260.
           MOVE 156 TO SPK.
           MOVE 10000 TO ABBNUM.
           MOVE 3 TO DETAIL-N.
           GO TO L2011.
      * read = 8270
       L8270.
           MOVE O-MAGZIN TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 MOVE O-MAGZIN TO OBJ.
           MOVE O-TABLET TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 COMPUTE OBJ = OBJ * 100 + O-TABLET.
           MOVE O-MESSAG TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 COMPUTE OBJ = OBJ * 100 + O-MESSAG.
           MOVE O-OYSTER TO TOT-OBJ.
           PERFORM TOTING.
           IF CLOSED NOT = 0 AND TOT-RES = 1 MOVE O-OYSTER TO OBJ.
           PERFORM DARK.
           IF OBJ > 100 OR OBJ = 0 OR DK-RES = 1 GO TO L8000.
           GO TO L9270.
      * suspend = 8300
       L8300.
           MOVE 201 TO SPK.
           IF DEMO NOT = 0 GO TO L2011.
           MOVE "I can suspend your adventure for you so" TO STR-BUF.
           MOVE 39 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE " you can resume later, but" TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE "you will have to wait at least" TO STR-BUF.
           PERFORM OUT-TRIM.
           MOVE " " TO OC-C.
           PERFORM OUT-CHAR.
           MOVE LATNCY TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " minutes before continuing." TO STR-BUF.
           PERFORM OUT-TRIM.
           MOVE 200 TO YS-X.
           MOVE 54 TO YS-Y YS-Z.
           PERFORM YES THRU YES-EXIT.
           IF YS-RES = 0 GO TO L2012.
           PERFORM CIAO THRU CIAO-EXIT.
           GO TO L2.
      * hours = 8310
       L8310.
           MOVE "Colossal cave is closed 9am-5pm Mon " TO STR-BUF.
           MOVE 36 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE "through Fri except holidays." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO L2012.
      *---------------------------------------------------------------
      * a verb and its object (4090)
      *---------------------------------------------------------------
       L4090.
           IF VERB = 1 GO TO L9010.
           IF VERB = 2 GO TO L9020.
           IF VERB = 3 GO TO L9030.
           IF VERB = 4 OR VERB = 6 GO TO L9040.
           IF VERB = 5 GO TO L2009.
           IF VERB = 7 GO TO L9070.
           IF VERB = 8 GO TO L9080.
           IF VERB = 9 GO TO L9090.
           IF VERB = 10 OR VERB = 11 OR VERB = 18 OR VERB = 24
               OR VERB = 25 OR VERB = 26 OR VERB = 30 OR VERB = 31
               GO TO L2011.
           IF VERB = 12 GO TO L9120.
           IF VERB = 13 GO TO L9130.
           IF VERB = 14 GO TO L9140.
           IF VERB = 15 GO TO L9150.
           IF VERB = 16 GO TO L9160.
           IF VERB = 17 GO TO L9170.
           IF VERB = 19 OR VERB = 20 GO TO L9190.
           IF VERB = 21 GO TO L9210.
           IF VERB = 22 GO TO L9220.
           IF VERB = 23 GO TO L9230.
           IF VERB = 27 GO TO L9270.
           IF VERB = 28 GO TO L9280.
           IF VERB = 29 GO TO L9290.
           MOVE 24 TO NUM-OUT.
           GO TO GAME-BUG.
       L9010.
           PERFORM TRTAKE THRU TRTAKE-EXIT.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 9220 GO TO L9220.
           IF TR-RC = 2009 GO TO L2009.
           IF TR-RC = 2012 GO TO L2012.
           MOVE 102 TO NUM-OUT.
           GO TO GAME-BUG.
       L9020.
           PERFORM TRDROP THRU TRDROP-EXIT.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 19000
               MOVE 3 TO DONE-ENTRY
               GO TO GAME-DONE.
           IF TR-RC = 2012 GO TO L2012.
           MOVE 105 TO NUM-OUT.
           GO TO GAME-BUG.
       L9030.
           PERFORM TRSAY.
           IF TR-RC = 2012 GO TO L2012.
           IF TR-RC = 2630 GO TO L2630.
           MOVE 107 TO NUM-OUT.
           GO TO GAME-BUG.
       L9040.
           PERFORM TROPEN THRU TROPEN-EXIT.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 2010 GO TO L2010.
           MOVE 106 TO NUM-OUT.
           GO TO GAME-BUG.
      * on 9070
       L9070.
           MOVE O-LAMP TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 0 GO TO L2011.
           MOVE 184 TO SPK.
           IF LAMP-LIMIT < 0 GO TO L2011.
           MOVE 1 TO PROP(O-LAMP).
           MOVE 39 TO SP-MSG.
           PERFORM RSPEAK.
           IF WZDARK NOT = 0 GO TO L2000.
           GO TO L2012.
      * off 9080
       L9080.
           MOVE O-LAMP TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 0 GO TO L2011.
           MOVE 0 TO PROP(O-LAMP).
           MOVE 40 TO SP-MSG.
           PERFORM RSPEAK.
           PERFORM DARK.
           IF DK-RES = 1
               MOVE 16 TO SP-MSG
               PERFORM RSPEAK.
           GO TO L2012.
      * wave
       L9090.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 0
               IF OBJ NOT = O-ROD
                   MOVE 29 TO SPK
               ELSE
                   MOVE O-ROD2 TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 0
                       MOVE 29 TO SPK
                   END-IF
               END-IF
           END-IF.
           IF OBJ NOT = O-ROD GO TO L2011.
           MOVE O-FISSUR TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 0 GO TO L2011.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 0 OR CLOSNG NOT = 0 GO TO L2011.
           COMPUTE PROP(O-FISSUR) = 1 - PROP(O-FISSUR).
           MOVE O-FISSUR TO PS-OBJ.
           COMPUTE PS-SKIP = 2 - PROP(O-FISSUR).
           PERFORM PSPEAK.
           GO TO L2012.
      * kill
       L9120.
           PERFORM TRKILL THRU TRKILL-EXIT.
           IF TR-RC = 8000 GO TO L8000.
           IF TR-RC = 8 GO TO L8.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 2608 GO TO L2608.
           IF TR-RC = 19000
               MOVE 3 TO DONE-ENTRY
               GO TO GAME-DONE.
           MOVE 112 TO NUM-OUT.
           GO TO GAME-BUG.
      * pour
       L9130.
           IF OBJ = O-BOTTLE OR OBJ = 0
               PERFORM LIQ
               MOVE LIQ-RES TO OBJ.
           IF OBJ = 0 GO TO L8000.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 0 GO TO L2011.
           MOVE 78 TO SPK.
           IF OBJ NOT = O-OIL AND OBJ NOT = O-WATER GO TO L2011.
           MOVE 1 TO PROP(O-BOTTLE).
           MOVE 0 TO PLACE(OBJ).
           MOVE 77 TO SPK.
           MOVE O-PLANT TO AT-OBJ.
           PERFORM AT-P.
           MOVE AT-RES TO TOT-RES.
           MOVE O-DOOR TO AT-OBJ.
           PERFORM AT-P.
           IF TOT-RES = 0 AND AT-RES = 0 GO TO L2011.
           IF AT-RES = 1
               MOVE 0 TO PROP(O-DOOR)
               IF OBJ = O-OIL
                   MOVE 1 TO PROP(O-DOOR)
               END-IF
               COMPUTE SPK = 113 + PROP(O-DOOR)
               GO TO L2011.
           MOVE 112 TO SPK.
           IF OBJ NOT = O-WATER GO TO L2011.
           MOVE O-PLANT TO PS-OBJ.
           COMPUTE PS-SKIP = PROP(O-PLANT) + 1.
           PERFORM PSPEAK.
           COMPUTE NQ = PROP(O-PLANT) + 2.
           DIVIDE NQ BY 6 GIVING BIG-A REMAINDER NR.
           MOVE NR TO PROP(O-PLANT).
           DIVIDE PROP(O-PLANT) BY 2 GIVING PROP(O-PLANT2).
           MOVE M-NULL TO K.
           GO TO L8.
      * eat 9140
       L9140.
           IF OBJ = O-FOOD GO TO L8142.
           IF OBJ = O-BIRD OR OBJ = O-SNAKE OR OBJ = O-CLAM
               OR OBJ = O-OYSTER OR OBJ = O-DWARF OR OBJ = O-DRAGON
               OR OBJ = O-TROLL OR OBJ = O-BEAR
               MOVE 71 TO SPK.
           GO TO L2011.
      * drink 9150
       L9150.
           IF OBJ = 0
               MOVE LOC TO LQL-LOC
               PERFORM LIQLOC
               IF LQL-RES NOT = O-WATER
                   PERFORM LIQ
                   MOVE O-BOTTLE TO HERE-OBJ
                   PERFORM HERE
                   IF LIQ-RES NOT = O-WATER OR HERE-RES = 0
                       GO TO L8000
                   END-IF
               END-IF
           END-IF.
           IF OBJ NOT = 0 AND OBJ NOT = O-WATER
               MOVE 110 TO SPK.
           PERFORM LIQ.
           MOVE O-BOTTLE TO HERE-OBJ.
           PERFORM HERE.
           IF SPK = 110 OR LIQ-RES NOT = O-WATER OR HERE-RES = 0
               GO TO L2011.
           MOVE 1 TO PROP(O-BOTTLE).
           MOVE 0 TO PLACE(O-WATER).
           MOVE 74 TO SPK.
           GO TO L2011.
      * rub 9160
       L9160.
           IF OBJ NOT = O-LAMP
               MOVE 76 TO SPK.
           GO TO L2011.
      * throw 9170
       L9170.
           PERFORM TRTOSS THRU TRTOSS-EXIT.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 9020 GO TO L9020.
           IF TR-RC = 9120 GO TO L9120.
           IF TR-RC = 8 GO TO L8.
           IF TR-RC = 9210 GO TO L9210.
           MOVE 113 TO NUM-OUT.
           GO TO GAME-BUG.
      * find, invent 9190
       L9190.
           PERFORM LIQ.
           MOVE O-BOTTLE TO AT-OBJ.
           PERFORM AT-P.
           MOVE AT-RES TO TOT-RES.
           MOVE OBJ TO AT-OBJ.
           PERFORM AT-P.
           MOVE LOC TO LQL-LOC.
           PERFORM LIQLOC.
           IF AT-RES = 1 OR (LIQ-RES = OBJ AND TOT-RES = 1)
               OR K = LQL-RES
               MOVE 94 TO SPK.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF DLOC(I) = LOC AND DFLAG NOT < 2 AND OBJ = O-DWARF
                   MOVE 94 TO SPK
               END-IF
           END-PERFORM.
           IF CLOSED NOT = 0 MOVE 138 TO SPK.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1 MOVE 24 TO SPK.
           GO TO L2011.
      * feed 9210
       L9210.
           PERFORM TRFEED.
           IF TR-RC = 2011 GO TO L2011.
           MOVE 114 TO NUM-OUT.
           GO TO GAME-BUG.
      * fill 9220
       L9220.
           PERFORM TRFILL THRU TRFILL-EXIT.
           IF TR-RC = 2011 GO TO L2011.
           IF TR-RC = 8000 GO TO L8000.
           IF TR-RC = 9020 GO TO L9020.
           MOVE 115 TO NUM-OUT.
           GO TO GAME-BUG.
      * blast 9230
       L9230.
           IF PROP(O-ROD2) < 0 OR CLOSED = 0 GO TO L2011.
           MOVE 133 TO BONUS.
           IF LOC = 115 MOVE 134 TO BONUS.
           MOVE O-ROD2 TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 MOVE 135 TO BONUS.
           MOVE BONUS TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 2 TO DONE-ENTRY.
           GO TO GAME-DONE.
      * read 9270
       L9270.
           PERFORM DARK.
           IF DK-RES = 1 GO TO L5190.
           IF OBJ = O-MAGZIN MOVE 190 TO SPK.
           IF OBJ = O-TABLET MOVE 196 TO SPK.
           IF OBJ = O-MESSAG MOVE 191 TO SPK.
           MOVE O-OYSTER TO TOT-OBJ.
           PERFORM TOTING.
           IF OBJ = O-OYSTER AND HINTED(2) NOT = 0 AND TOT-RES = 1
               MOVE 194 TO SPK.
           IF OBJ NOT = O-OYSTER OR HINTED(2) NOT = 0 OR TOT-RES = 0
               OR CLOSED = 0
               GO TO L2011.
           MOVE 192 TO YS-X.
           MOVE 193 TO YS-Y.
           MOVE 54 TO YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO HINTED(2).
           GO TO L2012.
      * break 9280
       L9280.
           IF OBJ = O-MIRROR MOVE 148 TO SPK.
           IF OBJ = O-VASE AND PROP(O-VASE) = 0
               MOVE 198 TO SPK
               MOVE O-VASE TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE O-VASE TO DR-OBJ
                   MOVE LOC TO DR-WHERE
                   PERFORM DROP-OBJ
               END-IF
               MOVE 2 TO PROP(O-VASE)
               MOVE -1 TO FIXED-AT(O-VASE)
               GO TO L2011.
           IF OBJ NOT = O-MIRROR OR CLOSED = 0 GO TO L2011.
           MOVE 197 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 3 TO DONE-ENTRY.
           GO TO GAME-DONE.
      * wake 9290
       L9290.
           IF OBJ NOT = O-DWARF OR CLOSED = 0 GO TO L2011.
           MOVE 199 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 3 TO DONE-ENTRY.
           GO TO GAME-DONE.
      *---------------------------------------------------------------
      * an object (5000)
      *---------------------------------------------------------------
       L5000.
           MOVE K TO OBJ.
           MOVE K TO HERE-OBJ.
           PERFORM HERE.
           IF FIXED-AT(K) NOT = LOC AND HERE-RES = 0 GO TO L5100.
       L5010.
           IF WD2-LEN > 0 GO TO L2800.
           IF VERB NOT = 0 GO TO L4090.
           MOVE "What do you want to do with the " TO STR-BUF.
           MOVE 32 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-WD1.
           MOVE "?" TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM OUT-NEWLINE.
           GO TO L2600.
       L5100.
           IF K NOT = O-GRATE GO TO L5110.
           IF LOC = 1 OR LOC = 4 OR LOC = 7 MOVE M-DPRSSN TO K.
           IF LOC > 9 AND LOC < 15 MOVE M-ENTRNC TO K.
           IF K NOT = O-GRATE GO TO L8.
       L5110.
           IF K NOT = O-DWARF GO TO L5120.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               IF DLOC(I) = LOC AND DFLAG NOT < 2
                   MOVE 99 TO I
               END-IF
           END-PERFORM.
           IF I > 99 GO TO L5010.
       L5120.
           PERFORM LIQ.
           MOVE O-BOTTLE TO HERE-OBJ.
           PERFORM HERE.
           MOVE LOC TO LQL-LOC.
           PERFORM LIQLOC.
           IF (LIQ-RES = K AND HERE-RES = 1) OR K = LQL-RES
               GO TO L5010.
           IF OBJ NOT = O-PLANT GO TO L5130.
           MOVE O-PLANT2 TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 0 OR PROP(O-PLANT2) = 0 GO TO L5130.
           MOVE O-PLANT2 TO OBJ.
           GO TO L5010.
       L5130.
           IF OBJ NOT = O-KNIFE OR KNFLOC NOT = LOC GO TO L5140.
           MOVE -1 TO KNFLOC.
           MOVE 116 TO SPK.
           GO TO L2011.
       L5140.
           IF OBJ NOT = O-ROD GO TO L5190.
           MOVE O-ROD2 TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 0 GO TO L5190.
           MOVE O-ROD2 TO OBJ.
           GO TO L5010.
       L5190.
           IF (VERB = V-FIND OR VERB = V-INVENT) AND WD2-LEN = 0
               GO TO L5010.
           MOVE "I see no " TO STR-BUF.
           MOVE 9 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-WD1.
           MOVE " here" TO STR-BUF.
           MOVE 5 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-NEWLINE.
           GO TO L2012.
      *===============================================================
      * subr.c: the action routines; TR-RC is the C return value
      *===============================================================
       TRSAY.
           IF WD2-LEN > 0
               MOVE WD2 TO WD1
               MOVE WD2-LEN TO WD1-LEN.
           MOVE WD1 TO VB-WORD.
           MOVE -1 TO VB-TYPE.
           PERFORM VOCAB THRU VOCAB-EXIT.
           IF VB-RES = 62 OR VB-RES = 65 OR VB-RES = 71
               OR VB-RES = 2025
               MOVE SPACES TO WD2
               MOVE 0 TO WD2-LEN
               MOVE 0 TO OBJ
               MOVE 2630 TO TR-RC
           ELSE
               PERFORM OUT-NEWLINE
               MOVE "Okay, " TO STR-BUF
               MOVE 6 TO STR-LEN
               PERFORM OUT-STR
               MOVE QUOTE TO OC-C
               PERFORM OUT-CHAR
               PERFORM OUT-WD2
               MOVE QUOTE TO OC-C
               PERFORM OUT-CHAR
               MOVE "." TO OC-C
               PERFORM OUT-CHAR
               PERFORM OUT-NEWLINE
               MOVE 2012 TO TR-RC.
       TRTAKE.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1
               MOVE 2011 TO TR-RC
               GO TO TRTAKE-EXIT.
           MOVE 25 TO SPK.
           IF OBJ = O-PLANT AND PROP(O-PLANT) NOT > 0
               MOVE 115 TO SPK.
           IF OBJ = O-BEAR AND PROP(O-BEAR) = 1
               MOVE 169 TO SPK.
           IF OBJ = O-CHAIN AND PROP(O-BEAR) NOT = 0
               MOVE 170 TO SPK.
      * TAKE alone can pick a fixed object's second place (OBJ over
      * 100).  The reference then reads past fixed[]: as its oracle
      * build lays memory out, fixed[101-103] is padding (zero) and
      * fixed[104...] is fixd[0...].  See README, "Undefined C".
           MOVE 0 TO IX.
           IF OBJ < 101
               MOVE FIXED-AT(OBJ) TO IX
           ELSE
               IF OBJ > 104
                   COMPUTE NQ = OBJ - 104
                   MOVE FIXD(NQ) TO IX
               END-IF
           END-IF.
           IF IX NOT = 0
               MOVE 2011 TO TR-RC
               GO TO TRTAKE-EXIT.
           IF OBJ = O-WATER OR OBJ = O-OIL
               MOVE O-BOTTLE TO HERE-OBJ
               PERFORM HERE
               PERFORM LIQ
               IF HERE-RES = 1 AND LIQ-RES = OBJ
                   MOVE O-BOTTLE TO OBJ
                   GO TO L9017
               END-IF
               MOVE O-BOTTLE TO OBJ
               MOVE O-BOTTLE TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1 AND PROP(O-BOTTLE) = 1
                   MOVE 9220 TO TR-RC
                   GO TO TRTAKE-EXIT
               END-IF
               IF PROP(O-BOTTLE) NOT = 1
                   MOVE 105 TO SPK
               END-IF
               IF TOT-RES = 0
                   MOVE 104 TO SPK
               END-IF
               MOVE 2011 TO TR-RC
               GO TO TRTAKE-EXIT.
       L9017.
           IF HOLDNG NOT < 7
               MOVE 92 TO SP-MSG
               PERFORM RSPEAK
               MOVE 2012 TO TR-RC
               GO TO TRTAKE-EXIT.
           IF OBJ = O-BIRD AND PROP(O-BIRD) = 0
               MOVE O-ROD TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE 26 TO SP-MSG
                   PERFORM RSPEAK
                   MOVE 2012 TO TR-RC
                   GO TO TRTAKE-EXIT
               END-IF
               MOVE O-CAGE TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 0
                   MOVE 27 TO SP-MSG
                   PERFORM RSPEAK
                   MOVE 2012 TO TR-RC
                   GO TO TRTAKE-EXIT
               END-IF
               MOVE 1 TO PROP(O-BIRD).
           IF (OBJ = O-BIRD OR OBJ = O-CAGE) AND PROP(O-BIRD) NOT = 0
               COMPUTE CA-OBJ = O-BIRD + O-CAGE - OBJ
               MOVE LOC TO CA-WHERE
               PERFORM CARRY THRU CARRY-EXIT.
           MOVE OBJ TO CA-OBJ.
           MOVE LOC TO CA-WHERE.
           PERFORM CARRY THRU CARRY-EXIT.
           PERFORM LIQ.
           MOVE LIQ-RES TO K.
           IF OBJ = O-BOTTLE AND K NOT = 0
               MOVE -1 TO PLACE(K).
           MOVE 2009 TO TR-RC.
       TRTAKE-EXIT.
           EXIT.
       DROPPER.
           PERFORM LIQ.
           MOVE LIQ-RES TO K.
           IF K = OBJ
               MOVE O-BOTTLE TO OBJ.
           IF OBJ = O-BOTTLE AND K NOT = 0
               MOVE 0 TO PLACE(K).
           IF OBJ = O-CAGE AND PROP(O-BIRD) NOT = 0
               MOVE O-BIRD TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ.
           IF OBJ = O-BIRD
               MOVE 0 TO PROP(O-BIRD).
           MOVE OBJ TO DR-OBJ.
           MOVE LOC TO DR-WHERE.
           PERFORM DROP-OBJ.
           MOVE 2012 TO TR-RC.
       TRDROP.
           MOVE O-ROD2 TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1 AND OBJ = O-ROD
               MOVE O-ROD TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 0
                   MOVE O-ROD2 TO OBJ
               END-IF
           END-IF.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 0
               MOVE 2011 TO TR-RC
               GO TO TRDROP-EXIT.
           MOVE O-SNAKE TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ = O-BIRD AND HERE-RES = 1
               MOVE 30 TO SP-MSG
               PERFORM RSPEAK
               IF CLOSED NOT = 0
                   MOVE 19000 TO TR-RC
                   GO TO TRDROP-EXIT
               END-IF
               MOVE O-SNAKE TO MV-OBJ
               PERFORM DSTROY
               MOVE 1 TO PROP(O-SNAKE)
               PERFORM DROPPER
               GO TO TRDROP-EXIT.
           MOVE O-VEND TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ = O-COINS AND HERE-RES = 1
               MOVE O-COINS TO MV-OBJ
               PERFORM DSTROY
               MOVE O-BATTER TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE O-BATTER TO PS-OBJ
               MOVE 0 TO PS-SKIP
               PERFORM PSPEAK
               MOVE 2012 TO TR-RC
               GO TO TRDROP-EXIT.
           MOVE O-DRAGON TO AT-OBJ.
           PERFORM AT-P.
           IF OBJ = O-BIRD AND AT-RES = 1 AND PROP(O-DRAGON) = 0
               MOVE 154 TO SP-MSG
               PERFORM RSPEAK
               MOVE O-BIRD TO MV-OBJ
               PERFORM DSTROY
               MOVE 0 TO PROP(O-BIRD)
               IF PLACE(O-SNAKE) = PLAC(O-SNAKE)
                   SUBTRACT 1 FROM TALLY2
               END-IF
               MOVE 2012 TO TR-RC
               GO TO TRDROP-EXIT.
           MOVE O-TROLL TO AT-OBJ.
           PERFORM AT-P.
           IF OBJ = O-BEAR AND AT-RES = 1
               MOVE 163 TO SP-MSG
               PERFORM RSPEAK
               MOVE O-TROLL TO MV-OBJ
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               COMPUTE MV-OBJ = O-TROLL + 100
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               MOVE O-TROLL2 TO MV-OBJ
               MOVE PLAC(O-TROLL) TO MV-WHERE
               PERFORM MOVE-OBJ
               COMPUTE MV-OBJ = O-TROLL2 + 100
               MOVE FIXD(O-TROLL) TO MV-WHERE
               PERFORM MOVE-OBJ
               MOVE O-CHASM TO JG-OBJ
               PERFORM JUGGLE
               MOVE 2 TO PROP(O-TROLL)
               PERFORM DROPPER
               GO TO TRDROP-EXIT.
           IF OBJ NOT = O-VASE OR LOC = PLAC(O-PILLOW)
               MOVE 54 TO SP-MSG
               PERFORM RSPEAK
               PERFORM DROPPER
               GO TO TRDROP-EXIT.
           MOVE 2 TO PROP(O-VASE).
           MOVE O-PILLOW TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1
               MOVE 0 TO PROP(O-VASE).
           MOVE O-VASE TO PS-OBJ.
           COMPUTE PS-SKIP = PROP(O-VASE) + 1.
           PERFORM PSPEAK.
           IF PROP(O-VASE) NOT = 0
               MOVE -1 TO FIXED-AT(O-VASE).
           PERFORM DROPPER.
       TRDROP-EXIT.
           EXIT.
       TROPEN.
           IF OBJ = O-CLAM OR OBJ = O-OYSTER
               MOVE 0 TO K
               IF OBJ = O-OYSTER
                   MOVE 1 TO K
               END-IF
               COMPUTE SPK = 124 + K
               MOVE OBJ TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   COMPUTE SPK = 120 + K
               END-IF
               MOVE O-TRIDNT TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 0
                   COMPUTE SPK = 122 + K
               END-IF
               IF VERB = V-LOCK
                   MOVE 61 TO SPK
               END-IF
               MOVE 2011 TO TR-RC
               IF SPK NOT = 124
                   GO TO TROPEN-EXIT
               END-IF
               MOVE O-CLAM TO MV-OBJ
               PERFORM DSTROY
               MOVE O-OYSTER TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE O-PEARL TO DR-OBJ
               MOVE 105 TO DR-WHERE
               PERFORM DROP-OBJ
               GO TO TROPEN-EXIT.
           IF OBJ = O-DOOR MOVE 111 TO SPK.
           IF OBJ = O-DOOR AND PROP(O-DOOR) = 1 MOVE 54 TO SPK.
           IF OBJ = O-CAGE MOVE 32 TO SPK.
           IF OBJ = O-KEYS MOVE 55 TO SPK.
           IF OBJ = O-GRATE OR OBJ = O-CHAIN MOVE 31 TO SPK.
           MOVE 2011 TO TR-RC.
           IF SPK NOT = 31 GO TO TROPEN-EXIT.
           MOVE O-KEYS TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 0 GO TO TROPEN-EXIT.
           IF OBJ = O-CHAIN
               IF VERB = V-LOCK
                   MOVE 172 TO SPK
                   IF PROP(O-CHAIN) NOT = 0
                       MOVE 34 TO SPK
                   END-IF
                   IF LOC NOT = PLAC(O-CHAIN)
                       MOVE 173 TO SPK
                   END-IF
                   IF SPK NOT = 172
                       GO TO TROPEN-EXIT
                   END-IF
                   MOVE 2 TO PROP(O-CHAIN)
                   MOVE O-CHAIN TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 1
                       MOVE O-CHAIN TO DR-OBJ
                       MOVE LOC TO DR-WHERE
                       PERFORM DROP-OBJ
                   END-IF
                   MOVE -1 TO FIXED-AT(O-CHAIN)
                   GO TO TROPEN-EXIT
               END-IF
               MOVE 171 TO SPK
               IF PROP(O-BEAR) = 0
                   MOVE 41 TO SPK
               END-IF
               IF PROP(O-CHAIN) = 0
                   MOVE 37 TO SPK
               END-IF
               IF SPK NOT = 171
                   GO TO TROPEN-EXIT
               END-IF
               MOVE 0 TO PROP(O-CHAIN)
               MOVE 0 TO FIXED-AT(O-CHAIN)
               IF PROP(O-BEAR) NOT = 3
                   MOVE 2 TO PROP(O-BEAR)
               END-IF
               COMPUTE FIXED-AT(O-BEAR) = 2 - PROP(O-BEAR)
               GO TO TROPEN-EXIT.
           IF CLOSNG NOT = 0
               MOVE 130 TO K
               IF PANIC = 0
                   MOVE 15 TO CLOCK2
               END-IF
               MOVE 1 TO PANIC
               MOVE 2010 TO TR-RC
               GO TO TROPEN-EXIT.
           COMPUTE K = 34 + PROP(O-GRATE).
           MOVE 1 TO PROP(O-GRATE).
           IF VERB = V-LOCK
               MOVE 0 TO PROP(O-GRATE).
           COMPUTE K = K + 2 * PROP(O-GRATE).
           MOVE 2010 TO TR-RC.
       TROPEN-EXIT.
           EXIT.
       TRKILL.
           PERFORM VARYING TR-I FROM 1 BY 1 UNTIL TR-I > 5
               IF DLOC(TR-I) = LOC AND DFLAG NOT < 2
                   MOVE 99 TO TR-I
               END-IF
           END-PERFORM.
           IF TR-I = 6
               MOVE 0 TO TR-I.
           IF OBJ = 0
               IF TR-I NOT = 0
                   MOVE O-DWARF TO OBJ
               END-IF
               MOVE O-SNAKE TO HERE-OBJ
               PERFORM HERE
               IF HERE-RES = 1
                   COMPUTE OBJ = OBJ * 100 + O-SNAKE
               END-IF
               MOVE O-DRAGON TO AT-OBJ
               PERFORM AT-P
               IF AT-RES = 1 AND PROP(O-DRAGON) = 0
                   COMPUTE OBJ = OBJ * 100 + O-DRAGON
               END-IF
               MOVE O-TROLL TO AT-OBJ
               PERFORM AT-P
               IF AT-RES = 1
                   COMPUTE OBJ = OBJ * 100 + O-TROLL
               END-IF
               MOVE O-BEAR TO HERE-OBJ
               PERFORM HERE
               IF HERE-RES = 1 AND PROP(O-BEAR) = 0
                   COMPUTE OBJ = OBJ * 100 + O-BEAR
               END-IF
               IF OBJ > 100
                   MOVE 8000 TO TR-RC
                   GO TO TRKILL-EXIT
               END-IF
               IF OBJ = 0
                   MOVE O-BIRD TO HERE-OBJ
                   PERFORM HERE
                   IF HERE-RES = 1 AND VERB NOT = V-THROW
                       MOVE O-BIRD TO OBJ
                   END-IF
                   MOVE O-CLAM TO HERE-OBJ
                   PERFORM HERE
                   MOVE HERE-RES TO TOT-RES
                   MOVE O-OYSTER TO HERE-OBJ
                   PERFORM HERE
                   IF TOT-RES = 1 OR HERE-RES = 1
                       COMPUTE OBJ = 100 * OBJ + O-CLAM
                   END-IF
                   IF OBJ > 100
                       MOVE 8000 TO TR-RC
                       GO TO TRKILL-EXIT
                   END-IF
               END-IF
           END-IF.
           IF OBJ = O-BIRD
               MOVE 137 TO SPK
               IF CLOSED NOT = 0
                   MOVE 2011 TO TR-RC
                   GO TO TRKILL-EXIT
               END-IF
               MOVE O-BIRD TO MV-OBJ
               PERFORM DSTROY
               MOVE 0 TO PROP(O-BIRD)
               IF PLACE(O-SNAKE) = PLAC(O-SNAKE)
                   ADD 1 TO TALLY2
               END-IF
               MOVE 45 TO SPK.
           IF OBJ = 0 MOVE 44 TO SPK.
           IF OBJ = O-CLAM OR OBJ = O-OYSTER MOVE 150 TO SPK.
           IF OBJ = O-SNAKE MOVE 46 TO SPK.
           IF OBJ = O-DWARF MOVE 49 TO SPK.
           IF OBJ = O-DWARF AND CLOSED NOT = 0
               MOVE 19000 TO TR-RC
               GO TO TRKILL-EXIT.
           IF OBJ = O-DRAGON MOVE 147 TO SPK.
           IF OBJ = O-TROLL MOVE 157 TO SPK.
           IF OBJ = O-BEAR
               COMPUTE NQ = PROP(O-BEAR) + 1
               DIVIDE NQ BY 2 GIVING NR
               COMPUTE SPK = 165 + NR.
           IF OBJ NOT = O-DRAGON OR PROP(O-DRAGON) NOT = 0
               MOVE 2011 TO TR-RC
               GO TO TRKILL-EXIT.
           MOVE 49 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 0 TO VERB OBJ.
           PERFORM GETIN THRU GETIN-EXIT.
           IF WD1 NOT = "y" AND WD1-FIRST5 NOT = "yes  "
               MOVE 2608 TO TR-RC
               GO TO TRKILL-EXIT.
           MOVE O-DRAGON TO PS-OBJ.
           MOVE 1 TO PS-SKIP.
           PERFORM PSPEAK.
           MOVE 2 TO PROP(O-DRAGON).
           MOVE 0 TO PROP(O-RUG).
           COMPUTE NQ = PLAC(O-DRAGON) + FIXD(O-DRAGON).
           DIVIDE NQ BY 2 GIVING K.
           COMPUTE MV-OBJ = O-DRAGON + 100.
           MOVE -1 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           COMPUTE MV-OBJ = O-RUG + 100.
           MOVE 0 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-DRAGON TO MV-OBJ.
           MOVE K TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-RUG TO MV-OBJ.
           MOVE K TO MV-WHERE.
           PERFORM MOVE-OBJ.
           PERFORM VARYING OBJ FROM 1 BY 1 UNTIL OBJ > 100
               IF PLACE(OBJ) = PLAC(O-DRAGON)
                   OR PLACE(OBJ) = FIXD(O-DRAGON)
                   MOVE OBJ TO MV-OBJ
                   MOVE K TO MV-WHERE
                   PERFORM MOVE-OBJ
               END-IF
           END-PERFORM.
           MOVE K TO LOC.
           MOVE M-NULL TO K.
           MOVE 8 TO TR-RC.
       TRKILL-EXIT.
           EXIT.
       TRTOSS.
           MOVE O-ROD2 TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1 AND OBJ = O-ROD
               MOVE O-ROD TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 0
                   MOVE O-ROD2 TO OBJ
               END-IF
           END-IF.
           MOVE OBJ TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 0
               MOVE 2011 TO TR-RC
               GO TO TRTOSS-EXIT.
           MOVE O-TROLL TO AT-OBJ.
           PERFORM AT-P.
           IF OBJ NOT < 50 AND OBJ NOT > MAXTRS AND AT-RES = 1
               MOVE 159 TO SPK
               MOVE OBJ TO DR-OBJ
               MOVE 0 TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE O-TROLL TO MV-OBJ
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               COMPUTE MV-OBJ = O-TROLL + 100
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               MOVE O-TROLL2 TO DR-OBJ
               MOVE PLAC(O-TROLL) TO DR-WHERE
               PERFORM DROP-OBJ
               COMPUTE DR-OBJ = O-TROLL2 + 100
               MOVE FIXD(O-TROLL) TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE O-CHASM TO JG-OBJ
               PERFORM JUGGLE
               MOVE 2011 TO TR-RC
               GO TO TRTOSS-EXIT.
           MOVE O-BEAR TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ = O-FOOD AND HERE-RES = 1
               MOVE O-BEAR TO OBJ
               MOVE 9210 TO TR-RC
               GO TO TRTOSS-EXIT.
           IF OBJ NOT = O-AXE
               MOVE 9020 TO TR-RC
               GO TO TRTOSS-EXIT.
           PERFORM VARYING TR-I FROM 1 BY 1 UNTIL TR-I > 5
               IF DLOC(TR-I) = LOC
                   MOVE 48 TO SPK
                   MOVE 3 TO RAN-RANGE
                   PERFORM RAN
                   IF RAN-RES = 0 OR SAVED NOT = -1
                       GO TO L9175
                   END-IF
                   MOVE 0 TO DSEEN(TR-I)
                   MOVE 0 TO DLOC(TR-I)
                   MOVE 47 TO SPK
                   ADD 1 TO DKILL
                   IF DKILL = 1
                       MOVE 149 TO SPK
                   END-IF
                   GO TO L9175
               END-IF
           END-PERFORM.
           MOVE 152 TO SPK.
           MOVE O-DRAGON TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1 AND PROP(O-DRAGON) = 0 GO TO L9175.
           MOVE 158 TO SPK.
           MOVE O-TROLL TO AT-OBJ.
           PERFORM AT-P.
           IF AT-RES = 1 GO TO L9175.
           MOVE O-BEAR TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1 AND PROP(O-BEAR) = 0
               MOVE 164 TO SPK
               MOVE O-AXE TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE -1 TO FIXED-AT(O-AXE)
               MOVE 1 TO PROP(O-AXE)
               MOVE O-BEAR TO JG-OBJ
               PERFORM JUGGLE
               MOVE 2011 TO TR-RC
               GO TO TRTOSS-EXIT.
           MOVE 0 TO OBJ.
           MOVE 9120 TO TR-RC.
           GO TO TRTOSS-EXIT.
       L9175.
           MOVE SPK TO SP-MSG.
           PERFORM RSPEAK.
           MOVE O-AXE TO DR-OBJ.
           MOVE LOC TO DR-WHERE.
           PERFORM DROP-OBJ.
           MOVE M-NULL TO K.
           MOVE 8 TO TR-RC.
       TRTOSS-EXIT.
           EXIT.
       TRFEED.
           MOVE 2011 TO TR-RC.
           IF OBJ = O-BIRD
               MOVE 100 TO SPK
           ELSE
               IF OBJ = O-SNAKE OR OBJ = O-DRAGON OR OBJ = O-TROLL
                   PERFORM TRFEED-BEAST
               ELSE
                   IF OBJ = O-DWARF
                       MOVE O-FOOD TO HERE-OBJ
                       PERFORM HERE
                       IF HERE-RES = 1
                           MOVE 103 TO SPK
                           ADD 1 TO DFLAG
                       END-IF
                   ELSE
                       IF OBJ = O-BEAR
                           PERFORM TRFEED-BEAR
                       ELSE
                           MOVE 14 TO SPK
                       END-IF
                   END-IF
               END-IF
           END-IF.
       TRFEED-BEAST.
           MOVE 102 TO SPK.
           IF OBJ = O-DRAGON AND PROP(O-DRAGON) NOT = 0
               MOVE 110 TO SPK.
           IF OBJ = O-TROLL
               MOVE 182 TO SPK.
           MOVE O-BIRD TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ = O-SNAKE AND CLOSED = 0 AND HERE-RES = 1
               MOVE 101 TO SPK
               MOVE O-BIRD TO MV-OBJ
               PERFORM DSTROY
               MOVE 0 TO PROP(O-BIRD)
               ADD 1 TO TALLY2.
       TRFEED-BEAR.
           IF PROP(O-BEAR) = 0
               MOVE 102 TO SPK.
           IF PROP(O-BEAR) = 3
               MOVE 110 TO SPK.
           MOVE O-FOOD TO HERE-OBJ.
           PERFORM HERE.
           IF HERE-RES = 1
               MOVE O-FOOD TO MV-OBJ
               PERFORM DSTROY
               MOVE 1 TO PROP(O-BEAR)
               MOVE 0 TO FIXED-AT(O-AXE)
               MOVE 0 TO PROP(O-AXE)
               MOVE 168 TO SPK.
       TRFILL.
           IF OBJ = O-VASE
               MOVE 29 TO SPK
               MOVE LOC TO LQL-LOC
               PERFORM LIQLOC
               IF LQL-RES = 0
                   MOVE 144 TO SPK
               END-IF
               MOVE O-VASE TO TOT-OBJ
               PERFORM TOTING
               IF LQL-RES = 0 OR TOT-RES = 0
                   MOVE 2011 TO TR-RC
                   GO TO TRFILL-EXIT
               END-IF
               MOVE 145 TO SP-MSG
               PERFORM RSPEAK
               MOVE 2 TO PROP(O-VASE)
               MOVE -1 TO FIXED-AT(O-VASE)
               MOVE 9020 TO TR-RC
               GO TO TRFILL-EXIT.
           IF OBJ NOT = 0 AND OBJ NOT = O-BOTTLE
               MOVE 2011 TO TR-RC
               GO TO TRFILL-EXIT.
           MOVE O-BOTTLE TO HERE-OBJ.
           PERFORM HERE.
           IF OBJ = 0 AND HERE-RES = 0
               MOVE 8000 TO TR-RC
               GO TO TRFILL-EXIT.
           MOVE 107 TO SPK.
           MOVE LOC TO LQL-LOC.
           PERFORM LIQLOC.
           IF LQL-RES = 0 MOVE 106 TO SPK.
           PERFORM LIQ.
           IF LIQ-RES NOT = 0 MOVE 105 TO SPK.
           MOVE 2011 TO TR-RC.
           IF SPK NOT = 107 GO TO TRFILL-EXIT.
           DIVIDE CONDB(LOC) BY 4 GIVING NQ REMAINDER NR.
           DIVIDE NR BY 2 GIVING NQ.
           COMPUTE PROP(O-BOTTLE) = NQ * 2.
           PERFORM LIQ.
           MOVE LIQ-RES TO K.
           MOVE O-BOTTLE TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1
               MOVE -1 TO PLACE(K).
           IF K = O-OIL MOVE 108 TO SPK.
       TRFILL-EXIT.
           EXIT.
      *===============================================================
      * subr.c: toting() here() at() liq2() liq() liqloc() bitset()
      * forced() dark() pct(); wizard.c: ran()
      *===============================================================
      * an object over 100 (a fixed object's second place, which the
      * intransitive TAKE can pick up) is never toted: the reference
      * reads past place[] there and finds no -1 (see README)
       TOTING.
           MOVE 0 TO TOT-RES.
           IF TOT-OBJ > 0 AND TOT-OBJ < 101
               IF PLACE(TOT-OBJ) = -1
                   MOVE 1 TO TOT-RES.
       HERE.
           MOVE 0 TO HERE-RES.
           IF HERE-OBJ > 0 AND HERE-OBJ < 101
               IF PLACE(HERE-OBJ) = LOC OR PLACE(HERE-OBJ) = -1
                   MOVE 1 TO HERE-RES.
       AT-P.
           MOVE 0 TO AT-RES.
           IF AT-OBJ > 0 AND AT-OBJ < 101
               IF PLACE(AT-OBJ) = LOC OR FIXED-AT(AT-OBJ) = LOC
                   MOVE 1 TO AT-RES.
       LIQ2.
           DIVIDE LIQ2-P BY 2 GIVING LQL-C.
           COMPUTE LIQ2-RES = (1 - LIQ2-P) * O-WATER
               + LQL-C * (O-WATER + O-OIL).
       LIQ.
           MOVE PROP(O-BOTTLE) TO LIQ-I.
           IF LIQ-I > -1 - LIQ-I
               MOVE LIQ-I TO LIQ2-P
           ELSE
               COMPUTE LIQ2-P = -1 - LIQ-I.
           PERFORM LIQ2.
           MOVE LIQ2-RES TO LIQ-RES.
       LIQLOC.
           MOVE 0 TO LQL-C.
           IF LQL-LOC > 0 AND LQL-LOC < 141
               MOVE CONDB(LQL-LOC) TO LQL-C.
           DIVIDE LQL-C BY 2 GIVING LQL-I.
           COMPUTE NQ = LQL-I * 2.
           DIVIDE NQ BY 8 GIVING NR REMAINDER LQL-J.
           SUBTRACT 5 FROM LQL-J.
           DIVIDE LQL-C BY 4 GIVING LQL-L.
           DIVIDE LQL-L BY 2 GIVING NQ REMAINDER LQL-L.
           COMPUTE LIQ2-P = LQL-J * LQL-L + 1.
           PERFORM LIQ2.
           MOVE LIQ2-RES TO LQL-RES.
      * cond[l] & setbit[n]: setbit[n] is 2 ** n
       BITSET.
           MOVE 0 TO BS-RES.
           IF BS-L > 0 AND BS-L < 141 AND BS-N > 0 AND BS-N < 16
               DIVIDE CONDB(BS-L) BY SETBIT(BS-N) GIVING NQ
               DIVIDE NQ BY 2 GIVING NR REMAINDER NQ
               IF NQ = 1
                   MOVE 1 TO BS-RES.
       FORCED.
           MOVE 0 TO FC-RES.
           IF FC-LOC > 0 AND FC-LOC < 141
               IF CONDB(FC-LOC) = 2
                   MOVE 1 TO FC-RES.
       DARK.
           MOVE 0 TO DK-RES.
           DIVIDE CONDB(LOC) BY 2 GIVING NQ REMAINDER NR.
           IF NR = 0
               IF PROP(O-LAMP) = 0
                   MOVE 1 TO DK-RES
               ELSE
                   MOVE O-LAMP TO HERE-OBJ
                   PERFORM HERE
                   IF HERE-RES = 0
                       MOVE 1 TO DK-RES.
       PCT.
           MOVE 100 TO RAN-RANGE.
           PERFORM RAN.
           MOVE 0 TO PCT-RES.
           IF RAN-RES < PCT-N
               MOVE 1 TO PCT-RES.
      * the Seventh Edition rand(): RANDX = RANDX * 1103515245 + 12345
      * modulo 2**32, in pieces that fit 18 digits; the result is
      * RANDX modulo 2**31.  ran(range) is that modulo the range.
       RAN.
           COMPUTE NQ = RANDX * 16838.
           DIVIDE NQ BY 65536 GIVING BIG-A REMAINDER NR.
           COMPUTE BIG-A = NR * 65536 + RANDX * 20077 + 12345.
           DIVIDE BIG-A BY 4294967296 GIVING BIG-B REMAINDER RANDX.
           DIVIDE RANDX BY 2147483648 GIVING BIG-B REMAINDER NQ.
           DIVIDE NQ BY RAN-RANGE GIVING BIG-B REMAINDER RAN-RES.
      *===============================================================
      * vocab.c: move() put() carry() drop() dstroy() juggle()
      *===============================================================
       MOVE-OBJ.
           IF MV-OBJ NOT > 100
               MOVE PLACE(MV-OBJ) TO MV-FROM
           ELSE
               COMPUTE IX = MV-OBJ - 100
               MOVE FIXED-AT(IX) TO MV-FROM.
           IF MV-FROM > 0 AND MV-FROM NOT > 300
               MOVE MV-OBJ TO CA-OBJ
               MOVE MV-FROM TO CA-WHERE
               PERFORM CARRY THRU CARRY-EXIT.
           MOVE MV-OBJ TO DR-OBJ.
           MOVE MV-WHERE TO DR-WHERE.
           PERFORM DROP-OBJ.
       PUT.
           PERFORM MOVE-OBJ.
           COMPUTE PU-RES = -1 - PU-RES.
       DSTROY.
           MOVE 0 TO MV-WHERE.
           PERFORM MOVE-OBJ.
       JUGGLE.
           MOVE PLACE(JG-OBJ) TO JG-I.
           MOVE FIXED-AT(JG-OBJ) TO JG-J.
           MOVE JG-OBJ TO MV-OBJ.
           MOVE JG-I TO MV-WHERE.
           PERFORM MOVE-OBJ.
           COMPUTE MV-OBJ = JG-OBJ + 100.
           MOVE JG-J TO MV-WHERE.
           PERFORM MOVE-OBJ.
       CARRY.
           IF CA-OBJ NOT > 100
               IF PLACE(CA-OBJ) = -1
                   GO TO CARRY-EXIT
               END-IF
               MOVE -1 TO PLACE(CA-OBJ)
               ADD 1 TO HOLDNG.
           IF ATLOC(CA-WHERE) = CA-OBJ
               MOVE LINKS(CA-OBJ) TO ATLOC(CA-WHERE)
               GO TO CARRY-EXIT.
           MOVE ATLOC(CA-WHERE) TO CA-TEMP.
           PERFORM UNTIL CA-TEMP = 0 OR LINKS(CA-TEMP) = CA-OBJ
               MOVE LINKS(CA-TEMP) TO CA-TEMP
           END-PERFORM.
           IF CA-TEMP NOT = 0
               MOVE LINKS(CA-OBJ) TO LINKS(CA-TEMP).
       CARRY-EXIT.
           EXIT.
       DROP-OBJ.
           IF DR-OBJ > 100
               COMPUTE IX = DR-OBJ - 100
               MOVE DR-WHERE TO FIXED-AT(IX)
           ELSE
               IF PLACE(DR-OBJ) = -1
                   SUBTRACT 1 FROM HOLDNG
               END-IF
               MOVE DR-WHERE TO PLACE(DR-OBJ).
           IF DR-WHERE > 0
               MOVE ATLOC(DR-WHERE) TO LINKS(DR-OBJ)
               MOVE DR-OBJ TO ATLOC(DR-WHERE).
      *---------------------------------------------------------------
      * vocab(word, type): VB-WORD, VB-TYPE -1 (a user's word) or a
      * word type; VB-RES the value, -1 for an unknown user's word
      *---------------------------------------------------------------
       VOCAB.
           MOVE 20 TO VB-I.
           PERFORM UNTIL VB-I = 0 OR VB-CH(VB-I) NOT = " "
               SUBTRACT 1 FROM VB-I
           END-PERFORM.
           MOVE VB-I TO VB-SLEN.
           MOVE 0 TO VB-HASH.
           PERFORM VARYING VB-I FROM 1 BY 1
               UNTIL VB-I > 5 OR VB-I > VB-SLEN
               MOVE VB-CH(VB-I) TO OC-C
               PERFORM ASCII-CODE
               ADD VB-CODE TO VB-HASH
           END-PERFORM.
           COMPUTE NQ = VB-HASH * 3719.
           DIVIDE NQ BY 32768 GIVING NR REMAINDER VB-HASH.
           DIVIDE VB-HASH BY 512 GIVING NR REMAINDER VB-ADR.
           MOVE "N" TO VB-DONE.
           PERFORM VOCAB-PROBE UNTIL VB-DONE = "Y".
       VOCAB-EXIT.
           EXIT.
      * one slot: VB-ADR is the C index (0-511)
       VOCAB-PROBE.
           COMPUTE IX = VB-ADR + 1.
           IF VOC-VAL(IX) = 0
               IF VB-TYPE = -1
                   MOVE -1 TO VB-RES
                   MOVE "Y" TO VB-DONE
               ELSE
                   MOVE 30 TO NUM-OUT
                   GO TO GAME-BUG
               END-IF
           ELSE
               MOVE VOC-WORD(IX) TO VB-STORED
               MOVE "Y" TO VB-MATCH
               PERFORM VARYING VB-I FROM 1 BY 1
                   UNTIL VB-I > 5 OR VB-SCH(VB-I) = " "
                   IF VB-CH(VB-I) NOT = VB-SCH(VB-I)
                       MOVE "N" TO VB-MATCH
                   END-IF
               END-PERFORM
               SUBTRACT 1 FROM VB-I
               IF VB-TYPE = -1
                   IF VB-MATCH = "Y" AND VB-SLEN NOT = VB-I
                       AND VB-I < 5
                       MOVE "N" TO VB-MATCH
                   END-IF
                   IF VB-MATCH = "Y"
                       MOVE VOC-VAL(IX) TO VB-RES
                       MOVE "Y" TO VB-DONE
                   END-IF
               ELSE
                   IF VB-MATCH = "Y"
                       DIVIDE VOC-VAL(IX) BY 1000 GIVING NQ
                           REMAINDER NR
                       IF NQ = VB-TYPE
                           MOVE NR TO VB-RES
                           MOVE "Y" TO VB-DONE
                       END-IF
                   END-IF
               END-IF
           END-IF.
           ADD 1 TO VB-ADR.
           IF VB-ADR = 512
               MOVE 0 TO VB-ADR.
      * the ASCII code of OC-C (0 when it is not printable ASCII)
       ASCII-CODE.
           MOVE 0 TO VB-CODE.
           PERFORM VARYING NE-K FROM 1 BY 1
               UNTIL NE-K > 95 OR VB-CODE > 0
               IF ASCII-CH(NE-K) = OC-C
                   COMPUTE VB-CODE = NE-K + 31
               END-IF
           END-PERFORM.
HOST       IF OC-C = TAB-CHAR
HOST           MOVE 9 TO VB-CODE.
      *===============================================================
      * subr.c: fdwarf() - the dwarves and the pirate (71, 6000-6030)
      *===============================================================
       FDWARF.
           MOVE LOC TO FC-LOC.
           PERFORM FORCED.
           MOVE LOC TO BS-L.
           MOVE 3 TO BS-N.
           PERFORM BITSET.
           IF NEWLOC NOT = LOC AND FC-RES = 0 AND BS-RES = 0
               PERFORM VARYING FD-I FROM 1 BY 1 UNTIL FD-I > 5
                   IF ODLOC(FD-I) = NEWLOC AND DSEEN(FD-I) NOT = 0
                       MOVE LOC TO NEWLOC
                       MOVE 2 TO SP-MSG
                       PERFORM RSPEAK
                       MOVE 9 TO FD-I
                   END-IF
               END-PERFORM
           END-IF.
           MOVE NEWLOC TO LOC.
           MOVE 2000 TO FD-RC.
           MOVE LOC TO FC-LOC.
           PERFORM FORCED.
           MOVE NEWLOC TO BS-L.
           PERFORM BITSET.
           IF LOC = 0 OR FC-RES = 1 OR BS-RES = 1
               GO TO FDWARF-EXIT.
           IF DFLAG = 0
               IF LOC NOT < 15
                   MOVE 1 TO DFLAG
               END-IF
               GO TO FDWARF-EXIT.
           IF DFLAG = 1
               IF LOC < 15
                   GO TO FDWARF-EXIT
               END-IF
               MOVE 95 TO PCT-N
               PERFORM PCT
               IF PCT-RES = 1
                   GO TO FDWARF-EXIT
               END-IF
               MOVE 2 TO DFLAG
               PERFORM 2 TIMES
                   MOVE 5 TO RAN-RANGE
                   PERFORM RAN
                   COMPUTE FD-J = 1 + RAN-RES
                   MOVE 50 TO PCT-N
                   PERFORM PCT
                   IF PCT-RES = 1 AND SAVED = -1
                       MOVE 0 TO DLOC(FD-J)
                   END-IF
               END-PERFORM
               PERFORM VARYING FD-I FROM 1 BY 1 UNTIL FD-I > 5
                   IF DLOC(FD-I) = LOC
                       MOVE DALTLC TO DLOC(FD-I)
                   END-IF
                   MOVE DLOC(FD-I) TO ODLOC(FD-I)
               END-PERFORM
               MOVE 3 TO SP-MSG
               PERFORM RSPEAK
               MOVE O-AXE TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ
               GO TO FDWARF-EXIT.
           MOVE 0 TO DTOTAL ATTACK STICK.
           PERFORM FDWARF-ONE THRU FDWARF-ONE-EXIT
               VARYING FD-I FROM 1 BY 1 UNTIL FD-I > 6.
           IF DTOTAL = 0
               GO TO FDWARF-EXIT.
           IF DTOTAL NOT = 1
               MOVE "There are " TO STR-BUF
               MOVE 10 TO STR-LEN
               PERFORM OUT-STR
               MOVE DTOTAL TO NUM-OUT
               PERFORM OUT-NUM
               MOVE " threatening little dwarves " TO STR-BUF
               MOVE 28 TO STR-LEN
               PERFORM OUT-STR
               MOVE "in the room with you." TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
           ELSE
               MOVE 4 TO SP-MSG
               PERFORM RSPEAK.
           IF ATTACK = 0
               GO TO FDWARF-EXIT.
           IF DFLAG = 2
               MOVE 3 TO DFLAG.
           IF SAVED NOT = -1
               MOVE 20 TO DFLAG.
           IF ATTACK NOT = 1
               MOVE ATTACK TO NUM-OUT
               PERFORM OUT-NUM
               MOVE " of them throw knives at you!" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               MOVE 6 TO K
           ELSE
               MOVE 5 TO SP-MSG
               PERFORM RSPEAK
               MOVE 52 TO K.
      * 82
           IF STICK NOT > 1
               COMPUTE SP-MSG = K + STICK
               PERFORM RSPEAK
               IF STICK = 0
                   GO TO FDWARF-EXIT
               END-IF
           ELSE
               MOVE STICK TO NUM-OUT
               PERFORM OUT-NUM
               MOVE " of them get you!" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE.
           MOVE LOC TO OLDLC2.
           MOVE 99 TO FD-RC.
       FDWARF-EXIT.
           EXIT.
      * one dwarf (FD-I 1-5) or the pirate (6): 6010-6030
       FDWARF-ONE.
           IF DLOC(FD-I) = 0
               GO TO FDWARF-ONE-EXIT.
           MOVE 1 TO FD-J.
           MOVE DLOC(FD-I) TO IX.
           MOVE TRV-FIRST(IX) TO FD-KK.
           PERFORM UNTIL FD-KK = 0
               MOVE TRV-TLOC(FD-KK) TO NEWLOC
               MOVE "Y" TO CH-GO
               IF NEWLOC > 300 OR NEWLOC < 15
                   OR NEWLOC = ODLOC(FD-I) OR FD-J NOT < 20
                   OR NEWLOC = DLOC(FD-I)
                   MOVE "N" TO CH-GO
               END-IF
               IF CH-GO = "Y" AND FD-J > 1
                   COMPUTE IX = FD-J - 1
                   IF NEWLOC = TK(IX)
                       MOVE "N" TO CH-GO
                   END-IF
               END-IF
               IF CH-GO = "Y"
                   MOVE NEWLOC TO FC-LOC
                   PERFORM FORCED
                   IF FC-RES = 1
                       MOVE "N" TO CH-GO
                   END-IF
               END-IF
               IF CH-GO = "Y" AND FD-I = 6
                   MOVE NEWLOC TO BS-L
                   MOVE 3 TO BS-N
                   PERFORM BITSET
                   IF BS-RES = 1
                       MOVE "N" TO CH-GO
                   END-IF
               END-IF
               IF CH-GO = "Y" AND TRV-COND(FD-KK) = 100
                   MOVE "N" TO CH-GO
               END-IF
               IF CH-GO = "Y"
                   MOVE NEWLOC TO TK(FD-J)
                   ADD 1 TO FD-J
               END-IF
               MOVE TRV-NEXT(FD-KK) TO FD-KK
           END-PERFORM.
           MOVE ODLOC(FD-I) TO TK(FD-J).
           IF FD-J NOT < 2
               SUBTRACT 1 FROM FD-J.
           MOVE FD-J TO RAN-RANGE.
           PERFORM RAN.
           COMPUTE FD-J = 1 + RAN-RES.
           MOVE DLOC(FD-I) TO ODLOC(FD-I).
           MOVE TK(FD-J) TO DLOC(FD-I).
           MOVE 0 TO IX.
           IF DSEEN(FD-I) NOT = 0 AND LOC NOT < 15
               MOVE 1 TO IX.
           IF DLOC(FD-I) = LOC OR ODLOC(FD-I) = LOC
               MOVE 1 TO IX.
           MOVE IX TO DSEEN(FD-I).
           IF DSEEN(FD-I) = 0
               GO TO FDWARF-ONE-EXIT.
           MOVE LOC TO DLOC(FD-I).
           IF FD-I = 6
               GO TO FDWARF-PIRATE.
      * 6027
           ADD 1 TO DTOTAL.
           IF ODLOC(FD-I) NOT = DLOC(FD-I)
               GO TO FDWARF-ONE-EXIT.
           ADD 1 TO ATTACK.
           IF KNFLOC NOT < 0
               MOVE LOC TO KNFLOC.
           MOVE 1000 TO RAN-RANGE.
           PERFORM RAN.
           IF RAN-RES < 95 * (DFLAG - 2)
               ADD 1 TO STICK.
           GO TO FDWARF-ONE-EXIT.
      * the pirate's spotted him
       FDWARF-PIRATE.
           IF LOC = CHLOC OR PROP(O-CHEST) NOT < 0
               GO TO FDWARF-ONE-EXIT.
           MOVE 0 TO K.
           PERFORM VARYING FD-J FROM 50 BY 1 UNTIL FD-J > MAXTRS
               MOVE "Y" TO CH-GO
               IF FD-J = O-PYRAM AND (LOC = PLAC(O-PYRAM)
                   OR LOC = PLAC(O-EMRALD))
                   MOVE "N" TO CH-GO
               END-IF
               IF CH-GO = "Y"
                   MOVE FD-J TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 1
                       GO TO FDWARF-6022
                   END-IF
               END-IF
               MOVE FD-J TO HERE-OBJ
               PERFORM HERE
               IF HERE-RES = 1
                   MOVE 1 TO K
               END-IF
           END-PERFORM.
           MOVE O-LAMP TO HERE-OBJ.
           PERFORM HERE.
           IF TALLY-N = TALLY2 + 1 AND K = 0 AND PLACE(O-CHEST) = 0
               AND HERE-RES = 1 AND PROP(O-LAMP) = 1
               GO TO FDWARF-6025.
           IF ODLOC(6) NOT = DLOC(6)
               MOVE 20 TO PCT-N
               PERFORM PCT
               IF PCT-RES = 1
                   MOVE 127 TO SP-MSG
                   PERFORM RSPEAK.
           GO TO FDWARF-ONE-EXIT.
       FDWARF-6022.
           MOVE 128 TO SP-MSG.
           PERFORM RSPEAK.
           IF PLACE(O-MESSAG) = 0
               MOVE O-CHEST TO MV-OBJ
               MOVE CHLOC TO MV-WHERE
               PERFORM MOVE-OBJ.
           MOVE O-MESSAG TO MV-OBJ.
           MOVE CHLOC2 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           PERFORM VARYING FD-J FROM 50 BY 1 UNTIL FD-J > MAXTRS
               MOVE "Y" TO CH-GO
               IF FD-J = O-PYRAM AND (LOC = PLAC(O-PYRAM)
                   OR LOC = PLAC(O-EMRALD))
                   MOVE "N" TO CH-GO
               END-IF
               IF CH-GO = "Y"
                   MOVE FD-J TO AT-OBJ
                   PERFORM AT-P
                   IF AT-RES = 1 AND FIXED-AT(FD-J) = 0
                       MOVE FD-J TO CA-OBJ
                       MOVE LOC TO CA-WHERE
                       PERFORM CARRY THRU CARRY-EXIT
                   END-IF
                   MOVE FD-J TO TOT-OBJ
                   PERFORM TOTING
                   IF TOT-RES = 1
                       MOVE FD-J TO DR-OBJ
                       MOVE CHLOC TO DR-WHERE
                       PERFORM DROP-OBJ
                   END-IF
               END-IF
           END-PERFORM.
       FDWARF-6024.
           MOVE CHLOC TO DLOC(6) ODLOC(6).
           MOVE 0 TO DSEEN(6).
           GO TO FDWARF-ONE-EXIT.
       FDWARF-6025.
           MOVE 186 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE O-CHEST TO MV-OBJ.
           MOVE CHLOC TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-MESSAG TO MV-OBJ.
           MOVE CHLOC2 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           GO TO FDWARF-6024.
       FDWARF-ONE-EXIT.
           EXIT.
      *===============================================================
      * subr.c: march() mback() specials() trbridge() badmove() (8)
      *===============================================================
       MARCH.
           MOVE LOC TO NEWLOC.
           MOVE TRV-FIRST(LOC) TO TKK.
           IF TKK = 0
               MOVE 26 TO NUM-OUT
               GO TO GAME-BUG.
           MOVE 2 TO MR-RC.
           IF K = M-NULL
               GO TO MARCH-EXIT.
           IF K = M-CAVE
               IF LOC < 8
                   MOVE 57 TO SP-MSG
                   PERFORM RSPEAK
               END-IF
               IF LOC NOT < 8
                   MOVE 58 TO SP-MSG
                   PERFORM RSPEAK
               END-IF
               GO TO MARCH-EXIT.
           IF K = M-LOOK
               IF DETAIL-N < 3
                   MOVE 15 TO SP-MSG
                   PERFORM RSPEAK
               END-IF
               ADD 1 TO DETAIL-N
               MOVE 0 TO WZDARK
               MOVE 0 TO ABB(LOC)
               GO TO MARCH-EXIT.
           IF K = M-BACK
               PERFORM MBACK THRU MBACK-EXIT
               IF MB-RC = 2
                   GO TO MARCH-EXIT
               END-IF
               IF MB-RC = 9
                   GO TO MARCH-L9
               END-IF
               MOVE 100 TO NUM-OUT
               GO TO GAME-BUG.
           MOVE OLDLOC TO OLDLC2.
           MOVE LOC TO OLDLOC.
       MARCH-L9.
           PERFORM UNTIL TKK = 0
               OR TRV-TVERB(TKK) = 1 OR TRV-TVERB(TKK) = K
               MOVE TRV-NEXT(TKK) TO TKK
           END-PERFORM.
           IF TKK = 0
               PERFORM BADMOVE
               GO TO MARCH-EXIT.
       MARCH-L11.
           MOVE TRV-COND(TKK) TO MR-LL1.
           MOVE TRV-TLOC(TKK) TO MR-LL2.
           MOVE MR-LL1 TO NEWLOC.
           DIVIDE NEWLOC BY 100 GIVING NQ REMAINDER K.
           IF NEWLOC > 300
               IF PROP(K) NOT = NQ - 3
                   GO TO MARCH-L16
               END-IF
               GO TO MARCH-L12.
           IF NEWLOC > 100
               MOVE K TO TOT-OBJ
               PERFORM TOTING
               MOVE K TO AT-OBJ
               PERFORM AT-P
               IF TOT-RES = 1 OR (NEWLOC > 200 AND AT-RES = 1)
                   GO TO MARCH-L16
               END-IF
               GO TO MARCH-L12.
           IF NEWLOC NOT = 0
               MOVE NEWLOC TO PCT-N
               PERFORM PCT
               IF PCT-RES = 0
                   GO TO MARCH-L12
               END-IF
           END-IF.
       MARCH-L16.
           MOVE MR-LL2 TO NEWLOC.
           IF NEWLOC NOT > 300
               GO TO MARCH-EXIT.
           IF NEWLOC NOT > 500
               PERFORM SPECIALS THRU SPECIALS-EXIT
               IF SPC-RC = 2
                   GO TO MARCH-EXIT
               END-IF
               IF SPC-RC = 12
                   GO TO MARCH-L12
               END-IF
               IF SPC-RC = 99
                   MOVE 99 TO MR-RC
                   GO TO MARCH-EXIT
               END-IF
               MOVE 101 TO NUM-OUT
               GO TO GAME-BUG.
           COMPUTE SP-MSG = NEWLOC - 500.
           PERFORM RSPEAK.
           MOVE LOC TO NEWLOC.
           GO TO MARCH-EXIT.
       MARCH-L12.
           PERFORM UNTIL TKK = 0
               OR TRV-TLOC(TKK) NOT = MR-LL2
               OR TRV-COND(TKK) NOT = MR-LL1
               MOVE TRV-NEXT(TKK) TO TKK
           END-PERFORM.
           IF TKK = 0
               MOVE 25 TO NUM-OUT
               GO TO GAME-BUG.
           GO TO MARCH-L11.
       MARCH-EXIT.
           EXIT.
       MBACK.
           MOVE OLDLOC TO K.
           MOVE K TO FC-LOC.
           PERFORM FORCED.
           IF FC-RES = 1
               MOVE OLDLC2 TO K.
           MOVE OLDLOC TO OLDLC2.
           MOVE LOC TO OLDLOC.
           MOVE 0 TO MB-TK2.
           IF K = LOC
               MOVE 91 TO SP-MSG
               PERFORM RSPEAK
               MOVE 2 TO MB-RC
               GO TO MBACK-EXIT.
           PERFORM UNTIL TKK = 0
               MOVE TRV-TLOC(TKK) TO MB-LL
               IF MB-LL = K
                   MOVE TRV-TVERB(TKK) TO K
                   MOVE TRV-FIRST(LOC) TO TKK
                   MOVE 9 TO MB-RC
                   GO TO MBACK-EXIT
               END-IF
               IF MB-LL NOT > 300
                   MOVE TRV-FIRST(LOC) TO MB-J
                   MOVE MB-LL TO FC-LOC
                   PERFORM FORCED
                   IF FC-RES = 1 AND K = TRV-TLOC(MB-J)
                       MOVE TKK TO MB-TK2
                   END-IF
               END-IF
               MOVE TRV-NEXT(TKK) TO TKK
           END-PERFORM.
           MOVE MB-TK2 TO TKK.
           IF TKK NOT = 0
               MOVE TRV-TVERB(TKK) TO K
               MOVE TRV-FIRST(LOC) TO TKK
               MOVE 9 TO MB-RC
               GO TO MBACK-EXIT.
           MOVE 140 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 2 TO MB-RC.
       MBACK-EXIT.
           EXIT.
       SPECIALS.
           SUBTRACT 300 FROM NEWLOC.
           MOVE 2 TO SPC-RC.
           IF NEWLOC = 1
               COMPUTE NEWLOC = 99 + 100 - LOC
               MOVE O-EMRALD TO TOT-OBJ
               PERFORM TOTING
               IF HOLDNG = 0 OR (HOLDNG = 1 AND TOT-RES = 1)
                   GO TO SPECIALS-EXIT
               END-IF
               MOVE LOC TO NEWLOC
               MOVE 117 TO SP-MSG
               PERFORM RSPEAK
               GO TO SPECIALS-EXIT.
           IF NEWLOC = 2
               MOVE O-EMRALD TO DR-OBJ
               MOVE LOC TO DR-WHERE
               PERFORM DROP-OBJ
               MOVE 12 TO SPC-RC
               GO TO SPECIALS-EXIT.
           IF NEWLOC = 3
               PERFORM TRBRIDGE
               GO TO SPECIALS-EXIT.
           MOVE 29 TO NUM-OUT.
           GO TO GAME-BUG.
       SPECIALS-EXIT.
           EXIT.
       TRBRIDGE.
           IF PROP(O-TROLL) = 1
               MOVE O-TROLL TO PS-OBJ
               MOVE 1 TO PS-SKIP
               PERFORM PSPEAK
               MOVE 0 TO PROP(O-TROLL)
               MOVE O-TROLL2 TO MV-OBJ
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               COMPUTE MV-OBJ = O-TROLL2 + 100
               MOVE 0 TO MV-WHERE
               PERFORM MOVE-OBJ
               MOVE O-TROLL TO MV-OBJ
               MOVE PLAC(O-TROLL) TO MV-WHERE
               PERFORM MOVE-OBJ
               COMPUTE MV-OBJ = O-TROLL + 100
               MOVE FIXD(O-TROLL) TO MV-WHERE
               PERFORM MOVE-OBJ
               MOVE O-CHASM TO JG-OBJ
               PERFORM JUGGLE
               MOVE LOC TO NEWLOC
               MOVE 2 TO SPC-RC
           ELSE
               COMPUTE NEWLOC = PLAC(O-TROLL) + FIXD(O-TROLL) - LOC
               IF PROP(O-TROLL) = 0
                   MOVE 1 TO PROP(O-TROLL)
               END-IF
               MOVE 2 TO SPC-RC
               MOVE O-BEAR TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE 162 TO SP-MSG
                   PERFORM RSPEAK
                   MOVE 1 TO PROP(O-CHASM)
                   MOVE 2 TO PROP(O-TROLL)
                   MOVE O-BEAR TO DR-OBJ
                   MOVE NEWLOC TO DR-WHERE
                   PERFORM DROP-OBJ
                   MOVE -1 TO FIXED-AT(O-BEAR)
                   MOVE 3 TO PROP(O-BEAR)
                   IF PROP(O-SPICES) < 0
                       ADD 1 TO TALLY2
                   END-IF
                   MOVE NEWLOC TO OLDLC2
                   MOVE 99 TO SPC-RC
               END-IF
           END-IF.
       BADMOVE.
           MOVE 12 TO SPK.
           IF K NOT < 43 AND K NOT > 50 MOVE 9 TO SPK.
           IF K = 29 OR K = 30 MOVE 9 TO SPK.
           IF K = 7 OR K = 36 OR K = 37 MOVE 10 TO SPK.
           IF K = 11 OR K = 19 MOVE 11 TO SPK.
           IF VERB = V-FIND OR VERB = V-INVENT MOVE 59 TO SPK.
           IF K = 62 OR K = 65 MOVE 42 TO SPK.
           IF K = 17 MOVE 80 TO SPK.
           MOVE SPK TO SP-MSG.
           PERFORM RSPEAK.
       GAME-BUG.
           MOVE "Please tell jim@rand.org that fatal bug " TO STR-BUF.
           MOVE 40 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM OUT-NUM.
           MOVE " happened." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO GAME-END.
      *---------------------------------------------------------------
      * checkhints() (2600 &c)
      *---------------------------------------------------------------
       CHECKHINTS.
           PERFORM CHECKHINT-ONE THRU CHECKHINT-ONE-EXIT
               VARYING CH-HINT FROM 4 BY 1 UNTIL CH-HINT > HNTMAX.
       CHECKHINTS-EXIT.
           EXIT.
       CHECKHINT-ONE.
           IF HINTED(CH-HINT) NOT = 0
               GO TO CHECKHINT-ONE-EXIT.
           MOVE LOC TO BS-L.
           MOVE CH-HINT TO BS-N.
           PERFORM BITSET.
           IF BS-RES = 0
               MOVE -1 TO HINTLC(CH-HINT).
           ADD 1 TO HINTLC(CH-HINT).
           COMPUTE CH-IX = CH-HINT * 5 + 1.
           IF HINTLC(CH-HINT) < HINTS(CH-IX)
               GO TO CHECKHINT-ONE-EXIT.
           IF CH-HINT = 4
               MOVE O-KEYS TO HERE-OBJ
               PERFORM HERE
               IF PROP(O-GRATE) = 0 AND HERE-RES = 0
                   GO TO CHECKHINT-40010
               END-IF
               GO TO CHECKHINT-40020.
           IF CH-HINT = 5
               MOVE O-BIRD TO HERE-OBJ
               PERFORM HERE
               MOVE O-ROD TO TOT-OBJ
               PERFORM TOTING
               IF HERE-RES = 1 AND TOT-RES = 1 AND OBJ = O-BIRD
                   GO TO CHECKHINT-40010
               END-IF
               GO TO CHECKHINT-ONE-EXIT.
           IF CH-HINT = 6
               MOVE O-SNAKE TO HERE-OBJ
               PERFORM HERE
               MOVE HERE-RES TO TOT-RES
               MOVE O-BIRD TO HERE-OBJ
               PERFORM HERE
               IF TOT-RES = 1 AND HERE-RES = 0
                   GO TO CHECKHINT-40010
               END-IF
               GO TO CHECKHINT-40020.
           IF CH-HINT = 7
               IF ATLOC(LOC) = 0 AND HOLDNG > 1
                   MOVE "Y" TO CH-GO
                   IF OLDLOC > 0 AND ATLOC(OLDLOC) NOT = 0
                       MOVE "N" TO CH-GO
                   END-IF
                   IF OLDLC2 > 0 AND ATLOC(OLDLC2) NOT = 0
                       MOVE "N" TO CH-GO
                   END-IF
                   IF CH-GO = "Y"
                       GO TO CHECKHINT-40010
                   END-IF
               END-IF
               GO TO CHECKHINT-40020.
           IF CH-HINT = 8
               IF PROP(O-EMRALD) NOT = -1 AND PROP(O-PYRAM) = -1
                   GO TO CHECKHINT-40010
               END-IF
               GO TO CHECKHINT-40020.
           IF CH-HINT = 9
               GO TO CHECKHINT-40010.
           MOVE 27 TO NUM-OUT.
           GO TO GAME-BUG.
       CHECKHINT-40010.
           MOVE 0 TO HINTLC(CH-HINT).
           COMPUTE CH-IX = CH-HINT * 5 + 3.
           MOVE HINTS(CH-IX) TO YS-X.
           MOVE 0 TO YS-Y.
           MOVE 54 TO YS-Z.
           PERFORM YES THRU YES-EXIT.
           IF YS-RES = 0
               GO TO CHECKHINT-ONE-EXIT.
           MOVE "I am prepared to give you a hint, but it will "
               TO STR-BUF.
           MOVE 46 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE "cost you " TO STR-BUF.
           MOVE 9 TO STR-LEN.
           PERFORM OUT-STR.
           COMPUTE CH-IX = CH-HINT * 5 + 2.
           MOVE HINTS(CH-IX) TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " points." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE 175 TO YS-X.
           COMPUTE CH-IX = CH-HINT * 5 + 4.
           MOVE HINTS(CH-IX) TO YS-Y.
           MOVE 54 TO YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO HINTED(CH-HINT).
       CHECKHINT-40020.
           MOVE 0 TO HINTLC(CH-HINT).
       CHECKHINT-ONE-EXIT.
           EXIT.
      *---------------------------------------------------------------
      * closing() (10000) and caveclose() (11000)
      *---------------------------------------------------------------
       CLOSING.
           MOVE 0 TO PROP(O-GRATE) PROP(O-FISSUR).
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 6
               MOVE 0 TO DSEEN(IX) DLOC(IX)
           END-PERFORM.
           MOVE O-TROLL TO MV-OBJ.
           MOVE 0 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           COMPUTE MV-OBJ = O-TROLL + 100.
           MOVE 0 TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-TROLL2 TO MV-OBJ.
           MOVE PLAC(O-TROLL) TO MV-WHERE.
           PERFORM MOVE-OBJ.
           COMPUTE MV-OBJ = O-TROLL2 + 100.
           MOVE FIXD(O-TROLL) TO MV-WHERE.
           PERFORM MOVE-OBJ.
           MOVE O-CHASM TO JG-OBJ.
           PERFORM JUGGLE.
           IF PROP(O-BEAR) NOT = 3
               MOVE O-BEAR TO MV-OBJ
               PERFORM DSTROY.
           MOVE 0 TO PROP(O-CHAIN) FIXED-AT(O-CHAIN).
           MOVE 0 TO PROP(O-AXE) FIXED-AT(O-AXE).
           MOVE 129 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE -1 TO CLOCK1.
           MOVE 1 TO CLOSNG.
      * put(object, where, pval): PU-RES is pval, then the result
       CAVECLOSE.
           MOVE O-BOTTLE TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 1 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-BOTTLE).
           MOVE O-PLANT TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-PLANT).
           MOVE O-OYSTER TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-OYSTER).
           MOVE O-LAMP TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-LAMP).
           MOVE O-ROD TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-ROD).
           MOVE O-DWARF TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-DWARF).
           MOVE 115 TO LOC OLDLOC NEWLOC.
           MOVE O-GRATE TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE O-SNAKE TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 1 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-SNAKE).
           MOVE O-BIRD TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 1 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-BIRD).
           MOVE O-CAGE TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-CAGE).
           MOVE O-ROD2 TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-ROD2).
           MOVE O-PILLOW TO MV-OBJ.
           MOVE 116 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-PILLOW).
           MOVE O-MIRROR TO MV-OBJ.
           MOVE 115 TO MV-WHERE.
           MOVE 0 TO PU-RES.
           PERFORM PUT.
           MOVE PU-RES TO PROP(O-MIRROR).
           MOVE 116 TO FIXED-AT(O-MIRROR).
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 100
               MOVE IX TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE IX TO MV-OBJ
                   PERFORM DSTROY
               END-IF
           END-PERFORM.
           MOVE 132 TO SP-MSG.
           PERFORM RSPEAK.
           MOVE 1 TO CLOSED.
      *---------------------------------------------------------------
      * done.c: score() done() die()
      *---------------------------------------------------------------
       SCORE.
           MOVE 0 TO MXSCOR SC-RES.
           PERFORM VARYING SC-I FROM 50 BY 1 UNTIL SC-I > MAXTRS
               IF PTXT(SC-I) NOT = 0
                   MOVE 12 TO K
                   IF SC-I = O-CHEST
                       MOVE 14 TO K
                   END-IF
                   IF SC-I > O-CHEST
                       MOVE 16 TO K
                   END-IF
                   IF PROP(SC-I) NOT < 0
                       ADD 2 TO SC-RES
                   END-IF
                   IF PLACE(SC-I) = 3 AND PROP(SC-I) = 0
                       COMPUTE SC-RES = SC-RES + K - 2
                   END-IF
                   ADD K TO MXSCOR
               END-IF
           END-PERFORM.
           COMPUTE SC-RES = SC-RES + (MAXDIE - NUMDIE) * 10.
           COMPUTE MXSCOR = MXSCOR + MAXDIE * 10.
           IF SCORNG = 0 AND GAVEUP = 0
               ADD 4 TO SC-RES.
           ADD 4 TO MXSCOR.
           IF DFLAG NOT = 0
               ADD 25 TO SC-RES.
           ADD 25 TO MXSCOR.
           IF CLOSNG NOT = 0
               ADD 25 TO SC-RES.
           ADD 25 TO MXSCOR.
           IF CLOSED NOT = 0
               IF BONUS = 0 ADD 10 TO SC-RES END-IF
               IF BONUS = 135 ADD 25 TO SC-RES END-IF
               IF BONUS = 134 ADD 30 TO SC-RES END-IF
               IF BONUS = 133 ADD 45 TO SC-RES END-IF
           END-IF.
           ADD 45 TO MXSCOR.
           IF PLACE(O-MAGZIN) = 108
               ADD 1 TO SC-RES.
           ADD 1 TO MXSCOR.
           ADD 2 TO SC-RES.
           ADD 2 TO MXSCOR.
           PERFORM VARYING SC-I FROM 1 BY 1 UNTIL SC-I > HNTMAX
               IF HINTED(SC-I) NOT = 0
                   COMPUTE SC-IX = SC-I * 5 + 2
                   SUBTRACT HINTS(SC-IX) FROM SC-RES
               END-IF
           END-PERFORM.
      * done(entry): DONE-ENTRY 1 (13000), 2 (20000) or 3 (19000)
       GAME-DONE.
           IF DONE-ENTRY = 1
               MOVE 1 TO SP-MSG
               PERFORM MSPEAK.
           IF DONE-ENTRY = 3
               MOVE 136 TO SP-MSG
               PERFORM RSPEAK.
           PERFORM OUT-NEWLINE.
           PERFORM OUT-NEWLINE.
           PERFORM OUT-NEWLINE.
           MOVE "You scored " TO STR-BUF.
           MOVE 11 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM SCORE.
           MOVE SC-RES TO NUM-OUT DONE-I.
           PERFORM OUT-NUM.
           MOVE " out of a " TO STR-BUF.
           MOVE 10 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE "possible " TO STR-BUF.
           MOVE 9 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE MXSCOR TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " using " TO STR-BUF.
           MOVE 7 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE TURNS TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " turns." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           PERFORM VARYING SC-I FROM 1 BY 1 UNTIL SC-I > CLSSES
               IF CVAL(SC-I) NOT < DONE-I
                   GO TO DONE-CLASS
               END-IF
           END-PERFORM.
           MOVE "You just went off my scale!!!" TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO GAME-END.
       DONE-CLASS.
           MOVE "C" TO PT-KIND.
           MOVE SC-I TO PT-ID.
           PERFORM SPEAK THRU SPEAK-EXIT.
           IF SC-I = CLSSES - 1
               MOVE "To achieve the next higher rating" TO STR-BUF
               PERFORM OUT-TRIM
               MOVE " would be a neat trick!" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               PERFORM OUT-NEWLINE
               MOVE "Congratulations!!" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               GO TO GAME-END.
           COMPUTE K = CVAL(SC-I) + 1 - DONE-I.
           MOVE "To achieve the next higher rating, you need"
               TO STR-BUF.
           PERFORM OUT-TRIM.
           MOVE " " TO OC-C.
           PERFORM OUT-CHAR.
           MOVE K TO NUM-OUT.
           PERFORM OUT-NUM.
           MOVE " more point" TO STR-BUF.
           PERFORM OUT-TRIM.
           IF K = 1
               MOVE "." TO OC-C
               PERFORM OUT-CHAR
           ELSE
               MOVE "s." TO STR-BUF
               PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO GAME-END.
      * die(entry) (90)
       DIE.
           IF DIE-ENTRY NOT = 99
               MOVE 23 TO SP-MSG
               PERFORM RSPEAK
               MOVE LOC TO OLDLC2.
           IF CLOSNG NOT = 0
               MOVE 131 TO SP-MSG
               PERFORM RSPEAK
               ADD 1 TO NUMDIE
               MOVE 2 TO DONE-ENTRY
               GO TO GAME-DONE.
           COMPUTE YS-X = 81 + NUMDIE * 2.
           COMPUTE YS-Y = 82 + NUMDIE * 2.
           MOVE 54 TO YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO YEA.
           ADD 1 TO NUMDIE.
           IF NUMDIE = MAXDIE OR YEA = 0
               MOVE 2 TO DONE-ENTRY
               GO TO GAME-DONE.
           MOVE 0 TO PLACE(O-WATER) PLACE(O-OIL).
           MOVE O-LAMP TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1
               MOVE 0 TO PROP(O-LAMP).
           PERFORM VARYING DIE-I FROM 100 BY -1 UNTIL DIE-I < 1
               MOVE DIE-I TO TOT-OBJ
               PERFORM TOTING
               IF TOT-RES = 1
                   MOVE OLDLC2 TO K
                   IF DIE-I = O-LAMP
                       MOVE 1 TO K
                   END-IF
                   MOVE DIE-I TO DR-OBJ
                   MOVE K TO DR-WHERE
                   PERFORM DROP-OBJ
               END-IF
           END-PERFORM.
           MOVE 3 TO LOC.
           MOVE LOC TO OLDLOC.
       DIE-EXIT.
           EXIT.
      *===============================================================
      * io.c: speak() rspeak() mspeak() pspeak().  A text is a run of
      * F records from its directory entry's record number.
      *===============================================================
       RSPEAK.
           IF SP-MSG > 0 AND SP-MSG < 205
               MOVE "R" TO PT-KIND
               MOVE SP-MSG TO PT-ID
               PERFORM SPEAK THRU SPEAK-EXIT.
       MSPEAK.
           IF SP-MSG > 0 AND SP-MSG < 35
               MOVE "M" TO PT-KIND
               MOVE SP-MSG TO PT-ID
               PERFORM SPEAK THRU SPEAK-EXIT.
       PSPEAK.
           MOVE "P" TO PT-KIND.
           MOVE PS-OBJ TO PT-ID.
           MOVE PS-SKIP TO PT-SKIP.
           PERFORM SPEAK THRU SPEAK-EXIT.
      * PT-KIND L S R M C P, PT-ID (and PT-SKIP for P)
       SPEAK.
           MOVE 0 TO PT-RRN.
           IF PT-ID > 0
               IF PT-KIND = "L" AND PT-ID < 141
                   MOVE TD-L(PT-ID) TO PT-RRN
               END-IF
               IF PT-KIND = "S" AND PT-ID < 141
                   MOVE TD-S(PT-ID) TO PT-RRN
               END-IF
               IF PT-KIND = "R" AND PT-ID < 205
                   MOVE TD-R(PT-ID) TO PT-RRN
               END-IF
               IF PT-KIND = "M" AND PT-ID < 35
                   MOVE TD-M(PT-ID) TO PT-RRN
               END-IF
               IF PT-KIND = "C" AND PT-ID < 12
                   MOVE TD-C(PT-ID) TO PT-RRN
               END-IF
               IF PT-KIND = "P" AND PT-ID < 101
                   AND PT-SKIP > -2 AND PT-SKIP < 10
                   COMPUTE IX = PT-SKIP + 2
                   MOVE TD-P(PT-ID, IX) TO PT-RRN
               END-IF
           END-IF.
           IF PT-RRN = 0
               GO TO SPEAK-EXIT.
           IF BLKLIN NOT = 0
               PERFORM OUT-NEWLINE.
           MOVE "N" TO PT-DONE.
           PERFORM SPEAK-FRAGMENT UNTIL PT-DONE = "Y".
       SPEAK-EXIT.
           EXIT.
       SPEAK-FRAGMENT.
           MOVE PT-RRN TO RD-RRN.
           PERFORM READ-DB.
           IF REL-STATUS NOT = "00" OR REC-CH(1) NOT = "F"
               MOVE "Y" TO PT-DONE
           ELSE
               PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > RF-LEN
                   MOVE RF-CH(STR-I) TO OC-C
                   IF OC-C = "^"
                       PERFORM OUT-TAB
                   ELSE
                       PERFORM OUT-CHAR
                   END-IF
               END-PERFORM
               IF RF-FLAG NOT = "C"
                   PERFORM OUT-NEWLINE
               END-IF
               IF RF-FLAG = "Z"
                   MOVE "Y" TO PT-DONE
               END-IF
               ADD 1 TO PT-RRN.
       READ-DB.
           MOVE RD-RRN TO REL-KEY.
           READ DB-FILE
               INVALID KEY MOVE "23" TO REL-STATUS.
           MOVE DB-DATA TO REC.
      *---------------------------------------------------------------
      * output: printf() into OUT-LINE, a line at a time.  The host
      * build writes the lines to standard output as the reference
      * does; the 5250 build puts them on the transcript.
      *---------------------------------------------------------------
       OUT-CHAR.
           IF OUT-LEN < 300
               ADD 1 TO OUT-LEN
               MOVE OC-C TO OUT-CH(OUT-LEN).
      * a tab in a text: the host writes it; the screen expands it
       OUT-TAB.
HOST       MOVE TAB-CHAR TO OC-C.
HOST       PERFORM OUT-CHAR.
5250       MOVE " " TO OC-C.
5250       PERFORM OUT-CHAR.
5250       DIVIDE OUT-LEN BY 8 GIVING NQ REMAINDER NR.
5250       PERFORM UNTIL NR = 0
5250           PERFORM OUT-CHAR
5250           DIVIDE OUT-LEN BY 8 GIVING NQ REMAINDER NR
5250       END-PERFORM.
       OUT-STR.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > STR-LEN
               MOVE STR-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
      * STR-BUF without its trailing spaces
       OUT-TRIM.
           MOVE 80 TO STR-LEN.
           PERFORM UNTIL STR-LEN = 0 OR STR-CH(STR-LEN) NOT = " "
               SUBTRACT 1 FROM STR-LEN
           END-PERFORM.
           PERFORM OUT-STR.
       OUT-WD1.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > WD1-LEN
               MOVE WD1-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
       OUT-WD2.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > WD2-LEN
               MOVE WD2-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
       OUT-NUM.
           MOVE NUM-OUT TO NUM-EDIT.
           PERFORM VARYING NE-K FROM 1 BY 1 UNTIL NE-K > 10
               IF NUM-EDIT-CH(NE-K) NOT = " "
                   MOVE NUM-EDIT-CH(NE-K) TO OC-C
                   PERFORM OUT-CHAR
               END-IF
           END-PERFORM.
       OUT-NEWLINE.
HOST       PERFORM HOST-LINE.
5250       PERFORM SCREEN-ADD-LINE.
           MOVE 0 TO OUT-LEN.
HOST   HOST-LINE.
HOST       IF OUT-LEN = 0
HOST           DISPLAY " "
HOST       ELSE
HOST           DISPLAY OUT-LINE(1:OUT-LEN)
HOST       END-IF.
      *===============================================================
      * io.c: getin() yes() and getchar(); FLUSHLINE
      *===============================================================
       GETIN.
           MOVE "N" TO GI-RESTORED.
           MOVE SPACES TO WD1 WD2.
           MOVE 0 TO WD1-LEN WD2-LEN GI-NUMCH.
           MOVE 1 TO GI-FIRST.
       GETIN-LOOP.
           PERFORM GETCH THRU GETCH-EXIT.
           IF GI-RESTORED = "Y"
               GO TO GETIN-EXIT.
           IF GC-EOF = "Y"
               GO TO EOF-QUIT.
           IF GC-NL = "Y"
               GO TO GETIN-EXIT.
           PERFORM VARYING NE-K FROM 1 BY 1 UNTIL NE-K > 26
               IF GC = UPPER-CH(NE-K)
                   MOVE LOWER-CH(NE-K) TO GC
               END-IF
           END-PERFORM.
           IF GC = " "
               IF GI-FIRST = 1 AND WD1-LEN = 0
                   GO TO GETIN-LOOP
               END-IF
               IF GI-FIRST = 0 AND WD2-LEN = 0
                   GO TO GETIN-LOOP
               END-IF
               IF GI-FIRST = 1
                   MOVE 0 TO GI-FIRST GI-NUMCH
                   GO TO GETIN-LOOP
               END-IF
               PERFORM FLUSHLINE
               GO TO GETIN-EXIT.
           ADD 1 TO GI-NUMCH.
           IF GI-NUMCH NOT < 20
               MOVE "Give me a break!!" TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               MOVE SPACES TO WD1 WD2
               MOVE 0 TO WD1-LEN WD2-LEN
               PERFORM FLUSHLINE
               GO TO GETIN-EXIT.
           IF GI-FIRST = 1
               ADD 1 TO WD1-LEN
               MOVE GC TO WD1-CH(WD1-LEN)
           ELSE
               ADD 1 TO WD2-LEN
               MOVE GC TO WD2-CH(WD2-LEN).
           GO TO GETIN-LOOP.
       GETIN-EXIT.
           EXIT.
      * yes(x, y, z): YS-X YS-Y YS-Z; YS-RES 1 or 0
       YES.
           MOVE YS-X TO SP-MSG.
           PERFORM RSPEAK.
           PERFORM GETCH THRU GETCH-EXIT.
           IF GC-EOF = "Y"
               GO TO EOF-QUIT.
           MOVE "?" TO YS-CH.
           IF GC-NL = "N"
               MOVE GC TO YS-CH.
           IF YS-CH = "y"
               MOVE 1 TO YS-RES.
           IF YS-CH = "n"
               MOVE 0 TO YS-RES.
           PERFORM FLUSHLINE.
           IF YS-CH NOT = "y" AND YS-CH NOT = "n"
               MOVE "Please answer the question." TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               GO TO YES.
           IF YS-RES = 1
               MOVE YS-Y TO SP-MSG
           ELSE
               MOVE YS-Z TO SP-MSG.
           PERFORM RSPEAK.
       YES-EXIT.
           EXIT.
      * the rest of the line: FLUSHLINE
       FLUSHLINE.
           PERFORM GETCH THRU GETCH-EXIT.
           PERFORM GETCH THRU GETCH-EXIT
               UNTIL GC-NL = "Y" OR GC-EOF = "Y".
      * getchar(): GC, or GC-NL at the end of a line, GC-EOF at the end
      * of the input.  On the 5250 GI-RESTORED says the player has
      * restored a game instead of typing a line.
       GETCH.
           MOVE "N" TO GC-NL GC-EOF.
           IF IN-HAVE = "N"
               PERFORM READ-LINE THRU READ-LINE-EXIT
               IF IN-EOF = "Y"
                   MOVE "Y" TO GC-EOF
               END-IF
               IF GI-RESTORED = "Y" OR IN-EOF = "Y"
                   GO TO GETCH-EXIT
               END-IF
               MOVE "Y" TO IN-HAVE
               MOVE 1 TO IN-POS.
           IF IN-POS > IN-LEN
               MOVE "Y" TO GC-NL
               MOVE "N" TO IN-HAVE
           ELSE
               MOVE IN-CH(IN-POS) TO GC
               ADD 1 TO IN-POS.
       GETCH-EXIT.
           EXIT.
       EOF-QUIT.
           MOVE "user closed input stream, quitting..." TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO GAME-END.
      *===============================================================
      * reading a line: standard input on the host, the screen on the
      * AS/400.  Blank lines are not sent from the screen; the
      * function keys act without taking a turn.
      *===============================================================
       READ-LINE.
           MOVE "N" TO IN-EOF.
           MOVE SPACES TO IN-LINE FKEY SCR-CMD.
HOST       IF HOST-MARK NOT = SPACES
HOST           DISPLAY "@@PROMPT@@".
HOST       ACCEPT IN-LINE
HOST           ON EXCEPTION MOVE "Y" TO IN-EOF
HOST       END-ACCEPT.
HOST       IF IN-EOF = "Y"
HOST           GO TO READ-LINE-EXIT.
HOST       IF HOST-MARK NOT = SPACES AND IN-CH(1) = "\"
HOST           PERFORM HOST-FKEY.
5250       IF OUT-LEN > 0
5250           PERFORM OUT-NEWLINE.
5250       MOVE KEYS-MAIN TO SCR-KEYS.
5250       IF GI-MAIN NOT = "Y"
5250           MOVE KEYS-ASK TO SCR-KEYS.
5250       PERFORM SCREEN-SHOW.
5250       IF FKEY = "03"
5250           MOVE "Y" TO QUIT-QUIET
5250           GO TO GAME-END.
5250       MOVE SCR-CMD TO IN-LINE.
           IF FKEY NOT = SPACES
               PERFORM DO-FKEY THRU DO-FKEY-EXIT
               IF GI-RESTORED = "Y"
                   GO TO READ-LINE-EXIT
               END-IF
               GO TO READ-LINE.
5250       INSPECT IN-LINE REPLACING
5250           ALL "A" BY "a" ALL "B" BY "b" ALL "C" BY "c"
5250           ALL "D" BY "d" ALL "E" BY "e" ALL "F" BY "f"
5250           ALL "G" BY "g" ALL "H" BY "h" ALL "I" BY "i"
5250           ALL "J" BY "j" ALL "K" BY "k" ALL "L" BY "l"
5250           ALL "M" BY "m" ALL "N" BY "n" ALL "O" BY "o"
5250           ALL "P" BY "p" ALL "Q" BY "q" ALL "R" BY "r"
5250           ALL "S" BY "s" ALL "T" BY "t" ALL "U" BY "u"
5250           ALL "V" BY "v" ALL "W" BY "w" ALL "X" BY "x"
5250           ALL "Y" BY "y" ALL "Z" BY "z".
5250       IF IN-LINE = SPACES
5250           GO TO READ-LINE.
5250       MOVE SPACES TO PIECE.
5250       MOVE "> " TO PIECE.
5250       PERFORM VARYING SC-J FROM 1 BY 1 UNTIL SC-J > 74
5250           COMPUTE SC-M = SC-J + 2
5250           MOVE IN-CH(SC-J) TO PIECE-CH(SC-M)
5250       END-PERFORM.
5250       PERFORM SCREEN-PUSH.
5250       MOVE 0 TO SCR-NEW.
           MOVE 80 TO IN-LEN.
           PERFORM UNTIL IN-LEN = 0 OR IN-CH(IN-LEN) NOT = " "
               SUBTRACT 1 FROM IN-LEN
           END-PERFORM.
       READ-LINE-EXIT.
           EXIT.
HOST  * test harness lines \F5 \F6 \F10 name \F11 name stand for the
HOST  * 5250 function keys (only when ADV_MARK is set)
HOST   HOST-FKEY.
HOST       IF IN-CH(2) = "F" AND IN-CH(3) = "5"
HOST           MOVE "05" TO FKEY.
HOST       IF IN-CH(2) = "F" AND IN-CH(3) = "6"
HOST           MOVE "06" TO FKEY.
HOST       IF IN-CH(2) = "F" AND IN-CH(3) = "1" AND IN-CH(4) = "0"
HOST           MOVE "10" TO FKEY.
HOST       IF IN-CH(2) = "F" AND IN-CH(3) = "1" AND IN-CH(4) = "1"
HOST           MOVE "11" TO FKEY.
HOST       MOVE SPACES TO SCR-CMD.
HOST       IF IN-CH(5) = " "
HOST           MOVE IN-LINE(6:20) TO SCR-CMD
HOST       ELSE
HOST           MOVE IN-LINE(5:20) TO SCR-CMD
HOST       END-IF.
      * a function key: FKEY, with SCR-CMD the command line's text
       DO-FKEY.
           IF FKEY = "05"
               PERFORM SHOW-LOOK
               GO TO DO-FKEY-EXIT.
           IF FKEY = "06"
               PERFORM SHOW-INVENT
               GO TO DO-FKEY-EXIT.
           IF FKEY NOT = "10" AND FKEY NOT = "11"
               GO TO DO-FKEY-EXIT.
           IF GI-MAIN NOT = "Y"
               MOVE "Please answer the question first." TO SCR-NOTE
               PERFORM SHOW-NOTE
               GO TO DO-FKEY-EXIT.
           PERFORM NAME-FROM-CMD.
           IF SAVE-NAME = SPACES
               PERFORM LIST-SAVES THRU LIST-SAVES-EXIT
               MOVE SN-LIST TO SCR-NOTE
               PERFORM SHOW-NOTE
               GO TO DO-FKEY-EXIT.
           IF FKEY = "10"
               PERFORM DO-SAVE THRU DO-SAVE-EXIT
               IF SN-OK = "Y"
                   MOVE "Game saved as " TO STR-BUF
               ELSE
                   MOVE "Could not save " TO STR-BUF
               END-IF
               PERFORM NOTE-NAME
               GO TO DO-FKEY-EXIT.
           PERFORM DO-RESTORE THRU DO-RESTORE-EXIT.
           IF SN-FOUND = "Y"
               PERFORM LOAD-STATE
               MOVE "Y" TO GI-RESTORED
               MOVE "Restored " TO STR-BUF
5250           MOVE SPACES TO PIECE
5250           MOVE "-- restored saved game --" TO PIECE
5250           PERFORM SCREEN-PUSH
           ELSE
               MOVE "No saved game named " TO STR-BUF
               IF SN-BAD = "Y"
                   MOVE "Damaged or old saved game " TO STR-BUF
               END-IF
           END-IF.
           PERFORM NOTE-NAME.
       DO-FKEY-EXIT.
           EXIT.
      * STR-BUF, then the name in quotes, into the note line
       NOTE-NAME.
           MOVE SPACES TO SCR-NOTE.
           STRING STR-BUF DELIMITED BY "  "
               " " DELIMITED BY SIZE
               QUOTE DELIMITED BY SIZE
               SAVE-NAME DELIMITED BY "  "
               QUOTE DELIMITED BY SIZE
               "." DELIMITED BY SIZE
               INTO SCR-NOTE.
           PERFORM SHOW-NOTE.
       SHOW-NOTE.
5250       EXIT.
HOST       IF HOST-MARK NOT = SPACES
HOST           DISPLAY "@@NOTE " SCR-NOTE.
HOST       MOVE SPACES TO SCR-NOTE.
      * the name typed on the command line, without leading spaces
       NAME-FROM-CMD.
           MOVE SPACES TO SAVE-NAME.
           MOVE 0 TO SAVE-NAME-LEN.
           MOVE SCR-CMD TO IN-LINE.
5250       INSPECT IN-LINE REPLACING
5250           ALL "A" BY "a" ALL "B" BY "b" ALL "C" BY "c"
5250           ALL "D" BY "d" ALL "E" BY "e" ALL "F" BY "f"
5250           ALL "G" BY "g" ALL "H" BY "h" ALL "I" BY "i"
5250           ALL "J" BY "j" ALL "K" BY "k" ALL "L" BY "l"
5250           ALL "M" BY "m" ALL "N" BY "n" ALL "O" BY "o"
5250           ALL "P" BY "p" ALL "Q" BY "q" ALL "R" BY "r"
5250           ALL "S" BY "s" ALL "T" BY "t" ALL "U" BY "u"
5250           ALL "V" BY "v" ALL "W" BY "w" ALL "X" BY "x"
5250           ALL "Y" BY "y" ALL "Z" BY "z".
           MOVE 1 TO SC-J.
           PERFORM UNTIL SC-J > 74 OR IN-CH(SC-J) NOT = " "
               ADD 1 TO SC-J
           END-PERFORM.
           PERFORM UNTIL SC-J > 74 OR SAVE-NAME-LEN = 20
               ADD 1 TO SAVE-NAME-LEN
               MOVE IN-CH(SC-J) TO SAVE-NAME-CH(SAVE-NAME-LEN)
               ADD 1 TO SC-J
           END-PERFORM.
           MOVE SPACES TO IN-LINE.
      *---------------------------------------------------------------
      * F5 and F6: the room and the inventory again, without a turn
      * and without changing anything (what the LOOK description and
      * the INVENTORY verb would show)
      *---------------------------------------------------------------
       SHOW-LOOK.
           MOVE BLKLIN TO SL-BLK.
           MOVE 1 TO BLKLIN.
           MOVE "L" TO PT-KIND.
           MOVE LOC TO PT-ID.
           MOVE LOC TO FC-LOC.
           PERFORM FORCED.
           PERFORM DARK.
           IF FC-RES = 0 AND DK-RES = 1
               MOVE "R" TO PT-KIND
               MOVE 16 TO PT-ID.
           MOVE 0 TO PT-SKIP.
           PERFORM SPEAK THRU SPEAK-EXIT.
           IF DK-RES = 0
               MOVE ATLOC(LOC) TO SL-I
               PERFORM UNTIL SL-I = 0
                   MOVE SL-I TO SL-OBJ
                   IF SL-OBJ > 100
                       SUBTRACT 100 FROM SL-OBJ
                   END-IF
                   MOVE "Y" TO CH-GO
                   MOVE O-NUGGET TO TOT-OBJ
                   PERFORM TOTING
                   IF SL-OBJ = O-STEPS AND TOT-RES = 1
                       MOVE "N" TO CH-GO
                   END-IF
                   MOVE PROP(SL-OBJ) TO SL-LL
                   IF SL-LL < 0
                       MOVE 0 TO SL-LL
                       IF SL-OBJ = O-RUG OR SL-OBJ = O-CHAIN
                           MOVE 1 TO SL-LL
                       END-IF
                       IF CLOSED NOT = 0
                           MOVE "N" TO CH-GO
                       END-IF
                   END-IF
                   IF SL-OBJ = O-STEPS AND LOC = FIXED-AT(O-STEPS)
                       MOVE 1 TO SL-LL
                   END-IF
                   IF CH-GO = "Y"
                       MOVE SL-OBJ TO PS-OBJ
                       MOVE SL-LL TO PS-SKIP
                       PERFORM PSPEAK
                   END-IF
                   MOVE LINKS(SL-I) TO SL-I
               END-PERFORM
           END-IF.
           MOVE SL-BLK TO BLKLIN.
       SHOW-INVENT.
           MOVE BLKLIN TO SL-BLK.
           MOVE 1 TO BLKLIN.
           MOVE 98 TO SL-SPK.
           PERFORM VARYING SL-I FROM 1 BY 1 UNTIL SL-I > 100
               MOVE SL-I TO TOT-OBJ
               PERFORM TOTING
               IF SL-I NOT = O-BEAR AND TOT-RES = 1
                   IF SL-SPK = 98
                       MOVE 99 TO SP-MSG
                       PERFORM RSPEAK
                   END-IF
                   MOVE 0 TO BLKLIN
                   MOVE SL-I TO PS-OBJ
                   MOVE -1 TO PS-SKIP
                   PERFORM PSPEAK
                   MOVE 1 TO BLKLIN
                   MOVE 0 TO SL-SPK
               END-IF
           END-PERFORM.
           MOVE O-BEAR TO TOT-OBJ.
           PERFORM TOTING.
           IF TOT-RES = 1
               MOVE 141 TO SL-SPK.
           MOVE SL-SPK TO SP-MSG.
           PERFORM RSPEAK.
           MOVE SL-BLK TO BLKLIN.
      *===============================================================
      * wizard.c: ciao() - SUSPEND saves the game and ends the run
      *===============================================================
       CIAO.
           MOVE "What would you like to call the saved version?"
               TO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           MOVE SPACES TO SAVE-NAME.
           MOVE 0 TO SAVE-NAME-LEN CI-N.
           MOVE "N" TO CH-GO.
           PERFORM UNTIL CH-GO = "Y"
               PERFORM GETCH THRU GETCH-EXIT
               IF GC-NL = "Y" OR GC-EOF = "Y"
                   MOVE "Y" TO CH-GO
               ELSE
                   ADD 1 TO CI-N
                   IF SAVE-NAME-LEN < 20
                       ADD 1 TO SAVE-NAME-LEN
                       MOVE GC TO SAVE-NAME-CH(SAVE-NAME-LEN)
                   END-IF
                   IF CI-N NOT < 79
                       MOVE "Y" TO CH-GO
                   END-IF
               END-IF
           END-PERFORM.
           MOVE "N" TO SN-OK.
           IF SAVE-NAME NOT = SPACES AND CI-N < 21
               PERFORM DO-SAVE THRU DO-SAVE-EXIT.
           IF SN-OK NOT = "Y"
               MOVE SPACES TO SCR-NOTE
               STRING "Hmm.  The name " DELIMITED BY SIZE
                   QUOTE DELIMITED BY SIZE
                   SAVE-NAME DELIMITED BY "  "
                   QUOTE DELIMITED BY SIZE
                   " appears to be magically blocked."
                       DELIMITED BY SIZE
                   INTO SCR-NOTE
HOST           DISPLAY SCR-NOTE UPON SYSERR
5250           MOVE SCR-NOTE TO STR-BUF
5250           PERFORM OUT-TRIM
5250           IF SAVE-STATUS NOT = "00"
5250               MOVE "  (ASAVE file status " TO STR-BUF
5250               MOVE 21 TO STR-LEN
5250               PERFORM OUT-STR
5250               MOVE SAVE-STATUS TO STR-BUF
5250               MOVE 2 TO STR-LEN
5250               PERFORM OUT-STR
5250               MOVE ")" TO OC-C
5250               PERFORM OUT-CHAR
5250           END-IF
5250           PERFORM OUT-NEWLINE
               GO TO CIAO-EXIT.
           MOVE "To resume, say " TO STR-BUF.
           MOVE 15 TO STR-LEN.
           PERFORM OUT-STR.
           MOVE QUOTE TO OC-C.
           PERFORM OUT-CHAR.
HOST       MOVE "adventure " TO STR-BUF.
HOST       MOVE 10 TO STR-LEN.
5250       MOVE "ADVENTURE GAME('" TO STR-BUF.
5250       MOVE 16 TO STR-LEN.
           PERFORM OUT-STR.
           PERFORM VARYING STR-I FROM 1 BY 1 UNTIL STR-I > SAVE-NAME-LEN
               MOVE SAVE-NAME-CH(STR-I) TO OC-C
               PERFORM OUT-CHAR
           END-PERFORM.
5250       MOVE "')" TO STR-BUF.
5250       MOVE 2 TO STR-LEN.
5250       PERFORM OUT-STR.
           MOVE QUOTE TO OC-C.
           PERFORM OUT-CHAR.
           MOVE "." TO OC-C.
           PERFORM OUT-CHAR.
           PERFORM OUT-NEWLINE.
           MOVE SPACES TO STR-BUF.
           STRING QUOTE "With these rooms I might now have been "
               "familiarly acquainted." QUOTE DELIMITED BY SIZE
               INTO STR-BUF.
           PERFORM OUT-TRIM.
           PERFORM OUT-NEWLINE.
           GO TO GAME-END.
       CIAO-EXIT.
           EXIT.
      *===============================================================
      * saved games.  The ASAVE file (a member per player) holds any
      * number of saved games one after another: a header record, the
      * state as signed values seven to a record, and a trailer with
      * the count and a checksum.  Saving appends; restoring takes the
      * last intact copy under the name.
      *===============================================================
       DO-SAVE.
           MOVE "N" TO SN-OK.
           PERFORM SNAP-STATE.
           PERFORM READ-CLOCK.
           OPEN EXTEND SAVE-FILE.
HOST       IF SAVE-STATUS NOT = "00"
HOST           OPEN OUTPUT SAVE-FILE
HOST       END-IF.
           IF SAVE-STATUS NOT = "00"
               GO TO DO-SAVE-EXIT.
           MOVE SPACES TO SV-REC.
           MOVE "H" TO SV-TYPE.
           MOVE SV-MAGIC TO SH-MAGIC.
           MOVE SV-VERSION TO SH-VERSION.
           MOVE SAVE-NAME TO SH-NAME.
           MOVE WHEN-TEXT TO SH-WHEN.
           MOVE SNAP-COUNT TO SH-COUNT.
           MOVE DB-VERSION TO SH-DBVER.
           PERFORM WRITE-SAVE.
           MOVE 0 TO SN-SUM SN-SEQ.
           PERFORM VARYING SN-I FROM 1 BY 7 UNTIL SN-I > SNAP-COUNT
               MOVE SPACES TO SV-REC
               MOVE "S" TO SV-TYPE
               ADD 1 TO SN-SEQ
               MOVE SN-SEQ TO SS-SEQ
               PERFORM VARYING SN-J FROM 1 BY 1 UNTIL SN-J > 7
                   COMPUTE SN-K = SN-I + SN-J - 1
                   MOVE "+" TO SS-SIGN(SN-J)
                   MOVE 0 TO SS-VALUE(SN-J)
                   IF SN-K NOT > SNAP-COUNT
                       MOVE SNA(SN-K) TO SS-VALUE(SN-J)
                       IF SNA(SN-K) < 0
                           MOVE "-" TO SS-SIGN(SN-J)
                       END-IF
                       PERFORM SUM-ONE
                   END-IF
               END-PERFORM
               PERFORM WRITE-SAVE
           END-PERFORM.
           MOVE SPACES TO SV-REC.
           MOVE "E" TO SV-TYPE.
           MOVE SAVE-NAME TO SE-NAME.
           MOVE SNAP-COUNT TO SE-COUNT.
           MOVE SN-SUM TO SE-SUM.
           PERFORM WRITE-SAVE.
           CLOSE SAVE-FILE.
           IF SAVE-STATUS = "00"
               MOVE "Y" TO SN-OK.
       DO-SAVE-EXIT.
           EXIT.
       WRITE-SAVE.
           MOVE "000000000000" TO SR-PREFIX.
           MOVE SV-REC TO SR-DATA.
           WRITE SAVE-RECORD.
      * the checksum: value SS-VALUE(SN-J), sign SS-SIGN(SN-J), at
      * position SN-K
       SUM-ONE.
           COMPUTE SN-W = SN-SUM + (SS-VALUE(SN-J) * 31 + SN-K) * SN-K.
           IF SS-SIGN(SN-J) = "-"
               ADD 17 TO SN-W.
           DIVIDE SN-W BY 1000000000000000 GIVING NQ
               REMAINDER SN-SUM.
       DO-RESTORE.
           MOVE "N" TO SN-FOUND SN-BAD SN-EOF.
           OPEN INPUT SAVE-FILE.
           IF SAVE-STATUS NOT = "00"
               GO TO DO-RESTORE-EXIT.
           PERFORM READ-SAVE.
           PERFORM UNTIL SN-EOF = "Y"
               IF SV-TYPE = "H" AND SH-MAGIC = SV-MAGIC
                   AND SH-NAME = SAVE-NAME
                   PERFORM RESTORE-BLOCK
               ELSE
                   PERFORM READ-SAVE
               END-IF
           END-PERFORM.
           CLOSE SAVE-FILE.
       DO-RESTORE-EXIT.
           EXIT.
      * one saved copy into SNAP-B; an intact one goes to SNAP-A
       RESTORE-BLOCK.
           MOVE SH-WHEN TO SN-WHEN-B.
           MOVE "Y" TO SN-OK.
           IF SH-VERSION NOT = SV-VERSION OR SH-DBVER NOT = DB-VERSION
               OR SH-COUNT NOT = SNAP-COUNT
               MOVE "N" TO SN-OK.
           MOVE 0 TO SN-SEQ SN-SUM.
           PERFORM READ-SAVE.
           PERFORM UNTIL SN-EOF = "Y" OR SV-TYPE NOT = "S"
               ADD 1 TO SN-SEQ
               IF SS-SEQ NOT = SN-SEQ
                   MOVE "N" TO SN-OK
               END-IF
               PERFORM VARYING SN-J FROM 1 BY 1 UNTIL SN-J > 7
                   COMPUTE SN-K = (SN-SEQ - 1) * 7 + SN-J
                   IF SN-K NOT > SNAP-COUNT
                       MOVE SS-VALUE(SN-J) TO SNB(SN-K)
                       IF SS-SIGN(SN-J) = "-"
                           COMPUTE SNB(SN-K) = 0 - SNB(SN-K)
                       END-IF
                       PERFORM SUM-ONE
                   END-IF
               END-PERFORM
               PERFORM READ-SAVE
           END-PERFORM.
           IF SN-EOF = "N" AND SV-TYPE = "E"
               IF SN-OK = "Y" AND SE-NAME = SAVE-NAME
                   AND SE-COUNT = SNAP-COUNT AND SE-SUM = SN-SUM
                   AND SN-SEQ * 7 NOT < SNAP-COUNT
                   MOVE SNAP-B TO SNAP-A
                   MOVE "Y" TO SN-FOUND
                   MOVE SN-WHEN-B TO SN-WHEN
               ELSE
                   MOVE "Y" TO SN-BAD
               END-IF
               PERFORM READ-SAVE
           ELSE
               MOVE "Y" TO SN-BAD.
       READ-SAVE.
           MOVE SPACES TO SV-REC.
           READ SAVE-FILE
               AT END MOVE "Y" TO SN-EOF.
           IF SAVE-STATUS NOT = "00"
               MOVE "Y" TO SN-EOF.
           IF SN-EOF = "N"
               MOVE SR-DATA TO SV-REC.
      * the names of the saved games, into SN-LIST
       LIST-SAVES.
           MOVE 0 TO SN-NCOUNT.
           MOVE "N" TO SN-EOF.
           OPEN INPUT SAVE-FILE.
           IF SAVE-STATUS = "00"
               PERFORM READ-SAVE
               PERFORM UNTIL SN-EOF = "Y"
                   IF SV-TYPE = "H" AND SH-MAGIC = SV-MAGIC
                       PERFORM LIST-ONE
                   END-IF
                   PERFORM READ-SAVE
               END-PERFORM
               CLOSE SAVE-FILE.
           MOVE SPACES TO SN-LIST.
           IF SN-NCOUNT = 0
               MOVE "You have no saved games.  Type a name, then F10."
                   TO SN-LIST
               GO TO LIST-SAVES-EXIT.
           MOVE "Saved:" TO SN-LIST.
           MOVE 6 TO SN-LIST-LEN.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > SN-NCOUNT
               MOVE SN-NAME(SN-I) TO SAVE-NAME
               IF SN-I > 1 AND SN-LIST-LEN < 76
                   ADD 1 TO SN-LIST-LEN
                   MOVE "," TO SN-LIST-CH(SN-LIST-LEN)
               END-IF
               ADD 1 TO SN-LIST-LEN
               MOVE 20 TO SN-K
               PERFORM UNTIL SN-K = 0 OR SAVE-NAME-CH(SN-K) NOT = " "
                   SUBTRACT 1 FROM SN-K
               END-PERFORM
               PERFORM VARYING SN-J FROM 1 BY 1 UNTIL SN-J > SN-K
                   IF SN-LIST-LEN < 76
                       ADD 1 TO SN-LIST-LEN
                       MOVE SAVE-NAME-CH(SN-J)
                           TO SN-LIST-CH(SN-LIST-LEN)
                   END-IF
               END-PERFORM
           END-PERFORM.
           MOVE SPACES TO SAVE-NAME.
       LIST-SAVES-EXIT.
           EXIT.
       LIST-ONE.
           MOVE "N" TO CH-GO.
           PERFORM VARYING SN-J FROM 1 BY 1 UNTIL SN-J > SN-NCOUNT
               IF SN-NAME(SN-J) = SH-NAME
                   MOVE "Y" TO CH-GO
               END-IF
           END-PERFORM.
           IF CH-GO = "N" AND SN-NCOUNT < 30
               ADD 1 TO SN-NCOUNT
               MOVE SH-NAME TO SN-NAME(SN-NCOUNT).
      *---------------------------------------------------------------
      * the state in SNA, in this order: the scalars, RANDX in two
      * halves, place prop fixed links atloc abb dseen dloc odloc tk
      * hinted hintlc
      *---------------------------------------------------------------
       SNAP-STATE.
           MOVE 0 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > G-SCALARS
               ADD 1 TO SN-K
               MOVE G-SCALAR(SN-I) TO SNA(SN-K)
           END-PERFORM.
           DIVIDE RANDX BY 65536 GIVING NQ REMAINDER NR.
           MOVE NQ TO SNA(52).
           MOVE NR TO SNA(53).
           MOVE 53 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 100
               COMPUTE SN-J = SN-K + SN-I
               MOVE PLACE(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 100 + SN-I
               MOVE PROP(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 200 + SN-I
               MOVE FIXED-AT(SN-I) TO SNA(SN-J)
           END-PERFORM.
           MOVE 353 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 200
               COMPUTE SN-J = SN-K + SN-I
               MOVE LINKS(SN-I) TO SNA(SN-J)
           END-PERFORM.
           MOVE 553 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 140
               COMPUTE SN-J = SN-K + SN-I
               MOVE ATLOC(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 140 + SN-I
               MOVE ABB(SN-I) TO SNA(SN-J)
           END-PERFORM.
           MOVE 833 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 6
               COMPUTE SN-J = SN-K + SN-I
               MOVE DSEEN(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 6 + SN-I
               MOVE DLOC(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 12 + SN-I
               MOVE ODLOC(SN-I) TO SNA(SN-J)
           END-PERFORM.
           MOVE 851 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 20
               COMPUTE SN-J = SN-K + SN-I
               MOVE TK(SN-I) TO SNA(SN-J)
           END-PERFORM.
           MOVE 871 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 19
               COMPUTE SN-J = SN-K + SN-I
               MOVE HINTED(SN-I) TO SNA(SN-J)
               COMPUTE SN-J = SN-K + 19 + SN-I
               MOVE HINTLC(SN-I) TO SNA(SN-J)
           END-PERFORM.
      * the restored state from SNAP-A; then as the reference's
      * Start() leaves a restored game
       LOAD-STATE.
           MOVE 0 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > G-SCALARS
               ADD 1 TO SN-K
               MOVE SNA(SN-K) TO G-SCALAR(SN-I)
           END-PERFORM.
           COMPUTE RANDX = SNA(52) * 65536 + SNA(53).
           MOVE 53 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 100
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO PLACE(SN-I)
               COMPUTE SN-J = SN-K + 100 + SN-I
               MOVE SNA(SN-J) TO PROP(SN-I)
               COMPUTE SN-J = SN-K + 200 + SN-I
               MOVE SNA(SN-J) TO FIXED-AT(SN-I)
           END-PERFORM.
           MOVE 353 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 200
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO LINKS(SN-I)
           END-PERFORM.
           MOVE 553 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 140
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO ATLOC(SN-I)
               COMPUTE SN-J = SN-K + 140 + SN-I
               MOVE SNA(SN-J) TO ABB(SN-I)
           END-PERFORM.
           MOVE 833 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 6
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO DSEEN(SN-I)
               COMPUTE SN-J = SN-K + 6 + SN-I
               MOVE SNA(SN-J) TO DLOC(SN-I)
               COMPUTE SN-J = SN-K + 12 + SN-I
               MOVE SNA(SN-J) TO ODLOC(SN-I)
           END-PERFORM.
           MOVE 851 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 20
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO TK(SN-I)
           END-PERFORM.
           MOVE 871 TO SN-K.
           PERFORM VARYING SN-I FROM 1 BY 1 UNTIL SN-I > 19
               COMPUTE SN-J = SN-K + SN-I
               MOVE SNA(SN-J) TO HINTED(SN-I)
               COMPUTE SN-J = SN-K + 19 + SN-I
               MOVE SNA(SN-J) TO HINTLC(SN-I)
           END-PERFORM.
           MOVE -1 TO SAVED.
           MOVE 0 TO DEMO YEA.
       READ-CLOCK.
           ACCEPT TODAY FROM DATE.
           ACCEPT NOW-TIME FROM TIME.
           MOVE 20 TO WT-CC.
           IF TD-YY > 69
               MOVE 19 TO WT-CC.
           MOVE TD-YY TO WT-YY.
           MOVE TD-MM TO WT-MM.
           MOVE TD-DD TO WT-DD.
           MOVE NT-HH TO WT-HH.
           MOVE NT-MI TO WT-MI.
           MOVE NT-SS TO WT-SS.
      *===============================================================
      * init.c: init() - the database's tables and initial state
      *===============================================================
       INIT.
           MOVE "N" TO GAME-OVER QUIT-QUIET IN-HAVE IN-EOF DB-OPEN.
           MOVE "N" TO GI-RESTORED GI-MAIN SN-BAD.
           MOVE 0 TO OUT-LEN SCR-NEW.
           MOVE SPACES TO SCR-TABLE SCR-NOTE SCR-CMD FKEY.
           MOVE TITLE-TEXT TO SCR-TITLE.
5250       OPEN I-O SCREEN-FILE.
5250       IF SCREEN-STATUS NOT = "00"
5250           DISPLAY "ADVENT: display file open error " SCREEN-STATUS
5250           STOP RUN.
5250       MOVE PARM-GAME TO START-GAME.
5250       MOVE PARM-SEED TO SEED-TEXT.
HOST       ACCEPT START-GAME FROM ENVIRONMENT "ADV_GAME".
HOST       ACCEPT SEED-TEXT FROM ENVIRONMENT "ADV_SEED".
HOST       ACCEPT HOST-MARK FROM ENVIRONMENT "ADV_MARK".
      * the game state starts at zero
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > G-SCALARS
               MOVE 0 TO G-SCALAR(I)
           END-PERFORM.
           MOVE 0 TO RANDX.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 100
               MOVE 0 TO PLACE(I) PROP(I) FIXED-AT(I) PLAC(I) FIXD(I)
               MOVE 0 TO PTXT(I)
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 11
                   MOVE 0 TO TD-P(I, J)
               END-PERFORM
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 200
               MOVE 0 TO LINKS(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 140
               MOVE 0 TO ATLOC(I) CONDB(I) ABB(I) STXT(I) TRV-FIRST(I)
               MOVE 0 TO TD-L(I) TD-S(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 204
               MOVE 0 TO TD-R(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 34
               MOVE 0 TO ACTSPK(I) TD-M(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 11
               MOVE 0 TO CVAL(I) TD-C(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE 0 TO DSEEN(I) DLOC(I) ODLOC(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 20
               MOVE 0 TO TK(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 99
               MOVE 0 TO HINTS(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 19
               MOVE 0 TO HINTED(I) HINTLC(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 15
               MOVE 0 TO SETBIT(I)
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 512
               MOVE 0 TO VOC-VAL(I)
               MOVE SPACES TO VOC-WORD(I)
           END-PERFORM.
           MOVE 0 TO ATLOC-0 CONDB-0 ABB-0 LINKS-0 TK-0 HINTS-0
               HINTED-0 HINTLC-0 SETBIT-0 TRV-COUNT TKK.
           MOVE 1 TO BLKLIN.
      * the database
           OPEN INPUT DB-FILE.
           IF REL-STATUS NOT = "00"
               MOVE "Can't open the CAVEDB file." TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               GO TO GAME-END.
           MOVE "Y" TO DB-OPEN.
           MOVE 1 TO RD-RRN.
           PERFORM READ-DB.
           IF REL-STATUS NOT = "00" OR REC NOT = DB-HEADER
               MOVE "The CAVEDB file is not an ADV400DB01 database."
                   TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               GO TO GAME-END.
           MOVE 0 TO LL.
           MOVE "N" TO CH-GO.
           PERFORM UNTIL CH-GO = "Y"
               ADD 1 TO RD-RRN
               PERFORM READ-DB
               IF REL-STATUS NOT = "00" OR REC-CH(1) = "E"
                   MOVE "Y" TO CH-GO
               ELSE
                   PERFORM LOAD-RECORD
               END-IF
           END-PERFORM.
           IF REL-STATUS NOT = "00"
               MOVE "The CAVEDB file is incomplete." TO STR-BUF
               PERFORM OUT-TRIM
               PERFORM OUT-NEWLINE
               GO TO GAME-END.
      * the seed for rand(): the SEED parameter, else the clock
           MOVE "N" TO SEED-SET.
           MOVE 0 TO SEED-VALUE.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 10
               IF SEED-CH(I) NOT < "0" AND SEED-CH(I) NOT > "9"
                   MOVE "Y" TO SEED-SET
                   MOVE SEED-CH(I) TO SEED-DIGIT
                   COMPUTE SEED-VALUE = SEED-VALUE * 10 + SEED-DIGIT
               END-IF
           END-PERFORM.
       INIT-EXIT.
           EXIT.
       LOAD-RECORD.
           IF REC-CH(1) = "K"
               PERFORM LOAD-K.
           IF REC-CH(1) = "A"
               PERFORM LOAD-A.
           IF REC-CH(1) = "T"
               ADD 1 TO TRV-COUNT
               MOVE RT-COND TO TRV-COND(TRV-COUNT)
               MOVE RT-TLOC TO TRV-TLOC(TRV-COUNT)
               MOVE RT-TVERB TO TRV-TVERB(TRV-COUNT)
               MOVE 0 TO TRV-NEXT(TRV-COUNT)
               IF RT-LOC = LL
                   COMPUTE IX = TRV-COUNT - 1
                   MOVE TRV-COUNT TO TRV-NEXT(IX)
               ELSE
                   MOVE TRV-COUNT TO TRV-FIRST(RT-LOC)
                   MOVE RT-LOC TO LL
               END-IF.
           IF REC-CH(1) = "V"
               COMPUTE IX = RV-SLOT + 1
               MOVE RV-VALUE TO VOC-VAL(IX)
               MOVE RV-WORD TO VOC-WORD(IX).
           IF REC-CH(1) = "D"
               PERFORM LOAD-D.
       LOAD-K.
           MOVE RK-VALUE TO NQ.
           IF RK-SIGN = "-"
               COMPUTE NQ = 0 - NQ.
           IF RK-NAME = "clsses" MOVE NQ TO CLSSES.
           IF RK-NAME = "hntmax" MOVE NQ TO HNTMAX.
           IF RK-NAME = "maxtrs" MOVE NQ TO MAXTRS.
           IF RK-NAME = "tally" MOVE NQ TO TALLY-N.
           IF RK-NAME = "tally2" MOVE NQ TO TALLY2.
           IF RK-NAME = "maxdie" MOVE NQ TO MAXDIE.
           IF RK-NAME = "chloc" MOVE NQ TO CHLOC.
           IF RK-NAME = "chloc2" MOVE NQ TO CHLOC2.
           IF RK-NAME = "dflag" MOVE NQ TO DFLAG.
           IF RK-NAME = "daltlc" MOVE NQ TO DALTLC.
           IF RK-NAME = "abbnum" MOVE NQ TO ABBNUM.
           IF RK-NAME = "clock1" MOVE NQ TO CLOCK1.
           IF RK-NAME = "clock2" MOVE NQ TO CLOCK2.
           IF RK-NAME = "latncy" MOVE NQ TO LATNCY.
       LOAD-A.
           MOVE RA-VALUE TO NQ.
           IF RA-SIGN = "-"
               COMPUTE NQ = 0 - NQ.
           MOVE RA-INDEX TO IX.
           IF IX = 0
               IF RA-NAME = "hints" MOVE NQ TO HINTS-0 END-IF
               IF RA-NAME = "cond" MOVE NQ TO CONDB-0 END-IF
               IF RA-NAME = "setbit" MOVE NQ TO SETBIT-0 END-IF
           ELSE
               IF RA-NAME = "ptxt" MOVE NQ TO PTXT(IX) END-IF
               IF RA-NAME = "stxt" MOVE NQ TO STXT(IX) END-IF
               IF RA-NAME = "hints" MOVE NQ TO HINTS(IX) END-IF
               IF RA-NAME = "place" MOVE NQ TO PLACE(IX) END-IF
               IF RA-NAME = "prop" MOVE NQ TO PROP(IX) END-IF
               IF RA-NAME = "fixed" MOVE NQ TO FIXED-AT(IX) END-IF
               IF RA-NAME = "plac" MOVE NQ TO PLAC(IX) END-IF
               IF RA-NAME = "fixd" MOVE NQ TO FIXD(IX) END-IF
               IF RA-NAME = "atloc" MOVE NQ TO ATLOC(IX) END-IF
               IF RA-NAME = "links" MOVE NQ TO LINKS(IX) END-IF
               IF RA-NAME = "cond" MOVE NQ TO CONDB(IX) END-IF
               IF RA-NAME = "abb" MOVE NQ TO ABB(IX) END-IF
               IF RA-NAME = "actspk" MOVE NQ TO ACTSPK(IX) END-IF
               IF RA-NAME = "cval" MOVE NQ TO CVAL(IX) END-IF
               IF RA-NAME = "dloc" MOVE NQ TO DLOC(IX) END-IF
               IF RA-NAME = "odloc" MOVE NQ TO ODLOC(IX) END-IF
               IF RA-NAME = "dseen" MOVE NQ TO DSEEN(IX) END-IF
               IF RA-NAME = "hinted" MOVE NQ TO HINTED(IX) END-IF
               IF RA-NAME = "hintlc" MOVE NQ TO HINTLC(IX) END-IF
               IF RA-NAME = "setbit" MOVE NQ TO SETBIT(IX) END-IF
           END-IF.
       LOAD-D.
           MOVE RD-ID TO IX.
           IF IX > 0
               IF RD-KIND = "L" MOVE RD-REC TO TD-L(IX) END-IF
               IF RD-KIND = "S" MOVE RD-REC TO TD-S(IX) END-IF
               IF RD-KIND = "R" MOVE RD-REC TO TD-R(IX) END-IF
               IF RD-KIND = "M" MOVE RD-REC TO TD-M(IX) END-IF
               IF RD-KIND = "C" MOVE RD-REC TO TD-C(IX) END-IF
               IF RD-KIND = "P"
                   MOVE RD-SKIP TO J
                   IF RD-SSIGN = "-"
                       COMPUTE J = 0 - J
                   END-IF
                   ADD 2 TO J
                   MOVE RD-REC TO TD-P(IX, J)
               END-IF
           END-IF.
      * startup(): Start() for a new game, srand(), the instructions
       STARTUP.
           MOVE -1 TO SAVED.
           MOVE 0 TO DEMO.
           IF SEED-SET = "N"
               PERFORM READ-CLOCK
               COMPUTE SEED-VALUE = ((TD-DD * 24 + NT-HH) * 60 + NT-MI)
                   * 6000 + NT-SS * 100 + NT-HS + TD-MM * 4464000.
           DIVIDE SEED-VALUE BY 4294967296 GIVING NQ REMAINDER RANDX.
           MOVE 65 TO YS-X.
           MOVE 1 TO YS-Y.
           MOVE 0 TO YS-Z.
           PERFORM YES THRU YES-EXIT.
           MOVE YS-RES TO HINTED(3).
           MOVE 1 TO NEWLOC.
           MOVE 330 TO LAMP-LIMIT.
           IF HINTED(3) NOT = 0
               MOVE 1000 TO LAMP-LIMIT.
      * the game named by the GAME parameter: main()'s restore()
       RESUME-START.
           MOVE START-GAME TO SCR-CMD.
           PERFORM NAME-FROM-CMD.
           PERFORM DO-RESTORE THRU DO-RESTORE-EXIT.
           IF SN-FOUND = "Y"
               PERFORM LOAD-STATE
               GO TO RESUME-START-EXIT.
           IF SN-BAD = "Y"
               MOVE 202 TO SP-MSG
               PERFORM RSPEAK
               GO TO GAME-END.
           MOVE SPACES TO STR-BUF.
           STRING "There is no saved game named " QUOTE
               DELIMITED BY SIZE
               SAVE-NAME DELIMITED BY "  "
               QUOTE "." DELIMITED BY SIZE
               INTO STR-BUF.
HOST       DISPLAY STR-BUF UPON SYSERR.
5250       PERFORM OUT-TRIM.
5250       PERFORM OUT-NEWLINE.
           GO TO GAME-END.
       RESUME-START-EXIT.
           EXIT.
      * exit(): the end of the run
       GAME-END.
           IF OUT-LEN > 0 AND QUIT-QUIET = "N"
               PERFORM OUT-NEWLINE.
5250       IF QUIT-QUIET = "N"
5250           MOVE "The game is over.  Press Enter to leave."
5250               TO SCR-NOTE
5250           MOVE "Enter=Leave" TO SCR-KEYS
5250           PERFORM SCREEN-SHOW
5250       END-IF.
5250       CLOSE SCREEN-FILE.
           IF DB-OPEN = "Y"
               CLOSE DB-FILE.
           STOP RUN.
      *===============================================================
      * the 5250 screen: a title, 20 lines of transcript, the command
      * line, a note line and the function keys
      *===============================================================
5250  * wrap OUT-LINE (its tabs already expanded) into lines of 78
5250   SCREEN-ADD-LINE.
5250       IF OUT-LEN = 0
5250           MOVE SPACES TO PIECE
5250           PERFORM SCREEN-PUSH.
5250       MOVE 1 TO WRAP-POS.
5250       PERFORM UNTIL WRAP-POS > OUT-LEN
5250           COMPUTE WRAP-END = WRAP-POS + 77
5250           IF WRAP-END NOT < OUT-LEN
5250               MOVE OUT-LEN TO WRAP-CUT
5250           ELSE
5250               MOVE WRAP-END TO WRAP-CUT
5250               PERFORM UNTIL WRAP-CUT < WRAP-POS
5250                   OR OUT-CH(WRAP-CUT) = " "
5250                   SUBTRACT 1 FROM WRAP-CUT
5250               END-PERFORM
5250               IF WRAP-CUT < WRAP-POS
5250                   MOVE WRAP-END TO WRAP-CUT
5250               END-IF
5250           END-IF
5250           MOVE SPACES TO PIECE
5250           MOVE 0 TO PC-LEN
5250           PERFORM UNTIL WRAP-POS > WRAP-CUT
5250               ADD 1 TO PC-LEN
5250               MOVE OUT-CH(WRAP-POS) TO PIECE-CH(PC-LEN)
5250               ADD 1 TO WRAP-POS
5250           END-PERFORM
5250           PERFORM SCREEN-PUSH
5250       END-PERFORM.
5250  * one line onto the transcript; a full page waits for Enter
5250   SCREEN-PUSH.
5250       IF SCR-NEW NOT < 20 AND QUIT-QUIET = "N"
5250           MOVE "-- More --" TO SCR-NOTE
5250           MOVE "Enter=Continue  F3=Exit" TO SCR-KEYS
5250           PERFORM SCREEN-SHOW
5250           IF FKEY = "03"
5250               MOVE "Y" TO QUIT-QUIET
5250               GO TO GAME-END
5250           END-IF
5250       END-IF.
5250       PERFORM VARYING SC-J FROM 1 BY 1 UNTIL SC-J > 19
5250           COMPUTE SC-M = SC-J + 1
5250           MOVE SCR-L(SC-M) TO SCR-L(SC-J)
5250       END-PERFORM.
5250       MOVE PIECE TO SCR-L(20).
5250       ADD 1 TO SCR-NEW.
5250   SCREEN-SHOW.
5250       MOVE SCR-TITLE TO HEAD OF SCREEN-O.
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
5250       MOVE SCR-NOTE TO NOTE OF SCREEN-O.
5250       MOVE SCR-KEYS TO KEYS OF SCREEN-O.
5250       MOVE SPACES TO CMD OF SCREEN-O.
5250       WRITE SCREEN-RECORD FORMAT IS "SCREEN".
5250       READ SCREEN-FILE FORMAT IS "SCREEN".
5250       MOVE SPACES TO FKEY SCR-NOTE.
5250       MOVE CMD OF SCREEN-I TO SCR-CMD.
5250       IF SCREEN-STATUS NOT = "00"
5250           MOVE "03" TO FKEY.
5250       IF IN03 OF SCREEN-I = B"1"
5250           MOVE "03" TO FKEY.
5250       IF IN05 OF SCREEN-I = B"1"
5250           MOVE "05" TO FKEY.
5250       IF IN06 OF SCREEN-I = B"1"
5250           MOVE "06" TO FKEY.
5250       IF IN10 OF SCREEN-I = B"1"
5250           MOVE "10" TO FKEY.
5250       IF IN11 OF SCREEN-I = B"1"
5250           MOVE "11" TO FKEY.
5250       MOVE 0 TO SCR-NEW.
