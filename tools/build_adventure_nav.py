#!/usr/bin/env python3
"""Build the Adventure navigation milestone using a locally obtained glorkz."""
import argparse
import hashlib
from pathlib import Path
from build_adventure_probe import parse, travel_table, ROOT, build

EXPECTED = {"D": 464, "M": 470, "T": 741, "V": 299, "O": 55, "F": 140}


def core_records(sections):
    records = []

    def emit(kind, a, b=0, c=0, d=0, payload=""):
        rec = f"{kind}{a:04}{b:04}{c:04}{d:04}{payload:<63}"
        if len(rec) != 80 or any(not 32 <= ord(x) <= 126 for x in rec):
            raise ValueError("Invalid core record")
        records.append(rec)

    for kind, section in (("D", 1), ("M", 6)):
        for row in sections[section]:
            key, payload = row.split(None, 1)
            if payload == ">$<":
                continue
            for pos in range(0, max(1, len(payload)), 63):
                emit(kind, int(key), payload=payload[pos:pos+63])

    travel = travel_table(sections)
    for t in travel:
        emit("T", t["location"], t["verb"], t["condition"],
             t["destination"])
    for row in sections[4]:
        code, word, *_ = row.split()
        if len(word) > 5:
            raise ValueError("Vocabulary width")
        emit("V", int(code), payload=word.upper())
    for row in sections[7]:
        obj, place, *fixed = map(int, row.split())
        fix = fixed[0] if fixed else 0
        emit("O", obj, place, 9999 if fix == -1 else fix)
    flags = [0] * 141
    for row in sections[9]:
        bit, *locations = map(int, row.split())
        for loc in locations:
            flags[loc] |= 1 << bit
    first = {}
    for t in travel:
        first.setdefault(t["location"], t["verb"])
    for loc in range(1, 141):
        emit("F", loc, 2 if first.get(loc) == 1 else flags[loc])
    counts = {kind: sum(r.startswith(kind) for r in records)
              for kind in EXPECTED}
    if counts != EXPECTED:
        raise ValueError(f"Unexpected table counts: {counts}")
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    records = core_records(parse(args.database.read_bytes()))
    args.output.mkdir(parents=True, exist_ok=False)
    data = args.output / "CAVECORE.dat"
    data.write_text("".join(r + "\n" for r in records), encoding="ascii")
    tape = build([ROOT / "adventure/CAVENAV.cbl", data])
    path = args.output / "adventure-nav.tap"
    path.write_bytes(tape)
    print(f"{len(records)} core records; {len(tape)} tape bytes")
    print("SHA256", hashlib.sha256(tape).hexdigest())


if __name__ == "__main__":
    main()
