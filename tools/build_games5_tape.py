#!/usr/bin/env python3
"""Build the GAMES4 v0.5 menu update or complete fresh-install tape."""
import argparse
import hashlib
import json
import struct
from pathlib import Path
from tempfile import TemporaryDirectory

from build_source_tape import ROOT, build, source_records
from build_adventure_probe import parse
from build_adventure_full import full_records
from build_zmachine_tape import write_story

MANIFEST = json.loads((ROOT / "v05/manifest.json").read_text())


def verify_tape(tape, paths):
    """Check framing, labels, sequence and every CP037 payload byte."""
    pos = 0

    def frame():
        nonlocal pos
        n, = struct.unpack_from("<I", tape, pos)
        pos += 4
        if not n:
            return b""
        value = tape[pos:pos+n]
        pos += n + (n & 1)
        end, = struct.unpack_from("<I", tape, pos)
        pos += 4
        if end != n or len(value) != n:
            raise ValueError("Bad SIMH frame")
        return value

    def label(tag):
        value = frame().decode("cp037")
        if len(value) != 80 or not value.startswith(tag):
            raise ValueError("Bad label: " + tag)
        return value

    if label("VOL1")[4:10] != "SOURCE":
        raise ValueError("Wrong volume")
    for seq, path in enumerate(paths, 1):
        expected = source_records(path)
        h = label("HDR1")
        if h[4:21].strip() != path.stem or int(h[31:35]) != seq:
            raise ValueError("Wrong tape member or sequence")
        label("HDR2F0256000080")
        if frame():
            raise ValueError("Missing header mark")
        blocks = []
        while True:
            data = frame()
            if not data:
                break
            if len(data) > 2560 or len(data) % 80:
                raise ValueError("Bad record framing")
            blocks.append(data)
        if b"".join(blocks) != expected:
            raise ValueError("Payload mismatch")
        e = label("EOF1")
        if e[4:21].strip() != path.stem or int(e[54:60]) != len(blocks):
            raise ValueError("Bad EOF label")
        label("EOF2F0256000080")
        if frame():
            raise ValueError("Missing EOF mark")
    if frame() or pos != len(tape):
        raise ValueError("Bad final tape mark")


def extract_wander(temp):
    """Reuse the exact published Wander tape, not the unfiltered COBOL."""
    config = MANIFEST["wander"]
    tape = (ROOT / config["tape"]).read_bytes()
    blob = hashlib.sha1(b"blob " + str(len(tape)).encode() +
                        b"\0" + tape).hexdigest()
    if blob != config["git_blob"]:
        raise ValueError("Wander tape differs from the pinned tested image")
    pos = 0

    def frame():
        nonlocal pos
        n, = struct.unpack_from("<I", tape, pos)
        pos += 4
        if n == 0:
            return b""
        if n > 2560:
            raise ValueError("Invalid Wander tape frame")
        value = tape[pos:pos+n]
        pos += n + (n & 1)
        end, = struct.unpack_from("<I", tape, pos)
        pos += 4
        if n != end or len(value) != n:
            raise ValueError("Invalid Wander tape framing")
        return value

    def label(tag):
        value = frame().decode("cp037")
        if len(value) != 80 or not value.startswith(tag):
            raise ValueError("Invalid Wander tape label")
        return value

    if label("VOL1")[4:10] != "SOURCE":
        raise ValueError("Wrong Wander volume")
    paths = []
    for seq, (filename, count) in enumerate(config["members"], 1):
        path = temp / filename
        h = label("HDR1")
        if h[4:21].strip() != path.stem or int(h[31:35]) != seq:
            raise ValueError("Wrong Wander member")
        label("HDR2F0256000080")
        if frame():
            raise ValueError("Missing Wander header mark")
        blocks = []
        while True:
            data = frame()
            if not data:
                break
            if len(data) % 80:
                raise ValueError("Invalid Wander data block")
            blocks.append(data)
        e = label("EOF1")
        if e[4:21].strip() != path.stem or int(e[54:60]) != len(blocks):
            raise ValueError("Invalid Wander EOF")
        label("EOF2F0256000080")
        if frame():
            raise ValueError("Missing Wander EOF mark")
        data = b"".join(blocks)
        if len(data) != count * 80:
            raise ValueError("Wrong Wander record count")
        rows = [data[i:i+80].decode("cp037").rstrip(" ")
                for i in range(0, len(data), 80)]
        path.write_text("\n".join(rows) + "\n", encoding="ascii")
        if source_records(path) != data:
            raise ValueError("Wander record roundtrip failed")
        paths.append(path)
    if frame() or pos != len(tape):
        raise ValueError("Invalid Wander end of tape")
    verify_tape(tape, paths)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("mode", choices=["menu", "fresh"])
    p.add_argument("output", type=Path)
    p.add_argument("--glorkz", type=Path, default=ROOT / "adventure/data/glorkz",
                   help="Override the bundled Adventure database")
    p.add_argument("--stories-dir", type=Path, default=ROOT / "zmachine/stories",
                   help="Override the bundled Zork story directory")
    args = p.parse_args()
    config = MANIFEST[args.mode]
    with TemporaryDirectory() as tmp:
        temp = Path(tmp)
        if args.mode == "fresh":
            extract_wander(temp)
            rows = full_records(parse(args.glorkz.read_bytes()))
            (temp / "CAVEALL.dat").write_text(
                "\n".join(rows) + "\n", encoding="ascii")
            for story in MANIFEST["stories"]:
                data = (args.stories_dir / story["file"]).read_bytes()
                if hashlib.sha256(data).hexdigest() != story["sha256"]:
                    raise ValueError("Story checksum mismatch: " + story["file"])
                if (data[0] != 3 or int.from_bytes(data[2:4], "big")
                        != story["release"] or data[18:24].decode("ascii")
                        != story["serial"]):
                    raise ValueError("Unexpected story identity")
                write_story(temp / (story["name"] + ".dat"), data)
        bootstrap = ROOT / config["bootstrap"]
        paths = [bootstrap]
        for path, n, dest in config["members"]:
            paths.append(temp / path[1:] if path.startswith("@") else ROOT / path)
        counts = [config["records"]] + [e[1] for e in config["members"]]
        for path, expected in zip(paths, counts):
            lines = path.read_text(encoding="ascii").splitlines()
            width = 80 if path.suffix == ".dat" else 72
            if len(lines) != expected or any(len(l) > width for l in lines):
                raise ValueError("Manifest mismatch: " + str(path))
        tape = build(paths)
        verify_tape(tape, paths)
        with args.output.open("xb") as out:
            out.write(tape)
        for seq, (path, n) in enumerate(zip(paths, counts), 1):
            print(seq, path.stem, n)
        print(f"{len(tape)} bytes; SHA256 {hashlib.sha256(tape).hexdigest()}")


if __name__ == "__main__":
    main()
