#!/usr/bin/env python3
"""Build the v0.6 menu update or a v0.6/v0.7 fresh-install tape.

v0.6 is v0.5 with option 8 running the completed Adventure/400 (adventure/game):
the fresh tape adds its five members (ADVENTCL, ADVENTCMD, ADVENTD, ADVENT, CAVEDB)
after the unchanged v0.5 members; the menu tape replaces GAMES4 only, for systems
that already have v0.5 and the standalone Adventure/400 install.  The v0.5 builder,
manifest and tapes are untouched.  The fresh tape needs the reference build
(adventure/game/reference/build_reference.sh) for the CAVEDB database.
"""
import argparse
import hashlib
import json
import re
import runpy
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

from build_source_tape import ROOT, build
from build_adventure_probe import parse
from build_adventure_full import full_records
from build_zmachine_tape import write_story
from build_games5_tape import extract_wander, verify_tape

MANIFEST = json.loads((ROOT / "v06/manifest.json").read_text())
GAME = ROOT / "adventure/game"


def adventure400(temp, dump):
    """The AS/400 variant of ADVENT.cbl and the CAVEDB database."""
    subprocess.run([sys.executable, str(GAME / "tools/advent_build.py"), "--out",
                    str(temp / "advbuild")], check=True, stdout=subprocess.DEVNULL)
    (temp / "ADVENT.cbl").write_text((temp / "advbuild/as400/ADVENT.cbl").read_text())
    subprocess.run([sys.executable, str(GAME / "tools/advent_db.py"), str(dump), "-o",
                    str(temp / "CAVEDB.txt")], check=True, stdout=subprocess.DEVNULL)


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("mode", choices=["menu", "fresh"])
    p.add_argument("output", type=Path)
    p.add_argument("--release", choices=["v06", "v07"], default="v06")
    p.add_argument("--glorkz", type=Path, default=ROOT / "adventure/data/glorkz")
    p.add_argument("--stories-dir", type=Path, default=ROOT / "zmachine/stories")
    p.add_argument("--dump", type=Path, default=GAME / "build/reference/db.dump",
                   help="reference database export (reference/build_reference.sh)")
    args = p.parse_args()
    config = MANIFEST[args.mode]
    if args.release == "v07":
        if args.mode != "fresh":
            p.error("For the v0.7 menu update, use build_menu_help_tape.py")
        config = json.loads((ROOT / "v07/fresh-manifest.json").read_text())
        base = json.loads((ROOT / config["members_from"]).read_text())
        config["members"] = base["fresh"]["members"] + config["members"]
    with TemporaryDirectory() as tmp:
        temp = Path(tmp)
        if args.mode == "fresh":
            extract_wander(temp)
            rows = full_records(parse(args.glorkz.read_bytes()))
            (temp / "CAVEALL.dat").write_text("\n".join(rows) + "\n", encoding="ascii")
            for story in MANIFEST["stories"]:
                data = (args.stories_dir / story["file"]).read_bytes()
                if hashlib.sha256(data).hexdigest() != story["sha256"]:
                    raise ValueError("Story checksum mismatch: " + story["file"])
                write_story(temp / (story["name"] + ".dat"), data)
            adventure400(temp, args.dump)
        if args.release == "v07":
            source = runpy.run_path(str(ROOT / "rochester/generate.py"))["generate"]()
            source = source.replace("PROGRAM-ID. ROCH3.", "PROGRAM-ID. ROCH3G.")
            (temp / "ROCH3G.cbl").write_text(source, encoding="ascii")
            verify_installer(config)
        paths = [ROOT / config["bootstrap"]]
        for path, n, dest in config["members"]:
            paths.append(temp / path[1:] if path.startswith("@") else ROOT / path)
        counts = [config["records"]] + [e[1] for e in config["members"]]
        for path, expected in zip(paths, counts):
            lines = path.read_text(encoding="ascii").splitlines()
            width = 80 if path.suffix in (".dat", ".txt") else 72
            if len(lines) != expected or any(len(l) > width for l in lines):
                raise ValueError(f"Manifest mismatch: {path} has {len(lines)} records")
        tape = build(paths)
        verify_tape(tape, paths)
        with args.output.open("xb") as out:
            out.write(tape)
        for seq, (path, n) in enumerate(zip(paths, counts), 1):
            print(seq, path.stem, n)
        print(f"{len(tape)} bytes; SHA256 {hashlib.sha256(tape).hexdigest()}")


def verify_installer(config):
    """Check every CPYFRMTAP against the manifest used to write the tape."""
    source = (ROOT / config["bootstrap"]).read_text(encoding="ascii")
    commands = re.sub(r"\+\n *", "", source).splitlines()
    imports = [line for line in commands if line.strip().startswith("CPYFRMTAP ")]
    if len(imports) != len(config["members"]):
        raise ValueError("Installer and manifest have different import counts")
    for seq, (command, entry) in enumerate(zip(imports, config["members"]), 2):
        path, count, destination = entry
        name = Path(path).stem.lstrip("@")
        expected = [f"TOFILE({destination})", f"FROMSEQNBR({seq})",
                    f"FROMLABEL({name})", f"TOMBR({name})", f"NBRRCDS({count})"]
        if any(parameter not in command.split() for parameter in expected):
            raise ValueError(f"Installer import {seq} does not match {name}")


if __name__ == "__main__":
    main()
