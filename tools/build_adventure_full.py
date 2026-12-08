#!/usr/bin/env python3
"""Build the first combined endgame candidate from the pinned database."""
import argparse
import hashlib
from pathlib import Path
from build_adventure_probe import parse, ROOT, build
from build_adventure_nav import core_records
from build_adventure_hazards import object_records

def full_records(sections):
    rows = core_records(sections) + object_records(sections)
    for kind, section in (("S", 2), ("R", 10)):
        for row in sections[section]:
            key, payload = row.split(None, 1)
            if payload == ">$<":
                continue
            for i in range(0, max(1, len(payload)), 63):
                rec = f"{kind}{int(key):04}000000000000{payload[i:i+63]:<63}"
                if len(rec) != 80 or any(not 32 <= ord(x) <= 126 for x in rec):
                    raise ValueError("Invalid additional text")
                rows.append(rec)
    if len(rows) != 2398:
        raise ValueError("Unexpected record count")
    return rows

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    rows = full_records(parse(args.database.read_bytes()))
    args.output.mkdir(parents=True, exist_ok=False)
    data = args.output / "CAVEALL.dat"
    data.write_text("".join(r + "\n" for r in rows), encoding="ascii")
    tape = build([ROOT / "adventure/CAVEFULL.cbl", data])
    path = args.output / "adventure-full.tap"
    path.write_bytes(tape)
    print(f"{len(rows)} data records; {len(tape)} tape bytes")
    print("SHA256", hashlib.sha256(tape).hexdigest())

if __name__ == "__main__":
    main()
