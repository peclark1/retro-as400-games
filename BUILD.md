# Source and build notes

The v0.7 release retains the original source layout. Native source inputs are identified by v07/fresh-manifest.json and v06/manifest.json; the earlier v05 manifest identifies the pinned Wander installation tape. The source tape contains generated COBOL, CL, DDS, databases and story data; the runtime also includes installed source members.

## Rebuild the source tape

On a development host with Python 3, Git, curl, patch and a C compiler:

```sh
sh adventure/game/reference/build_reference.sh
python3 tools/build_games6_tape.py fresh --release v07 /tmp/games-v07.tap
cmp /tmp/games-v07.tap media/as400-games-v07-fresh.tap
sha256sum -c SHA256SUMS.txt
```

The Adventure reference uses NetBSD source pinned at 051ba035c1fa8c12b25f4f45e6a3d1cd72809efc and the included glorkz database. The source builder checks record counts, source payloads, tape framing and story hashes.

## Wander corresponding source

The port's preferred editable source is wander/WANDER.cbl, the CL/DDS/CMD files and the generation tools under wander/tools. The exact upstream tree at d3f0780736f8d511429388cef2acd96b238caa49 is included under wander/upstream, including the original four editable world pairs and GPL license. Shared tape-building scripts are in tools.

To regenerate the world data directly from the bundled editable sources:

```sh
python3 wander/tools/wander_compile.py \
  wander/upstream/tut wander/upstream/a3 \
  wander/upstream/castle wander/upstream/library -o /tmp/WORLDS.dat
python3 wander/tools/wander_build.py
```

The standalone tape builder additionally checks the Git revision of its upstream argument. To use it, clone https://github.com/shmup/wander, check out the pinned revision, and pass that checkout to wander/tools/build_wander_tape.py. The v0.7 complete source installer reuses the five verified payloads from media/wander400-install.tap.

## Runtime generation

Install the complete source distribution on a clean system, exit the games and inspect the five application libraries. Ensure no personal save data or unrelated objects are present. Use a new writable compatible tape or tape image. In the commands below, replace `TAPDEV` with the OS/400 device name for your actual tape drive (for example, `TAP01` or `TAP02`). See [choosing a tape device](INSTALL.md#choose-your-tape-device). Then:

```cl
INZTAP DEV(TAPDEV) NEWVOL(GM07RT) CHECK(*NO)
SAVLIB LIB(GAMES ADVENT ZMAC400 WANDER ROCH400) DEV(TAPDEV) VOL(GM07RT) SEQNBR(*END) ENDOPT(*REWIND)
```

Never initialize the distributed read-only installation tape. Native saves can differ in timestamps and object metadata; validate a new save by restoring it on a separate clean system.

```sh
python3 tools/check_games7_runtime_tape.py media/as400-games-v07-runtime.tap
```
