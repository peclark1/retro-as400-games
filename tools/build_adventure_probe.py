#!/usr/bin/env python3
"""Prepare historical Adventure data and a native V1R1 read probe."""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_source_tape import build

REFERENCE_BLOB = "a00d400f00c9f136920e81a98c677c7e4608baac"
COUNTS = [300,65,493,299,149,329,55,31,13,9,8,38]
NAMES = ("long descriptions", "short descriptions", "travel",
         "vocabulary", "objects", "messages", "object locations",
         "action defaults", "location flags", "class messages",
         "hints", "magic messages")


def parse(raw):
    blob = hashlib.sha1(b"blob " + str(len(raw)).encode() +
                        b"\0" + raw).hexdigest()
    if blob != REFERENCE_BLOB:
        raise ValueError("Input is not the pinned historical database")
    sections = {}
    section = None
    ended = False
    for line in raw.decode("ascii").splitlines():
        if section is None:
            if line == "0":
                ended = True
                break
            section = int(line)
            if section != len(sections) + 1:
                raise ValueError("Unexpected section order")
            sections[section] = []
        elif re.match(r"^-1(?:\s|$)", line):
            section = None
        else:
            sections[section].append(line)
    if not ended or [len(v) for v in sections.values()] != COUNTS:
        raise ValueError("Unexpected section counts or missing terminator")
    return sections


def encode_rows(sections):
    records = []
    for section, lines in sections.items():
        for row, line in enumerate(lines, 1):
            match = re.fullmatch(r"(\d+)[ \t]+(.*)", line)
            if not match:
                raise ValueError(f"Bad row {section}:{row}")
            key = int(match[1])
            payload = match[2].replace("~", "~~").replace("\t", "~t")
            chunks = [payload[i:i+66] for i in range(0, len(payload), 66)]
            for part, chunk in enumerate(chunks or [""], 1):
                rec = (f"{section:02}{key:04}{row:04}{part:02}"
                       f"{len(chunk):02}{chunk:<66}")
                if len(rec) != 80 or any(not 32 <= ord(c) <= 126 for c in rec):
                    raise ValueError("Invalid fixed record")
                # Every byte must survive host-to-guest CP037 conversion.
                if rec.encode("cp037").decode("cp037") != rec:
                    raise ValueError("Encoding failed")
                records.append(rec)
    return records


def verify_rows(records, sections):
    recovered = {}
    for rec in records:
        s, k, r, p, n = (int(rec[:2]), int(rec[2:6]), int(rec[6:10]),
                         int(rec[10:12]), int(rec[12:14]))
        parts = recovered.setdefault((s, r), [])
        if p != len(parts) + 1 or n > 66:
            raise ValueError("Invalid fragment sequence")
        parts.append((k, rec[14:14+n]))
    for s, lines in sections.items():
        for r, line in enumerate(lines, 1):
            m = re.fullmatch(r"(\d+)[ \t]+(.*)", line)
            parts = recovered.pop((s, r))
            expected = m[2].replace("~", "~~").replace("\t", "~t")
            if (any(k != int(m[1]) for k, _ in parts) or
                    "".join(t for _, t in parts) != expected):
                raise ValueError("Record roundtrip mismatch")
    if recovered:
        raise ValueError("Extra records")


def travel_table(sections):
    result = []
    for line in sections[3]:
        loc, encoded, *verbs = map(int, line.split())
        condition, destination = divmod(encoded, 1000)
        for verb in verbs:
            result.append(dict(location=loc, verb=verb,
                               condition=condition, destination=destination))
    if len(result) != 741:
        raise ValueError("Unexpected travel alternative count")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("database", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    raw = args.database.read_bytes()
    sections = parse(raw)
    records = encode_rows(sections)
    verify_rows(records, sections)
    travel = travel_table(sections)
    args.output.mkdir(parents=True, exist_ok=False)
    data = args.output / "CAVEDATA.dat"
    data.write_text("".join(r + "\n" for r in records), encoding="ascii")
    (args.output / "cave.json").write_text(json.dumps(
        {"reference_blob": REFERENCE_BLOB, "sections": sections,
         "travel": travel}, indent=2) + "\n", encoding="ascii")
    tape = build([ROOT / "adventure/CAVEPROBE.cbl", data])
    path = args.output / "adventure-data-probe.tap"
    path.write_bytes(tape)
    print(f"{sum(COUNTS)} source rows, {len(records)} fixed records")
    print(f"{len(travel)} travel alternatives")
    for i, (name, count) in enumerate(zip(NAMES, COUNTS), 1):
        print(f"{i:02} {count:4} {name}")
    print(f"{path}: {len(tape)} bytes; SHA256 {hashlib.sha256(tape).hexdigest()}")


if __name__ == "__main__":
    main()
