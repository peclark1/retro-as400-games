# Retro AS/400 Games v0.7 — Community Preview

A collection of 12 classic and original game titles, comprising 15 playable games and worlds, for IBM AS/400 and OS/400 V1R1.

All games run natively on a 5250 terminal using OPM COBOL/400, DDS, CL and OS/400 physical files. The compiled runtime distribution requires no compilation step.

## Downloads

- `as400-games-v07-runtime.tap` — recommended for players; native SAVLIB image, five application libraries, 64 objects.
- `as400-games-v07-fresh.tap` — complete source installation tape, including native installer, programs and game data; requires COBOL/400 and CL/DDS creation facilities.
- `retro-as400-games-v0.7-source.tar.gz` — release source snapshot, including historical game data, editable Wander world sources, build tools and applicable license notices.
- `SHA256SUMS.txt` — SHA-256 checksums of the release downloads.

Keep the applicable license notices and corresponding source available when redistributing the tapes. The source archive supplies these materials.

See the [installation guide](https://github.com/peclark1/retro-as400-games/blob/main/INSTALL.md) and [gameplay screenshot gallery](https://github.com/peclark1/retro-as400-games#screenshots).

After installation, run:

```cl
CALL PGM(GAMES/GAMES7)
```

## Included games

Tic-Tac-Toe/400, Star Trek/400, Escape from the Rochester Lab (1988), Hangman/400, Blackjack/400, Lunar Lander/400, Hunt the Wumpus, Colossal Cave Adventure/400 1.0, Zork I, Zork II, Zork III, and Wander/400 (A3, CASTLE, LIBRARY and TUT).

The GAMES7 menu includes F1 game history and instructions, personal save-library setup for Zork and Rochester, and the full-screen Adventure/400 with named saved games.

The separate Santa/400 demonstration is also available in the repository; it is not part of the games installation tapes.

## Validation and limitations

- Complete source installation and native runtime restoration passed OS/400 V1R1 application-level tests.
- All 64 runtime objects restored successfully; all 15 playable games and worlds passed opening and return-to-menu checks.
- The complete source tape was rebuilt byte for byte from the curated public source.
- Runtime installation and play invoked no compiler; independent validation on a system without COBOL/400 installed remains outstanding.
- Physical AS/400 hardware, later OS/400 releases and ordinary player-profile authorities need further testing.
- Both distributions are intended for fresh installations. Do not restore over existing game libraries or saved games.

## Community testing

Feedback is welcome. Please report hardware model, OS/400 release, tape device, installation method, user authority and relevant job-log messages. Avoid including personal save data.

## Attribution

Independently authored material is MIT-licensed within the scope stated in LICENSE. The Colossal Cave port retains its BSD notice, the Zork story files their MIT notice, and Wander its GPL-3.0 terms. See [attribution and distribution terms](https://github.com/peclark1/retro-as400-games/blob/main/docs/RELEASE-LICENSING.md).

This is an independent project, unaffiliated with IBM or the Star Trek rights holders. No IBM operating system or compiler software is included.
