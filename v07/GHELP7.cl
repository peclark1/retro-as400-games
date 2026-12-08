             PGM PARM(&OPT)
             DCL VAR(&OPT) TYPE(*CHAR) LEN(2)
             DCLF FILE(GAMES/GHELPD) RCDFMT(GUIDE)
             CHGVAR VAR(&L01) VALUE(' ')
             CHGVAR VAR(&L02) VALUE(' ')
             CHGVAR VAR(&L03) VALUE(' ')
             CHGVAR VAR(&L04) VALUE(' ')
             CHGVAR VAR(&L05) VALUE(' ')
             CHGVAR VAR(&L06) VALUE(' ')
             CHGVAR VAR(&L07) VALUE(' ')
             CHGVAR VAR(&L08) VALUE(' ')
             CHGVAR VAR(&L09) VALUE(' ')
             CHGVAR VAR(&L10) VALUE(' ')
             CHGVAR VAR(&L11) VALUE(' ')
             CHGVAR VAR(&L12) VALUE(' ')
             CHGVAR VAR(&L13) VALUE(' ')
             CHGVAR VAR(&L14) VALUE(' ')
             CHGVAR VAR(&L15) VALUE(' ')
             CHGVAR VAR(&L16) VALUE(' ')
             CHGVAR VAR(&L17) VALUE(' ')
             IF COND(&OPT *EQ '1') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('TIC-TAC-TOE/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Three-in-a-row games predate +
                 computers.')
               CHGVAR VAR(&L03) VALUE('An original AS/400 +
                 implementation.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('You are X; the computer plays +
                 O.')
               CHGVAR VAR(&L07) VALUE('Choose an empty square 1-9, +
                 numbered left to right,')
               CHGVAR VAR(&L08) VALUE('top to bottom. Three in a row +
                 wins.')
               CHGVAR VAR(&L09) VALUE('A full board with no winner is +
                 a draw.')
               CHGVAR VAR(&L10) VALUE('F5 = new game. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '2') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('STAR TREK/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Inspired by 1970s Star Trek +
                 computer games.')
               CHGVAR VAR(&L03) VALUE('An original, unofficial +
                 tactical patrol.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Destroy Klingons while +
                 conserving supplies.')
               CHGVAR VAR(&L07) VALUE('K = Klingon, B = base, dot = +
                 empty sector.')
               CHGVAR VAR(&L08) VALUE('1 = move, 2 = phasers, 3 = +
                 torpedo, 4 = dock.')
               CHGVAR VAR(&L09) VALUE('For move or torpedo, enter a +
                 target sector (1-9).')
               CHGVAR VAR(&L10) VALUE('Dock at a starbase to replenish +
                 supplies.')
               CHGVAR VAR(&L11) VALUE('F5 = new mission. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND((&OPT *EQ '3') *OR +
               (&OPT *EQ '14')) THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('ESCAPE FROM ROCHESTER')
               CHGVAR VAR(&L01) VALUE('GUIDED EDITION')
               CHGVAR VAR(&L02) VALUE('Get the B10 ready for the +
                 1988 launch demonstration.')
               CHGVAR VAR(&L04) VALUE('Enter your personal library +
                 in ROCHESTER SAVE LIBRARY.')
               CHGVAR VAR(&L05) VALUE('Use option 14 to create a +
                 new library, then 3 to play.')
               CHGVAR VAR(&L06) VALUE('Use SAVE and RESTORE in the +
                 game with that library.')
               CHGVAR VAR(&L08) VALUE('N, S, E, W move. LOOK shows +
                 the room and next objective.')
               CHGVAR VAR(&L09) VALUE('HINT, HINT 2 and HINT 3 +
                 give increasingly direct help.')
               CHGVAR VAR(&L10) VALUE('MAP shows rooms. TASKS +
                 tracks progress. BONUS lists extras.')
               CHGVAR VAR(&L11) VALUE('EXAMINE B10 shows repair +
                 status. HELP lists commands.')
               CHGVAR VAR(&L13) VALUE('F7/F8 review the transcript. +
                 F3 or QUIT returns.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '4') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('HANGMAN/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('A traditional pencil-and-paper +
                 guessing game.')
               CHGVAR VAR(&L03) VALUE('This original version uses +
                 computer-themed words.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Guess one letter at a time and +
                 press Enter.')
               CHGVAR VAR(&L07) VALUE('Correct guesses reveal matching +
                 letters.')
               CHGVAR VAR(&L08) VALUE('Wrong guesses use up attempts.')
               CHGVAR VAR(&L09) VALUE('The screen shows letters +
                 already used.')
               CHGVAR VAR(&L10) VALUE('Reveal the word before running +
                 out of chances.')
               CHGVAR VAR(&L11) VALUE('F5 = new word. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '5') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('BLACKJACK/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Blackjack grew out of earlier +
                 twenty-one games.')
               CHGVAR VAR(&L03) VALUE('An original simplified, +
                 no-wager computer version.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Beat the dealer without going +
                 above 21.')
               CHGVAR VAR(&L07) VALUE('H = hit (draw a card). S = +
                 stand.')
               CHGVAR VAR(&L08) VALUE('Face cards count 10; aces count +
                 1 or 11.')
               CHGVAR VAR(&L09) VALUE('Over 21 busts; equal totals can +
                 push.')
               CHGVAR VAR(&L10) VALUE('Follow the status prompts for +
                 the next hand.')
               CHGVAR VAR(&L11) VALUE('F5 = restart. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '6') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('LUNAR LANDER/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Inspired by lunar-landing +
                 simulations from 1969.')
               CHGVAR VAR(&L03) VALUE('An original numerical landing +
                 challenge.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Choose thrust 0-9 each turn. +
                 Gravity is 3.')
               CHGVAR VAR(&L07) VALUE('Watch altitude, fuel and +
                 vertical speed.')
               CHGVAR VAR(&L08) VALUE('Positive speed means downward +
                 motion.')
               CHGVAR VAR(&L09) VALUE('Higher thrust slows descent but +
                 consumes fuel.')
               CHGVAR VAR(&L10) VALUE('Land at 5 m/s or less. Fuel is +
                 limited.')
               CHGVAR VAR(&L11) VALUE('F5 = restart. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '7') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('HUNT THE WUMPUS')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Inspired by Gregory Yob''s +
                 early 1970s game.')
               CHGVAR VAR(&L03) VALUE('An original AS/400 +
                 implementation.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Explore connected rooms and +
                 hunt the Wumpus.')
               CHGVAR VAR(&L07) VALUE('M = move; S = shoot. Enter a +
                 linked room number.')
               CHGVAR VAR(&L08) VALUE('Pay attention to nearby hazard +
                 warnings.')
               CHGVAR VAR(&L09) VALUE('Avoid pits, bats and the +
                 Wumpus.')
               CHGVAR VAR(&L10) VALUE('Arrows are limited.')
               CHGVAR VAR(&L11) VALUE('F5 = restart. F3 = return.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '8') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('COLOSSAL CAVE ADVENTURE')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Will Crowther''s cave game was +
                 expanded by Don Woods.')
               CHGVAR VAR(&L03) VALUE('The 350-point version helped +
                 define text adventures.')
               CHGVAR VAR(&L04) VALUE('A COBOL translation of Jim +
                 Gillogly''s Berkeley C port,')
               CHGVAR VAR(&L05) VALUE('tested against the original, +
                 with the historical database.')
               CHGVAR VAR(&L07) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L08) VALUE('Explore, solve puzzles and +
                 collect fifteen treasures.')
               CHGVAR VAR(&L09) VALUE('Type one or two words: NORTH, +
                 IN, GET LAMP, LIGHT LAMP.')
               CHGVAR VAR(&L10) VALUE('Enter advances -- More -- +
                 pages. F5 looks, F6 lists items.')
               CHGVAR VAR(&L11) VALUE('F10 saves under the name +
                 typed on the command line.')
               CHGVAR VAR(&L12) VALUE('F11 restores it. With no name, +
                 either key lists your saves.')
               CHGVAR VAR(&L13) VALUE('Saved games are kept per user +
                 profile. SUSPEND also saves.')
               CHGVAR VAR(&L14) VALUE('F3 leaves at once and returns +
                 to this menu.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '9') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('ZORK I: THE GREAT UNDERGROUND +
                 EMPIRE')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Zork began as a late-1970s MIT +
                 mainframe game.')
               CHGVAR VAR(&L03) VALUE('Infocom released Zork I +
                 commercially in 1980.')
               CHGVAR VAR(&L04) VALUE('This runs the original Version +
                 3 story file.')
               CHGVAR VAR(&L06) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L07) VALUE('Explore the empire and recover +
                 treasures.')
               CHGVAR VAR(&L08) VALUE('Try OPEN MAILBOX, LOOK, +
                 INVENTORY and directions.')
               CHGVAR VAR(&L09) VALUE('Use TAKE and EXAMINE to +
                 interact.')
               CHGVAR VAR(&L11) VALUE('Enter your personal Zork save +
                 library before playing.')
               CHGVAR VAR(&L12) VALUE('Option 12 creates a new +
                 library; reuse it later.')
               CHGVAR VAR(&L13) VALUE('SAVE and RESTORE use that +
                 library. F3 exits.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '10') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('ZORK II: THE WIZARD OF +
                 FROBOZZ')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('The second Infocom Zork +
                 appeared in 1981.')
               CHGVAR VAR(&L03) VALUE('This runs the original Version +
                 3 story file.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Explore the wizard''s domain +
                 and solve puzzles.')
               CHGVAR VAR(&L07) VALUE('Try LOOK, INVENTORY, +
                 directions, TAKE and EXAMINE.')
               CHGVAR VAR(&L08) VALUE('Read descriptions and +
                 experiment with objects.')
               CHGVAR VAR(&L10) VALUE('Enter your personal Zork save +
                 library before playing.')
               CHGVAR VAR(&L11) VALUE('Option 12 creates a new +
                 library; reuse it later.')
               CHGVAR VAR(&L12) VALUE('SAVE and RESTORE use that +
                 library. F3 exits.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '11') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('ZORK III: THE DUNGEON MASTER')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Infocom released the third Zork +
                 adventure in 1982.')
               CHGVAR VAR(&L03) VALUE('This runs the original Version +
                 3 story file.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Explore deeper mysteries of the +
                 Underground Empire.')
               CHGVAR VAR(&L07) VALUE('Use directions, LOOK, +
                 INVENTORY, TAKE and EXAMINE.')
               CHGVAR VAR(&L08) VALUE('Observe events; not every +
                 puzzle is about treasure.')
               CHGVAR VAR(&L10) VALUE('Enter your personal Zork save +
                 library before playing.')
               CHGVAR VAR(&L11) VALUE('Option 12 creates a new +
                 library; reuse it later.')
               CHGVAR VAR(&L12) VALUE('SAVE and RESTORE use that +
                 library. F3 exits.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '12') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('CREATE ZORK SAVE LIBRARY')
               CHGVAR VAR(&L01) VALUE('ABOUT')
               CHGVAR VAR(&L02) VALUE('Zork saves are stored in +
                 personal OS/400 libraries.')
               CHGVAR VAR(&L03) VALUE('Each library has separate +
                 members for three games.')
               CHGVAR VAR(&L05) VALUE('HOW TO USE')
               CHGVAR VAR(&L06) VALUE('Enter a NEW name in the ZORK +
                 SAVE LIBRARY field.')
               CHGVAR VAR(&L07) VALUE('Select option 12 and press +
                 Enter to create it.')
               CHGVAR VAR(&L08) VALUE('An existing library is refused, +
                 not overwritten.')
               CHGVAR VAR(&L09) VALUE('After creation, select Zork I, +
                 II or III.')
               CHGVAR VAR(&L10) VALUE('On later visits enter the same +
                 library name.')
               CHGVAR VAR(&L11) VALUE('Use SAVE and RESTORE inside the +
                 game.')
               CHGVAR VAR(&L12) VALUE('F1 help does not create a +
                 library.')
               GOTO CMDLBL(SHOW)
             ENDDO
             IF COND(&OPT *EQ '13') THEN(DO)
               CHGVAR VAR(&TITLE) VALUE('WANDER/400')
               CHGVAR VAR(&L01) VALUE('HISTORY')
               CHGVAR VAR(&L02) VALUE('Peter Langston began Wander +
                 around 1974 in HP BASIC.')
               CHGVAR VAR(&L03) VALUE('This COBOL/400 port translates +
                 the 1980 C release.')
               CHGVAR VAR(&L05) VALUE('HOW TO PLAY')
               CHGVAR VAR(&L06) VALUE('Choose A3, CASTLE, LIBRARY or +
                 TUT in WORLD.')
               CHGVAR VAR(&L07) VALUE('A3 is the default. Each world +
                 is an adventure.')
               CHGVAR VAR(&L08) VALUE('Type directions, LOOK, TAKE, +
                 DROP or INVENTORY.')
               CHGVAR VAR(&L09) VALUE('Separate multiple commands with +
                 semicolons.')
               CHGVAR VAR(&L10) VALUE('Enter advances More prompts. F3 +
                 always exits.')
               CHGVAR VAR(&L12) VALUE('SAVE and RESTORE use one shared +
                 save slot.')
               CHGVAR VAR(&L13) VALUE('Coordinate with other players +
                 before saving.')
               GOTO CMDLBL(SHOW)
             ENDDO
             CHGVAR VAR(&TITLE) VALUE('GAME HELP')
             CHGVAR VAR(&L01) VALUE('ENTER A NUMBER 1-14 +
               AND PRESS F1 ON THE MENU.')
 SHOW:       SNDRCVF RCDFMT(GUIDE)
             ENDPGM
