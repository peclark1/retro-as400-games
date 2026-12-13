# Retro AS/400 Games — AS/400 Arcade v0.8

Classic games. Legendary adventures.

AS/400 Arcade brings 12 game titles and 15 playable games and worlds, plus the Santa/400 Christmas animation, to the native 24×80 terminal on OS/400 V1R1 and V2R1. The collection uses fixed-format OPM COBOL/400, DDS display files, CL and native physical files. No TCP/IP, IFS, SQL, ILE or host-side game runtime is required.

![Original v0.8 Arcade main menu (before the Santa/400 addition)](screenshots/arcade-v08.png)

## Install and play

**[Download the current v0.8 installation tape (.tap.gz)](media/as400-games-v08.tap.gz).** This is the single complete installation tape, compressed for download. Extract it before mounting:

```sh
gzip -dk as400-games-v08.tap.gz
```

The resulting `as400-games-v08.tap` is a 7,740,696-byte standard-labeled SIMH tape image, volume GM08IN. Verify its SHA-256 against [SHA256SUMS.txt](SHA256SUMS.txt) (the checksum is for the decompressed tape). Mount read-only. The tape contains the precompiled programs, guided installer, game data, help, and corresponding source; a compiler is not invoked during installation or play.

From Command Entry, substitute your actual OS/400 tape device for TAP02 in both commands:

```cl
RSTLIB SAVLIB(ARCADINST) DEV(TAP02) VOL(GM08IN) SEQNBR(1) ENDOPT(*REWIND) MBROPT(*ALL)
CALL PGM(ARCADINST/INSTALL) PARM('TAP02')
```

Choose fresh installation, upgrade or repair as appropriate. Follow the guided player setup. Start Arcade later using `GAMES/ARCADE` or `CALL PGM(GAMES/ARCADE)`.

The optional extended system menu opens with `GO GAMES/ARCADMAIN` (option 12 launches Arcade). IBM's original MAIN is not modified.

[Installation and troubleshooting](INSTALL.md) · [Playing and saving](PLAY.md) · [Source and build](BUILD.md) · [Changes](CHANGELOG.md) · [Validation](docs/VALIDATION.md) · [Licensing](docs/RELEASE-LICENSING.md)

The previous v0.7 distribution remains available through the [historical release](https://github.com/peclark1/retro-as400-games/releases/tag/v0.7) and [tag](https://github.com/peclark1/retro-as400-games/tree/v0.7).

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
| 15 | Santa/400 | Looping six-scene Christmas animation (not counted as a playable game). |

Enter a game number and press Enter, or press F1 with the number entered for its history and instructions. F3 returns to the menu. Option 90 exits.

Press F6 to configure personal Zork and Rochester save libraries and the default Wander world. The installer also offers guided setup. F5 in setup creates missing libraries; Enter saves the preferences. Existing save libraries can be reused. See [Playing and saving](PLAY.md). Adventure/400 uses named saves per profile, and Wander retains its shared single-slot save. Back up personal saves separately.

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

The original v0.8 build passed native OS/400 V1R1M0 and V2R1M0 fresh installation, upgrade, repair, ordinary-user configuration and the 15 game/world launch checks. The latest cartridge adds Santa/400, compiled on V1R1M0; tape structure and embedded source were checked, but installation and playback of this combined cartridge are not yet recorded as passed in the release validation. Physical hardware and a compiler-free guest remain untested. See [validation](docs/VALIDATION.md).

Please report your OS/400 release, hardware model, tape device and job-log messages when reporting an issue. Do not post personal save data.

## Source and licenses

Download the [complete corresponding v0.8 source archive](source/as400-games-v08-source.tar.gz) or extract the SOURCES sequence from the installation tape. See [build instructions](BUILD.md). The older browsable source tree is retained as a historical development reference; the release archive is authoritative for v0.8.

Independently authored material is available under the [MIT license](LICENSE), subject to its scope. The historical components retain their respective [BSD notice](adventure/LICENSE-BSD-ADVENTURE.txt), [Zork MIT notice](zmachine/LICENSE-ZORK.txt) and [Wander GPL-3.0 license](wander/LICENSE). See [attribution and distribution terms](docs/RELEASE-LICENSING.md).

This project is independent and unaffiliated with IBM or the Star Trek rights holders. No IBM OS/400 or compiler software is included.

## Demonstrations

- [Santa/400](santa/README.md) is a six-scene Christmas animation for V1R1,
  with a browser preview and historical standalone media. The current combined Arcade tape already includes Santa/400; no additional installation tape is needed.
