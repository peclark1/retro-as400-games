# Santa/400

The [Arcade installer](../INSTALL.md) includes Santa/400. Enter 15 in
Arcade to start the animation. The standalone tape instructions are below.

On Christmas Eve, the North Pole IPL varies on the reindeer, the elves
load the sleigh, and Santa makes one last stop before the AS/400 sends its
Christmas greeting. The original character art fills a monochrome 24 × 80
5250 display with an 88-frame loop.

| Scene | Frames |
| --- | ---: |
| North Pole IPL | 8 |
| Christmas Eve | 15 |
| Santa's workshop | 15 |
| Santa takes flight | 20 |
| Christmas delivery | 15 |
| Merry Christmas | 15 |

## Play

Open [`preview/index.html`](preview/index.html) in a local browser. It plays
the same artwork from beginning to end and loops. Pause, step a frame, or
select a scene to look around. The preview works from the filesystem.

On OS/400, start the installed program from a 5250 session:

```cl
CALL PGM(SANTA400/SANTA400)
```

Press **F3** to exit. The native program waits for input for approximately
one second per frame and advances on timeout. This keeps the animation
moving without keyboard input or a busy-wait loop. It redraws the artwork
in place with a non-deferred DDS overlay and a fixed header and footer.

## Before installing

Use a compatible OS/400 system, a 5250 session, sufficient authority to
restore or create objects, and a compatible tape device. The images were
validated on V1R1. Other releases and hardware configurations may need
additional testing.

**`TAPDEV` is a placeholder in all commands below.** Replace it with the
actual tape device name on your AS/400, such as `TAP01`, `TAP02` or a
locally assigned name. For example, with a device named `TAP01`, use
`DEV(TAP01)`, `FROMDEV(TAP01)` and `PARM('TAP01')`.
See [choosing a tape device](../INSTALL.md#choose-your-tape-device).
Keep the supplied volume label and sequence numbers unchanged. Verify the
image against the checksums below and mount it read-only where supported.

## Install the compiled runtime

Use a system with `SANTA400` absent. Confirm with
`CHKOBJ OBJ(QSYS/SANTA400) OBJTYPE(*LIB)` before restoring. Mount
[`media/santa400-runtime.tap`](media/santa400-runtime.tap) read-only on
your chosen tape device and enter:

```cl
RSTLIB SAVLIB(SANTA400) DEV(TAPDEV) VOL(SNTA40) SEQNBR(1) ENDOPT(*REWIND)
CALL PGM(SANTA400/SANTA400)
```

This path restores compiled objects and runs them directly. The restore
contains the library object, two programs, display and artwork files, and
the installed DDS, COBOL and CL source members in `SANTSRC`.

## Install from source

Requires OPM COBOL/400, CL and DDS creation authority, and a system with
`SANTA400` absent. Mount [`media/santa400-source.tap`](media/santa400-source.tap)
on your chosen tape device, then run these commands in the same Command Entry job. Replace `TAPDEV` in both `CPYFRMTAP` and the installer parameter:

```cl
CRTSRCPF FILE(QTEMP/SANTABOOT) RCDLEN(92)
ADDPFM FILE(QTEMP/SANTABOOT) MBR(SANTAIN)
CPYFRMTAP QSYSTAP QTEMP/SANTABOOT FROMSEQNBR(1) FROMLABEL(SANTAIN) TOMBR(SANTAIN) FROMDEV(TAPDEV) FROMREELS(*SL) MBROPT(*REPLACE) NBRRCDS(58)
CRTCLPGM PGM(QTEMP/SANTAIN) SRCFILE(QTEMP/SANTABOOT)
CALL PGM(QTEMP/SANTAIN) PARM('TAPDEV')
CALL PGM(SANTA400/SANTA400)
```

Wait for `SANTA/400 INSTALL COMPLETE` before launching. The installer
checks for an existing library and for the compiler before creating
anything. If compilation fails, the job log identifies the step.

Both images use standard-labeled SIMH `.tap` media. On ZuluSCSI firmware
that supports sequential tape images, copy the desired image using a name
such as `TP6-santa400-runtime.tap`, where `6` is the configured SCSI ID.
Use the corresponding OS/400 tape device in the commands. The physical
9404-B10 and ZuluSCSI playback remain untested. [ZuluSCSI tape image naming](https://github.com/zuluscsi/zuluscsi-firmware#file-extensions)

## Build the media

With Python 3.9 or later, run from the repository root:

```sh
python3 santa/scenes.py
python3 santa/build_tape.py /tmp/santa-source.tap
cmp /tmp/santa-source.tap santa/media/santa400-source.tap
```

`scenes.py` supplies the same 78 × 22 artwork to the browser and the tape
builder. DDS adds the two screen margins and the header and footer. The
builder writes 80-byte CP037 records in SIMH framing and verifies their
labels, counts and payloads. The source tape sequences are SANTAIN 58,
SANTAD 31, SANTAFRM 38, SANTA400 44 and SCENES 1,936 records.

To produce another native compiled tape, exit Santa/400 on the build
system and mount a new writable compatible tape or SIMH tape image.
Use your tape-image system's documented procedure to create an empty
writable cartridge. Never initialize the distributed installation images.
Replace `TAPDEV` with your actual OS/400 tape device name and enter:

```cl
INZTAP DEV(TAPDEV) NEWVOL(SNTA40) CHECK(*NO)
SAVLIB LIB(SANTA400) DEV(TAPDEV) VOL(SNTA40) SEQNBR(*END) ENDOPT(*REWIND)
```

If using a tape-image system, export the completed image after the save finishes. OS/400
includes save metadata in the image, so a new native save can differ in
its checksum.

| Tape | Bytes | SHA-256 |
| --- | ---: | --- |
| `santa400-source.tap` | 171,016 | `c53813307147696a01592a5ad5cdfa87cae7b6d16170a8c9d2f29c06bdeae196` |
| `santa400-runtime.tap` | 270,880 | `2a22b5a60e546ddc109f8db187718ac74a0cb3ef68b12b712dc64607c1b6e731` |

## Validation

- **Host:** A clean rebuild matched the source tape byte for byte. Headless
  Chrome ran the preview, and the flight, delivery and greeting scenes
  were visually checked. The runtime tape's volume and library labels,
  SIMH framing, four tape marks and 11 data blocks were verified.
- **Native OS/400 V1R1:** The feasibility program confirmed timed
  workstation writes and F3. The full source installer compiled the
  program on a disposable 16 MB B10-model guest. With the final artwork
  mounted, the native trace matched the browser frame data for all 88
  frames and the transition back to the IPL. The median interval was
  1.064 seconds. F3 returned to Command Entry.
- **Runtime restore:** A second clean V1R1 guest restored all six objects,
  started the animation, advanced through the first IPL messages, and
  exited on F3. The restore and launch sequence invoked no compiler.
- **Physical B10:** Hardware timing, CRT flicker and CPU utilization have
  yet to be measured. No preserved disk image or installed games system
  was used for the test.

This project follows the fixed-format source and labeled-media techniques
used in [Retro AS/400 Games](../README.md). The native
timing relies on the display file's WAITRCD setting and the CL WAIT command.
[IBM WAIT command reference](https://www.ibm.com/docs/en/i/7.6.0?topic=w-wait)
