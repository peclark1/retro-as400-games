#!/usr/bin/env python3
"""Make the AS/400 and host (GnuCOBOL) variants of ADVENT.cbl and check them.

Lines tagged 5250 or HOST in columns 1-6 belong to one variant only.  The AS/400
variant must stay inside what OS/400 V1R1's COBOL/400 compiles (observed natively,
see README): fixed format within column 72, no reference modification, no
INSPECT ... CONVERTING, no nested subscripts, no data item over 32767 bytes.
"""
import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def variant(lines, keep):
    out = []
    for n, line in enumerate(lines, 1):
        tag = line[:6].strip()
        if tag in ('5250', 'HOST'):
            if tag != keep:
                continue
            line = '      ' + line[6:]
        elif line[:6].strip():
            raise SystemExit(f"line {n}: unknown tag {line[:6]!r}")
        out.append(line.rstrip())
    return out


def check_as400(lines, name):
    problems = []
    for n, line in enumerate(lines, 1):
        if len(line) > 72:
            problems.append(f"{name}:{n}: past column 72")
        if any(not 32 <= ord(c) <= 126 for c in line):
            problems.append(f"{name}:{n}: non-printable character")
        if line[6:7] == '*':
            continue
        code = line[7:72]
        if re.search(r'\(\s*[A-Z0-9-]+\s*:\s*[A-Z0-9-]*\s*\)', code):
            problems.append(f"{name}:{n}: reference modification")
        if re.match(r'\s*01\s.*\bOCCURS\b', code):
            problems.append(f"{name}:{n}: OCCURS at level 01 (LBL0261 on V1R1)")
        if 'CONVERTING' in code:
            problems.append(f"{name}:{n}: INSPECT CONVERTING")
        if re.search(r"'", code) and '"' not in code:
            problems.append(f"{name}:{n}: apostrophe literal (V1R1 warns LBL0014)")
        for m in re.finditer(r'[A-Z][A-Z0-9-]*\(([^()]*\([^()]*\)[^()]*)\)', code):
            problems.append(f"{name}:{n}: nested subscript {m.group(0)}")
        for word in ('DROP', 'TITLE', 'DETAIL', 'LIMIT', 'FIXED', 'TALLY'):
            if re.search(r'(?<![A-Z0-9-])' + word + r'(?![A-Z0-9-])', code.split('"')[0]):
                problems.append(f"{name}:{n}: {word} is a COBOL/400 reserved word")
        for word in ('EVALUATE', 'INITIALIZE', 'CONTINUE', 'FUNCTION ', 'END-READ',
                     'END-WRITE', 'END-COMPUTE'):
            if re.search(r'\b' + word, code):
                problems.append(f"{name}:{n}: {word.strip()} (not used on V1R1)")
    return problems


TERMINAL = ('GAME-END', 'GAME-BUG', 'GAME-DONE', 'EOF-QUIT', 'DONE-CLASS')


def perform_ranges(lines, name):
    """A GO TO that leaves a PERFORMed range falls through the rest of the program:
    every paragraph that jumps to a label outside itself must be PERFORMed THRU it."""
    paras, order, cur = {}, [], None
    for line in lines:
        if line[6:7] == '*':
            continue
        m = re.match(r'       ([A-Z0-9-]+)\.\s*$', line)
        if m:
            cur = m.group(1)
            paras[cur] = []
            order.append(cur)
        elif cur:
            paras[cur].append(line[7:72])
    pos = {p: i for i, p in enumerate(order)}
    engine = {p for p in order if re.match(r'L\d+$', p)} | {'MAIN-LOGIC'}
    problems = []
    for p, body in paras.items():
        for code in body:
            for m in re.finditer(r'PERFORM ([A-Z0-9-]+)(?: THRU ([A-Z0-9-]+))?', code):
                tgt, end = m.group(1), m.group(2) or m.group(1)
                if tgt not in paras or end not in paras:
                    continue
                rng = order[pos[tgt]:pos[end] + 1]
                for q in rng:
                    for c2 in paras[q]:
                        for g in re.findall(r'GO TO ([A-Z0-9-]+)', c2):
                            if g not in rng and g not in TERMINAL and g not in engine:
                                problems.append(f"{name}: PERFORM {tgt} in {p} leaves its range "
                                                f"by GO TO {g}")
    return sorted(set(problems))


def table_sizes(lines):
    """Rough 01-level sizes for OCCURS tables (catches the 32767-byte limit)."""
    sizes, cur, stack = {}, None, []
    pic = re.compile(r'PIC (S?)([X9])\((\d+)\)|PIC (S?)([X9]+)\b')
    for line in lines:
        code = line[7:72]
        m = re.match(r'\s*(\d\d)\s+([A-Z0-9-]+)', code)
        if not m:
            continue
        level, name = int(m[1]), m[2]
        occ = re.search(r'OCCURS (\d+)', code)
        occ = int(occ[1]) if occ else 1
        if level == 1:
            cur = name
            sizes[cur] = 0
            stack = [(1, 1)]
        while stack and stack[-1][0] >= level and level != 1:
            stack.pop()
        mult = 1
        for _, o in stack:
            mult *= o
        if 'REDEFINES' in code:
            continue
        p = pic.search(code)
        if p:
            if p[2]:
                digits = int(p[3]); kind = p[2]
            else:
                digits = len(p[5]); kind = p[5][0]
            size = (digits // 2 + 1) if 'COMP-3' in code else digits
            if cur:
                sizes[cur] += size * occ * mult
        elif level != 1:
            stack.append((level, occ))
        elif occ:
            stack = [(1, occ)]
    return sizes


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--out', type=Path, default=ROOT / 'build')
    a = ap.parse_args()
    src = (ROOT / 'ADVENT.cbl').read_text(encoding='ascii').splitlines()
    a.out.mkdir(parents=True, exist_ok=True)
    as400 = variant(src, '5250')
    host = variant(src, 'HOST')
    problems = check_as400(as400, 'ADVENT.cbl') + perform_ranges(as400, 'ADVENT.cbl')
    for name, size in table_sizes(as400).items():
        if size > 32767:
            problems.append(f"ADVENT.cbl: {name} is {size} bytes (V1R1 limit 32767)")
    if problems:
        print('\n'.join(problems))
        sys.exit(1)
    (a.out / 'as400').mkdir(exist_ok=True)
    (a.out / 'host').mkdir(exist_ok=True)
    (a.out / 'as400' / 'ADVENT.cbl').write_text('\n'.join(as400) + '\n', encoding='ascii')
    (a.out / 'host' / 'ADVENT.cbl').write_text('\n'.join(host) + '\n', encoding='ascii')
    print(f"ADVENT.cbl: AS/400 variant {len(as400)} records, host variant {len(host)}; checks OK")


if __name__ == '__main__':
    main()
