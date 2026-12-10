# Retro AS/400 Games

Classic games and original text adventures for the IBM AS/400, written for OS/400 V1R1 and played on a native 5250 terminal.

Version 0.7 brings together **12 game titles and 15 playable games and worlds** under one menu. The collection uses fixed-format OPM COBOL/400, DDS display files, CL and native physical files. No TCP/IP, IFS, SQL, ILE or host-side game runtime is required.

![GAMES7 v0.7 main menu](screenshots/games7-menu.png)

## Install and play

| Distribution | Download | Requirements |
| --- | --- | --- |
| Ready-to-play | [Compiled runtime tape](media/as400-games-v07-runtime.tap) | OS/400 and compatible tape device; no compiler invocation |
| Build on the AS/400 | [Complete source tape](media/as400-games-v07-fresh.tap) | OPM COBOL/400 and CL/DDS creation facilities |

Both tapes are standard-labeled SIMH images. Use a tape device or tape-image system compatible with your AS/400 and a system without the five application libraries. The OS/400 tape device name varies by installation (for example, `TAP01` or `TAP02`). Use your actual device name throughout the [installation instructions](INSTALL.md). Verify your downloads against the [checksums](SHA256SUMS.txt).

The [new precompiled installer instructions](INSTALL.md#new-precompiled-installer-tape-publication-pending) cover fresh installation, updating RETROINST, destructive replacement and tape-device troubleshooting. The new installer image is pending publication; the two existing downloads remain available.

The packaged downloads are also available on the [v0.7 release page](https://github.com/peclark1/retro-as400-games/releases/tag/v0.7). After installation, enter:

```cl
CALL PGM(GAMES/GAMES7)
```

## Games

| Menu | Game | Description |
| ---: | --- | --- |
| 1 | Tic-Tac-Toe/400 | Play against the computer. |
| 2 | Star Trek/400 | Tactical sector patrol; unofficial fan game. |
| 3 | Escape from the Rochester Lab, 1988 | Repair a B10 before launch day in a fictional lab. Thirty locations, 100 points, guided hints, map and objectives. |
| 4 | Hangman/400 | Guess the hidden word. |
| 5 | Blackjack/400 | Play against the dealer. |
| 6 | Lunar Lander/400 | Manage thrust, fuel and descent. |
| 7 | Hunt the Wumpus | Explore caves, avoid hazards and hunt the Wumpus. |
| 8 | Colossal Cave Adventure/400 1.0 | Faithful original 350-point adventure with full-screen play and named saves. |
| 9 | Zork I: The Great Underground Empire | Original Version 3 story. |
| 10 | Zork II: The Wizard of Frobozz | Original Version 3 story. |
| 11 | Zork III: The Dungeon Master | Original Version 3 story. |
| 13 | Wander/400 | Four historical worlds: A3, CASTLE, LIBRARY and TUT. |

Enter a game number and press Enter, or press F1 with the number entered for its history and instructions. F3 returns to the menu. Option 90 exits.

For Zork, enter a new personal save-library name and select 12 before choosing a story. For Rochester, use the separate Rochester library field and option 14 before selecting 3. Reuse the existing library on later visits. Adventure/400 uses named saves per profile in ADVENT/ASAVE. Wander uses the shared single-slot WSAVE file. Back up your saves separately.

## Screenshots

Actual 5250 gameplay screens. Select an image to view it at full size.

| Tic-Tac-Toe/400 | Star Trek/400 |
| --- | --- |
| [![Tic-Tac-Toe/400](screenshots/tic-tac-toe.png)](screenshots/tic-tac-toe.png) | [![Star Trek/400](screenshots/star-trek.png)](screenshots/star-trek.png) |

| Guided Rochester | Hangman/400 |
| --- | --- |
| [![Guided Rochester](screenshots/rochester.png)](screenshots/rochester.png) | [![Hangman/400](screenshots/hangman.png)](screenshots/hangman.png) |

| Blackjack/400 | Lunar Lander/400 |
| --- | --- |
| [![Blackjack/400](screenshots/blackjack.png)](screenshots/blackjack.png) | [![Lunar Lander/400](screenshots/lunar-lander.png)](screenshots/lunar-lander.png) |

| Hunt the Wumpus | Colossal Cave Adventure/400 |
| --- | --- |
| [![Hunt the Wumpus](screenshots/hunt-the-wumpus.png)](screenshots/hunt-the-wumpus.png) | [![Colossal Cave Adventure/400](screenshots/colossal-cave.png)](screenshots/colossal-cave.png) |

| Zork I | Zork II |
| --- | --- |
| [![Zork I](screenshots/zork-i.png)](screenshots/zork-i.png) | [![Zork II](screenshots/zork-ii.png)](screenshots/zork-ii.png) |

| Zork III | Wander/400 — A3 |
| --- | --- |
| [![Zork III](screenshots/zork-iii.png)](screenshots/zork-iii.png) | [![Wander/400 — A3](screenshots/wander-a3.png)](screenshots/wander-a3.png) |

The menu also provides game history and instructions through F1.

[![Wander F1 help screen](screenshots/wander-help.png)](screenshots/wander-help.png)

## About the historical games

Adventure/400 translates Jim Gillogly's Berkeley C version of Will Crowther and Don Woods's Colossal Cave Adventure routine by routine. Host differential testing and a native V1R1 350-point playthrough verify the port.

Z-machine/400 runs the three original Zork stories through a native Version 3 interpreter written in COBOL/400.

Wander/400 translates Peter Langston's 1980 C release, including all four worlds. The editable historical source and port source are supplied in the repository.

The smaller games are original implementations of classic mechanics or original adventures. Rochester's story is fictional, inspired by AS/400 preservation.

## Compatibility

Both source installation and runtime restoration have passed OS/400 V1R1 application-level tests. The runtime restored all 64 objects in five libraries, and all 15 games and worlds opened and returned to the menu. This is opening-screen validation, not exhaustive playthrough testing.

A compiler was not invoked for runtime installation or play, but independent validation on a system without COBOL/400 installed remains outstanding. Physical hardware, later releases and ordinary player-profile authorities need additional validation. Runtime restoration is intended only for fresh installations.

Please report your OS/400 release, hardware model, tape device, installation method and relevant job-log messages when reporting an issue. Do not post personal save data.

## Source and licenses

See [build instructions](BUILD.md) for the source layout and tape generation procedure.

Independently authored material is available under the [MIT license](LICENSE), subject to its scope. The historical components retain their respective [BSD notice](adventure/LICENSE-BSD-ADVENTURE.txt), [Zork MIT notice](zmachine/LICENSE-ZORK.txt) and [Wander GPL-3.0 license](wander/LICENSE). See [attribution and distribution terms](docs/RELEASE-LICENSING.md).

This project is independent and unaffiliated with IBM or the Star Trek rights holders. No IBM OS/400 or compiler software is included.

## Demonstrations

- [Santa/400](santa/README.md) is a six-scene Christmas animation for V1R1,
  with a browser preview, source installation tape and compiled runtime tape.
