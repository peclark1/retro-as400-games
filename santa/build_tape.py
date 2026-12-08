#!/usr/bin/env python3
"""Build and check a standard-labeled CP037 source tape for Santa/400."""
import argparse
import hashlib
import re
import struct
from pathlib import Path

WORD = struct.Struct("<I")
MARK = WORD.pack(0)
VOLUME = "SANTA"
RECORD = 80
BLOCK = 2560


def frame(data):
    count = WORD.pack(len(data))
    return count + data + bytes(len(data) % 2) + count


def label(text):
    return frame(text.ljust(RECORD).encode("cp037"))


def build(members):
    tape = bytearray(label(f"VOL1{VOLUME:<6}0"))
    for sequence, (name, records) in enumerate(members, 1):
        blocks = [records[start:start + BLOCK]
                  for start in range(0, len(records), BLOCK)]
        identity = f"{name:<17}{VOLUME:<6}0001{sequence:04}000100 88001 999990"
        tape += label(f"HDR1{identity}000000SANTA400")
        tape += label("HDR2F025600008030") + MARK
        for block in blocks:
            tape += frame(block)
        tape += MARK + label(f"EOF1{identity}{len(blocks):06}SANTA400")
        tape += label("EOF2F025600008030") + MARK
    return bytes(tape + MARK)


def verify(tape, members):
    """Read back the labels, framing and exact record payload independently."""
    offset = 0

    def read():
        nonlocal offset
        length, = WORD.unpack_from(tape, offset)
        offset += WORD.size
        if not length:
            return b""
        data = tape[offset:offset + length]
        offset += length + length % 2
        trailer, = WORD.unpack_from(tape, offset)
        offset += WORD.size
        if length != trailer or len(data) != length:
            raise ValueError("Invalid SIMH frame")
        return data

    def check(condition):
        if not condition:
            raise ValueError("Unexpected tape label, record payload or tape mark")

    check(read().decode("cp037")[:10] == f"VOL1{VOLUME:<6}")
    for sequence, (name, expected) in enumerate(members, 1):
        header = read().decode("cp037")
        check(header.startswith(f"HDR1{name:<17}{VOLUME:<6}0001{sequence:04}"))
        check(read().startswith("HDR2F0256000080".encode("cp037")) and not read())
        blocks = []
        while (block := read()):
            check(len(block) % RECORD == 0 and len(block) <= BLOCK)
            blocks.append(block)
        check(b"".join(blocks) == expected)
        trailer = read().decode("cp037")
        check(trailer[:4] == "EOF1" and trailer[4:41] == header[4:41])
        check(int(trailer[54:60]) == len(blocks))
        check(read().startswith("EOF2F0256000080".encode("cp037")) and not read())
    check(not read() and offset == len(tape))


def records(lines, width):
    rows = []
    for line in lines:
        if len(line) > width or any(not 32 <= ord(c) <= 126 for c in line):
            raise ValueError(f"Invalid fixed record: {line!r}")
        rows.append(line.ljust(RECORD).encode("cp037"))
    return b"".join(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    from scenes import HEIGHT, WIDTH, make_frames

    native = Path(__file__).resolve().parent / "native"
    names = ("SANTAIN.cl", "SANTAD.dds", "SANTAFRM.cbl", "SANTA400.cl")
    members = [(Path(name).stem,
                records((native / name).read_text("ascii").splitlines(), 72))
               for name in names]
    frames = make_frames()
    if any(len(rows) != HEIGHT or any(len(row) != WIDTH for row in rows)
           for _, rows in frames):
        raise ValueError("Artwork does not match the workstation frame size")
    members.append(("SCENES", records((row for _, rows in frames
                                       for row in rows), WIDTH)))
    counts = [len(payload) // RECORD for _, payload in members]
    installer = (native / "SANTAIN.cl").read_text("ascii")
    imports = [int(value) for value in re.findall(r"NBRRCDS\((\d+)\)", installer)]
    player = (native / "SANTA400.cl").read_text("ascii")
    if imports != counts[1:] or f"VALUE({counts[-1]})" not in player:
        raise ValueError("Native import or player row count differs from the tape")
    for index, (name, _) in enumerate(members, 1):
        print(index, name, counts[index - 1])
    tape = build(members)
    verify(tape, members)
    args.output.write_bytes(tape)
    print(f"{len(tape)} bytes, SHA-256 {hashlib.sha256(tape).hexdigest()}")


if __name__ == "__main__":
    main()
