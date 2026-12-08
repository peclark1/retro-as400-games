#!/usr/bin/env python3
"""Reproduce the standard-labeled SIMH tape tested on OS/400 V1R1."""
import argparse
import hashlib
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MEMBERS = ('HELLO400', 'TICTAC', 'STREK400', 'ROCHESTER')
RECORD, BLOCK = 80, 2560
VOLUME, OWNER = 'SOURCE', 'AS400GAMES'
# Synthetic creation date, fixed to reproduce the tested image.
CREATED = '88001'


def label(text):
    if len(text) > 80:
        raise ValueError('Label too long')
    return text.ljust(80).encode('cp037')


def frame(data):
    word = struct.pack('<I', len(data))
    return word + data + (b'\0' if len(data) % 2 else b'') + word


MARK = b'\0' * 4


def source_records(path):
    lines = path.read_text(encoding='ascii').splitlines()
    if not lines or any(len(s) > 80 or any(not 32 <= ord(c) <= 126 for c in s) for s in lines):
        raise ValueError(f'{path}: empty, overlong or non-printable source')
    return b''.join(s.ljust(RECORD).encode('cp037') for s in lines)


def build(paths):
    tape = bytearray(frame(label(f'VOL1{VOLUME:<6}0{"":26}{OWNER:<14}')))
    for seq, path in enumerate(paths, 1):
        payload = source_records(path)
        blocks = [payload[i:i+BLOCK] for i in range(0, len(payload), BLOCK)]
        name = path.stem
        if len(name) > 10 or not name.isascii() or not name.isalnum():
            raise ValueError(f'Unsupported member name: {name}')
        def header(tag, count):
            return label(f'{tag}{name:<17}{VOLUME:<6}0001{seq:04}000100{CREATED:>6}{"99999":>6}0{count:06}{OWNER:<13}')
        tape.extend(frame(header('HDR1', 0)))
        tape.extend(frame(label(f'HDR2F{BLOCK:05}{RECORD:05}30')))
        tape.extend(MARK)
        for block in blocks:
            tape.extend(frame(block))
        tape.extend(MARK)
        tape.extend(frame(header('EOF1', len(blocks))))
        tape.extend(frame(label(f'EOF2F{BLOCK:05}{RECORD:05}30')))
        tape.extend(MARK)
    tape.extend(MARK)
    return bytes(tape)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    paths = [ROOT / 'src' / (m + '.cbl') for m in MEMBERS]
    data = build(paths)
    with args.output.open('xb') as out:
        out.write(data)
    print(f'{args.output}: {len(data)} bytes; SHA-256 {hashlib.sha256(data).hexdigest()}')


if __name__ == '__main__':
    main()
