# Playing AS/400 Arcade

Use `GAMES/ARCADE` or `CALL PGM(GAMES/ARCADE)`. When GAMES is on the
library list, `ARCADE` also works. The established `GAMES/GAMES7` program
entry point opens Arcade. Option 12 on the optional `GAMES/ARCADMAIN`
system menu also opens it.

| Classic games | Text adventures |
| --- | --- |
| 1 · Tic-Tac-Toe/400 | 3 · Escape from the Rochester Lab |
| 2 · Star Trek/400 | 8 · Colossal Cave Adventure |
| 4 · Hangman/400 | 9 · Zork I |
| 5 · Blackjack/400 | 10 · Zork II |
| 6 · Lunar Lander/400 | 11 · Zork III |
| 7 · Hunt the Wumpus | 13 · Wander/400 |
| 15 · Santa/400 | |

Type the game number followed by Enter to play or F1 to read its help.
F3 returns from a game and exits Arcade. Option 90 also exits Arcade.

Santa/400 plays its looping Christmas animation immediately. Press F3
to return to Arcade, or type 15 and press F1 for its help.

![Santa/400 on a native 5250 display](screenshots/santa-v09.png)

## Player configuration

![Player configuration](screenshots/player-configuration-v09.png)

Arcade offers setup to new profiles. Press F6 to open it at any time.
F3 skips initial setup or cancels edits. You can play classics,
Adventure/400, and Wander with both personal-library fields blank.

Type the name of a valid existing Zork or Rochester save library and
press Enter to reuse it. Press F5 to create a missing library. F5 uses
the suggested name for a blank field and checks for collisions before
creating the library. Enter saves the choices and the Wander world.
A library created with F5 is retained if you subsequently cancel the
preference edits.

Your settings follow your OS/400 user profile across jobs. Displayed
status and launch messages direct you to F6 if a personal library is
missing or inaccessible. A system with restricted library creation may
require its operator to create and grant access to a personal library.

## Saved games

- **Rochester** uses `SAVE` and `RESTORE` with the personal
  `RCHSAVE` file, keeping the most recent valid snapshot.
- **Zork** uses each story's `SAVE` and `RESTORE` commands. Zork I,
  II, and III have separate members in the personal `ZSAVE` file.
- **Adventure/400** stores named saves in a member for the signed-on
  profile in `ADVENT/ASAVE`. Type a name and press F10 to save or
  F11 to restore. A name can be up to 20 characters.
- **Wander** opens the saved default world (A3, CASTLE, LIBRARY, or
  TUT). Its single shared save slot is in `WANDER/WSAVE`. `SAVE`
  replaces the shared slot. `RESTORE` checks the saved name and may
  resume a different world. Use an explicit name such as
  `RESTORE a3.save` when restoring across worlds.
