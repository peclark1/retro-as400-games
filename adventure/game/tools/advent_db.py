#!/usr/bin/env python3
"""Build CAVEDB, the Adventure/400 runtime database, from the reference program's dump.

  advent_db.py DUMP -o CAVEDB.txt [--host cavedb.host]

DUMP is the output of reference/dumpdb (the NetBSD Adventure, pinned commit
051ba035c1fa, linked with dumpdb.c): every message exactly as the reference's own
speak()/pspeak() print it, and its tables as init() leaves them.  The port loads the
tables at start-up and reads the texts by relative record number when it prints them.

Records (80 characters; the guest keeps them in a source PF of RCDLEN 92):
  H ADV400DB nn           header, format version
  K name(8) sign value(9) a scalar of the reference's initial state
  A name(6) index(4) sign value(9)
                          an array element (C index) that is not zero
  T loc(3) cond(5) tloc(4) tverb(4)
                          a travel entry, in the reference's list order
  V slot(3) value(5) word(5)
                          a vocabulary hash table slot (the reference's own layout)
  D kind(1) id(3) skip sign(1) digit(1) rrn(7)
                          a text: L long, S short, R rtext, M mtext, C class,
                          P object (skip -1..9); rrn of its first fragment
  E                       end of the tables
  F flag(1) len(2) text(76)
                          a text fragment: C the line goes on, N newline, Z newline
                          and end of the text.  A tab is written as ^.
"""
import argparse
import hashlib
import sys
from pathlib import Path

VERSION = '01'
SCALARS = ('clsses hntmax maxtrs tally tally2 maxdie chloc chloc2 dflag daltlc abbnum '
           'clock1 clock2 latncy').split()
ARRAYS = ('ptxt stxt hints place prop fixed plac fixd atloc links cond abb actspk cval '
          'dloc odloc dseen hinted hintlc setbit').split()
# the object and word numbers WANDER.cbl -- ADVENT.cbl -- has as constants
MNEMONICS = dict(keys=1, lamp=2, grate=3, cage=4, rod=5, rod2=6, steps=7, bird=8, door=9,
                 pillow=10, snake=11, fissur=12, tablet=13, clam=14, oyster=15, magzin=16,
                 dwarf=17, knife=18, food=19, bottle=20, water=21, oil=22, plant=24,
                 plant2=25, axe=28, mirror=23, dragon=31, chasm=32, troll=33, troll2=34,
                 bear=35, messag=36, vend=38, batter=39, nugget=50, coins=54, chest=55,
                 eggs=56, tridnt=57, vase=58, emrald=59, pyram=60, pearl=61, rug=62,
                 chain=64, back=8, look=57, cave=67, null=21, entrnc=64, dprssn=63,
                 enter=3, pour=13, say=3, lock=6, throw=17, find=19, invent=20)


def signed(v, width):
    if abs(v) >= 10 ** width:
        raise SystemExit(f"{v} does not fit {width} digits")
    return ('-' if v < 0 else '+') + f"{abs(v):0{width}d}"


def fragments(text):
    """Text (bytes ending in LF) -> F records."""
    out = []
    lines = text.decode('ascii').split('\n')[:-1]
    for li, line in enumerate(lines):
        if '^' in line:
            raise SystemExit('^ in the text')
        line = line.replace('\t', '^')
        parts = [line[i:i + 76] for i in range(0, len(line), 76)] or ['']
        for pi, part in enumerate(parts):
            flag = 'C' if pi < len(parts) - 1 else ('Z' if li == len(lines) - 1 else 'N')
            out.append(f"F{flag}{len(part):02d}{part}")
    return out


def build(dump):
    tables, texts = [], []
    scalars, arrays, mnem = {}, [], {}
    for raw in dump.read_text(encoding='ascii').splitlines():
        p = raw.split(' ')
        if p[0] == 'TEXT':
            data = bytes.fromhex(p[4]) if len(p) > 4 and p[4] else b''
            if data:
                texts.append((p[1], int(p[2]), int(p[3]), data))
        elif p[0] == 'TRAV':
            loc, cond, tloc, tverb = map(int, p[1:])
            tables.append(f"T{loc:03d}{cond:05d}{tloc:04d}{tverb:04d}")
        elif p[0] == 'VOC':
            slot, val, word = int(p[1]), int(p[2]), p[3]
            tables.append(f"V{slot:03d}{val:05d}{word:<5}")
        elif p[0] == 'ARR':
            name, idx, val = p[1], int(p[2]), int(p[3])
            if name in ARRAYS and val != 0:
                arrays.append(f"A{name:<6}{idx:04d}{signed(val, 9)}")
        elif p[0] == 'VAR':
            if p[1] in SCALARS:
                scalars[p[1]] = int(p[2])
            else:
                mnem[p[1]] = int(p[2])
    if mnem != MNEMONICS:
        bad = {k: (mnem.get(k), v) for k, v in MNEMONICS.items() if mnem.get(k) != v}
        raise SystemExit(f"the reference's mnemonics differ from the port's: {bad}")
    head = [f"HADV400DB{VERSION}"]
    head += [f"K{n:<8}{signed(scalars[n], 9)}" for n in SCALARS]
    head += arrays
    body = head + [r for r in tables if r[0] == 'T'] + [r for r in tables if r[0] == 'V']
    ndir = len(texts)
    first = len(body) + ndir + 2          # rrn of the first fragment (after D and E)
    dirs, frags = [], []
    for kind, ident, skip, data in texts:
        dirs.append(f"D{kind}{ident:03d}{'-' if skip < 0 else '+'}{abs(skip)}{first + len(frags):07d}")
        frags += fragments(data)
    recs = body + dirs + ['E'] + frags
    for r in recs:
        if len(r) > 80 or any(not 32 <= ord(c) <= 126 for c in r):
            raise SystemExit(f"bad record {r!r}")
    return recs


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('dump', type=Path)
    ap.add_argument('-o', '--output', type=Path, required=True)
    ap.add_argument('--host', type=Path, help='also write 92-column records for host tests')
    a = ap.parse_args()
    recs = build(a.dump)
    a.output.write_text('\n'.join(r.rstrip() for r in recs) + '\n', encoding='ascii')
    if a.host:
        a.host.write_text(''.join(f"{i:06d}000000{r.ljust(80)}\n" for i, r in enumerate(recs, 1)),
                          encoding='ascii')
    counts = {}
    for r in recs:
        counts[r[0]] = counts.get(r[0], 0) + 1
    print(f"{a.output}: {len(recs)} records {counts}; sha256 "
          f"{hashlib.sha256(a.output.read_bytes()).hexdigest()}", file=sys.stderr)


if __name__ == '__main__':
    main()
