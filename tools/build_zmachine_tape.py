#!/usr/bin/env python3
"""Build a source tape or encode locally supplied Version 3 story files."""

import argparse
from pathlib import Path
from tempfile import TemporaryDirectory

from build_source_tape import ROOT, build

SOURCE = ROOT / "zmachine"
MEMBERS = ("ZMDISP.dds", "ZMIO.cbl", "ZM400.cbl", "ZPLAY.cl")
MAX_SIZE = 128 * 1024


def story_records(data):
    if not 64 <= len(data) <= MAX_SIZE or data[0] != 3:
        raise ValueError("Expected a raw Version 3 story file (64–131072 bytes)")
    declared = int.from_bytes(data[26:28], "big") * 2
    # Releases with sector padding can end after the logical image.
    if declared:
        if not 64 <= declared <= len(data):
            raise ValueError("Invalid story length in the Version 3 header")
        data = data[:declared]
    yield f"Z3HEX1{len(data):06d}".ljust(80)
    for start in range(0, len(data), 40):
        yield data[start:start + 40].hex().upper().ljust(80)


def write_story(path, data):
    records = list(story_records(data))
    with path.open("x", encoding="ascii", newline="\n") as output:
        output.write("\n".join(records) + "\n")
    return len(records)


def installer_source(members):
    lines = [
        "             PGM PARM(&TAPDEV)",
        "             DCL VAR(&TAPDEV) TYPE(*CHAR) LEN(10)",
        "             CRTLIB LIB(ZMAC400) TEXT('Version 3 Z-machine')",
        "             ADDLIBLE LIB(ZMAC400)",
        "             CRTSRCPF FILE(ZMAC400/ZMSRC) RCDLEN(92)",
        "             CRTPF FILE(ZMAC400/ZSTORY) RCDLEN(80) +",
        "                   MAXMBRS(*NOMAX) SIZE(*NOMAX)",
    ]
    for sequence, path in enumerate(members, 2):
        name = path.stem
        count = len(path.read_text(encoding="ascii").splitlines())
        lines.extend([
            f"             ADDPFM FILE(ZMAC400/ZMSRC) MBR({name})",
            "             CPYFRMTAP FROMFILE(QSYS/QSYSTAP) +",
            "                   TOFILE(ZMAC400/ZMSRC) +",
            f"                   FROMSEQNBR({sequence}) FROMLABEL({name}) +",
            f"                   TOMBR({name}) FROMDEV(&TAPDEV) +",
            "                   FROMREELS(*SL 1) FROMRCDLEN(80) +",
            "                   FROMBLKLEN(2560) FROMRCDBLK(*FB) +",
            "                   FROMVOL(SOURCE) FROMENDOPT(*REWIND) +",
            f"                   MBROPT(*REPLACE) NBRRCDS({count})",
        ])
    lines.extend([
        "             CRTDSPF FILE(ZMAC400/ZMDISP) SRCFILE(ZMAC400/ZMSRC)",
        "             CRTCBLPGM PGM(ZMAC400/ZMIO) SRCFILE(ZMAC400/ZMSRC) +",
        "                   OPTION(*APOST)",
        "             CRTCBLPGM PGM(ZMAC400/ZM400) SRCFILE(ZMAC400/ZMSRC) +",
        "                   OPTION(*APOST)",
        "             CRTCLPGM PGM(ZMAC400/ZPLAY) SRCFILE(ZMAC400/ZMSRC)",
        "             SNDPGMMSG MSG('Z-MACHINE/400 INSTALL COMPLETE')",
        "             ENDPGM",
    ])
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    source = commands.add_parser("source", help="COBOL and DDS source tape")
    source.add_argument("output", type=Path)
    story = commands.add_parser("story", help="encode a story for the host runner")
    story.add_argument("input", type=Path)
    story.add_argument("output", type=Path)
    tape = commands.add_parser("stories", help="labeled tape of story members")
    tape.add_argument("output", type=Path)
    tape.add_argument("stories", nargs="+", metavar="MEMBER=FILE")
    args = parser.parse_args()

    if args.command == "story":
        print(f"{write_story(args.output, args.input.read_bytes())} records")
        return
    if args.command == "source":
        members = [SOURCE / name for name in MEMBERS]
        with TemporaryDirectory() as directory:
            installer = Path(directory) / "ZMINST.cl"
            installer.write_text(installer_source(members), encoding="ascii")
            paths = [installer, *members]
            counts = []
            for path in paths:
                records = path.read_text(encoding="ascii").splitlines()
                if any(len(line) > 72 for line in records):
                    parser.error(f"{path.name} has a line beyond column 72")
                counts.append(len(records))
            with args.output.open("xb") as output:
                output.write(build(paths))
            for sequence, (path, count) in enumerate(zip(paths, counts), 1):
                print(sequence, path.stem, count)
        return

    with TemporaryDirectory() as directory:
        paths = []
        counts = []
        for entry in args.stories:
            name, separator, filename = entry.partition("=")
            if (not separator or not name.isascii() or not name.isalnum()
                    or not name[0].isalpha() or name.upper() != name
                    or len(name) > 10 or any(p.name == name for p in paths)):
                parser.error(f"Expected a unique OS/400 member name in {entry!r}")
            path = Path(directory) / name
            counts.append(write_story(path, Path(filename).read_bytes()))
            paths.append(path)
        with args.output.open("xb") as output:
            output.write(build(paths))
        for sequence, (path, count) in enumerate(zip(paths, counts), 1):
            print(sequence, path.name, count)


if __name__ == "__main__":
    main()
