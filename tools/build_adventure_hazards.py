#!/usr/bin/env python3
"""Build the hazards Adventure candidate from local historical data."""
import argparse
import hashlib
from pathlib import Path
from build_adventure_probe import parse, ROOT, build
from build_adventure_nav import core_records


def object_records(sections):
    rows = []
    obj = None
    for line in sections[5]:
        key, payload = line.split(None, 1)
        key = int(key)
        if 0 < key < 100:
            obj, state = key, 9999
        else:
            state, rest = divmod(key, 100)
            if obj is None or rest:
                raise ValueError("Invalid object description state")
        if payload.startswith(">$<"):
            continue
        for i in range(0, max(1, len(payload)), 63):
            chunk = payload[i:i+63]
            rec = f"P{obj:04}{state:04}00000000{chunk:<63}"
            if len(rec) != 80 or any(not 32 <= ord(c) <= 126 for c in rec):
                raise ValueError("Invalid object description")
            rows.append(rec)
    if len(rows) != 154:
        raise ValueError("Unexpected object text count")
    return rows


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    sections = parse(args.database.read_bytes())
    rows = core_records(sections) + object_records(sections)
    if len(rows) != 2323:
        raise ValueError("Unexpected total")
    args.output.mkdir(parents=True, exist_ok=False)
    data = args.output / "CAVEOBJ.dat"
    data.write_text("".join(r + "\n" for r in rows), encoding="ascii")
    tape = build([ROOT / "adventure/CAVEHAZ.cbl", data])
    path = args.output / "adventure-hazards.tap"
    path.write_bytes(tape)
    print(f"{len(rows)} core records; {len(tape)} tape bytes")
    print("SHA256", hashlib.sha256(tape).hexdigest())


if __name__ == "__main__":
    main()
