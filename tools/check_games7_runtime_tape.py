#!/usr/bin/env python3
"""Check the SIMH frames and standard labels of the v0.7 SAVLIB tape."""
import argparse
from hashlib import sha256
from pathlib import Path
from struct import Struct


LIBRARIES = ("GAMES", "ADVENT", "ZMAC400", "WANDER", "ROCH400")
VOLUME = "GM07RT"
WORD = Struct("<I")


def frames(tape):
    offset = 0
    while offset < len(tape):
        if offset + WORD.size > len(tape):
            raise ValueError("Truncated SIMH frame header")
        size, = WORD.unpack_from(tape, offset)
        offset += WORD.size
        if size == 0:
            yield b""
            continue
        trailer = offset + size + (size % 2)
        if trailer + WORD.size > len(tape) or WORD.unpack_from(tape, trailer) != (size,):
            raise ValueError("Truncated or mismatched SIMH frame")
        yield tape[offset:offset + size]
        offset = trailer + WORD.size


def verify(tape):
    records = iter(frames(tape))

    def label(prefix):
        record = next(records)
        text = record.decode("cp037")
        if len(record) != 80 or not text.startswith(prefix):
            raise ValueError(f"Expected {prefix} label")
        return text

    def mark():
        if next(records) != b"":
            raise ValueError("Expected tape mark")

    label("VOL1" + VOLUME)
    for seq, library in enumerate(LIBRARIES, 1):
        header = label(f"HDR1{library:<17}{VOLUME}0001{seq:04}")
        layout = label("HDR2U")
        limit = int(layout[5:10])
        mark()
        blocks = 0
        for block in records:
            if not block:
                break
            if len(block) > limit:
                raise ValueError(f"Data block exceeds label limit in {library}")
            blocks += 1
        trailer = label("EOF1")
        if not blocks or trailer[4:41] != header[4:41] or int(trailer[54:60]) != blocks:
            raise ValueError(f"Library or data block count mismatch in {library}")
        if label("EOF2")[4:] != layout[4:]:
            raise ValueError(f"Record format mismatch in {library}")
        mark()
        print(f"{seq} {library} {blocks} data blocks")
    mark()
    if next(records, None) is not None:
        raise ValueError("Unexpected data after the final tape mark")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tape", type=Path)
    args = parser.parse_args()
    tape = args.tape.read_bytes()
    try:
        verify(tape)
    except StopIteration:
        parser.error("Unexpected end of tape")
    except ValueError as error:
        parser.error(str(error))
    print(f"{len(tape)} bytes; SHA-256 {sha256(tape).hexdigest()}")


if __name__ == "__main__":
    main()
