#!/usr/bin/env python3
"""Compile Peter Langston's Wander worlds (.misc + .wrld) into fixed 80-byte records
for the OPM COBOL/400 runtime (WANDER.cbl).

The C engine re-reads its world files by byte address.  This compiler replays the
engine's own line reader (getlin/getpara/msglin, wand2.c) over the raw bytes, so every
description and message the engine would fetch is resolved here, once.  What the engine
does dynamically -- adding words to its vocabulary as actions are decoded, evaluating
%N result locations, msgfmt variable substitution -- is left to the runtime, in the
same order the C code does it.

Record layout (80 characters; the guest stores them in a source PF of RCDLEN 92):
  H name(10) first-rrn(6) last-rrn(6)          world directory, at the start of the file
  Z                                             end of directory
  I text(7)                                     intro paragraph (printed at start)
  P / O                                         start of pre / post action section
  V var(3) sign value(9)                        variables section entry
  D syn(1) sign iloc(5) flg(3) word(48)         words section entry
  X                                             end of .misc; location index follows
  B                                             start of a words section
  L loc(5) sign state(3) sdesc(7) ldesc(7) acts(7) base-sdesc(7) base-ldesc(7)
                                                (the last two only on base entries)
  A rk(1) sign rloc(5) rcont(1) msg(7) nf(1) ns(2)  action: rk N = number, V = %var
  F code(2) nops(1)                             action field
  G kind(1) var(1) sign num(7) word(48)         field operand: kind N number, W word
  S nwords(1)                                   word set; K records follow
  K word(48)
  U text(7)                                     an unrecognized field: print this warning
                                                each time the action is decoded
  E                                             end of an action list
  T flag(1) len(2) text(76)                     text fragment: C = line continues,
                                                N = newline follows, Z = end of text
  W                                             end of world
Text ids are relative record numbers (1-based) within the whole file.

Character conventions in words and text:
  ^   a space the engine marks with the high bit (escaped or quoted): a word separator
  ^   (in text) a tab
  %%  a literal (escaped) percent sign in text
"""
import argparse
import hashlib
import json
import sys
from pathlib import Path

HB = 0x80
NL, SP, TAB = 0x0A, 0x20, 0x09
FIELDELIM, LINEDELIM, ESCHAR, VARCHAR, DOTCHAR, ATCHAR, COMCHAR = SP, NL, 0x5C, 0x25, 0x2E, 0x40, 0x3A
MAXACTS, MAXPREACTS, MAXPOSTACTS, MAXFIELDS, MAXACTWDS = 64, 32, 100, 8, 5
MAXLOCS, MAXINDEX = 1024, 768
SPVARS = ["CUR_LOC", "PREV_LOC", "INP_W1", "INP_W2", "INP_W3", "INP_W4", "INP_W5", "INP_WC",
          "NUM_CARRY", "MAX_CARRY", "NOW_YEAR", "NOW_MONTH", "NOW_DOM", "NOW_DOW", "NOW_HOUR",
          "NOW_MIN", "NOW_SEC", "NOW_ET", "BREVITY", "LOC_VIEW", "OBJ_VIEW", "INP_N1", "INP_N2",
          "NUM_MOVES", "NUM_PLACES"]
# which(name, spvars) searches from entry 1 (wand2.c wfnd()), so the first special
# variable, CUR_LOC, is never found by name: the C engine makes "CUR_LOC" an ordinary
# word.  Kept as the original behaves (castle's "back" depends on it).
SPVAR = {n: 100 + i for i, n in enumerate(SPVARS) if i > 0}
WRDELS = {SP, SP | HB, ord(','), ord('.'), ord(';'), ord('!'), ord('?')}
FLDELS = {FIELDELIM, LINEDELIM}
RESERVED = {ord('^')}
WORDMAX = 48
LONGEST = [0]


class WorldError(Exception):
    pass


class Source:
    """A world file read the way wand2.c's getlin() reads it."""

    def __init__(self, path):
        self.path = path
        self.data = path.read_bytes()
        bad = RESERVED & set(self.data)
        if bad:
            raise WorldError(f"{path}: uses reserved characters {sorted(chr(c) for c in bad)}")

    def getlin(self, pos):
        """Return (chars, next_pos, value) -- value is getlin()'s return value."""
        d, out = self.data, []
        quote = escape = 0
        lastc = NL
        c = None
        while True:
            if pos >= len(d):
                c = None
                break
            c = d[pos]; pos += 1
            if lastc == NL and c == COMCHAR:          # comment line
                while True:
                    if pos >= len(d):
                        raise WorldError(f"{self.path}: comment runs to end of file")
                    pos += 1
                    if d[pos - 1] == NL:
                        break
                continue
            lastc = c
            if escape:
                if c == LINEDELIM:
                    c = 0
                elif c in (FIELDELIM, VARCHAR):
                    c |= HB
                elif c == ord('n'):
                    c = NL | HB
                elif c == ord('r'):
                    c = 0x0D
                elif c == ord('b'):
                    c = 0x08
                elif c == ord('t'):
                    c = TAB
                if c:
                    out.append(c)
                escape = 0
            else:
                if quote and c in (NL, SP, TAB):
                    c |= HB
                if c == LINEDELIM:
                    break
                if c == ord('"'):
                    quote ^= 1
                    continue
                if c == ESCHAR:
                    escape = 1
                    continue
                if c == TAB:
                    c = SP
                if c == SP and out and out[-1] == SP:
                    continue
                out.append(c)
            if len(out) >= 4096:
                raise WorldError(f"{self.path}: line too long at {pos}")
        value = len(out) if c is None else len(out) + 1
        return out, pos, value

    def getpara(self, pos):
        """getpara(): lines up to one starting with a field delimiter or '#'.
        Returns (chars, pos_of_terminating_line, terminating line chars, its next pos, its value)."""
        text = []
        while True:
            line, nxt, val = self.getlin(pos)
            if val > 0 and (not line or (line[0] != FIELDELIM and line[0] != ord('#'))):
                text += line + [NL]
                pos = nxt
                continue
            return text, pos, line, nxt, val

    def msglin(self, addr):
        line, _, _ = self.getlin(addr)
        isdesc = bool(line) and line[0] > SP and line[0] < 0x80
        cp = 0
        while cp < len(line):
            field, cp = movchars(line, cp)
            if isdesc:
                return line[cp:]
            if len(field) >= 2 and field[0] == ord('m') and field[1] == ord('='):
                return field[2:]
        raise WorldError(f"{self.path}: no message at {addr}")


def movchars(chars, cp, delims=FLDELS):
    """Split off the next field; returns (field, position after the delimiter)."""
    start = cp
    while cp < len(chars):
        if chars[cp] in delims:
            return chars[start:cp], cp + 1
        cp += 1
    return chars[start:cp], cp


def catoi(chars):
    """C atoi(): optional sign, then decimal digits."""
    i, neg, n = 0, False, 0
    while i < len(chars) and chars[i] in (SP, TAB):
        i += 1
    if i < len(chars) and chars[i] in (ord('-'), ord('+')):
        neg = chars[i] == ord('-'); i += 1
    while i < len(chars) and 0x30 <= chars[i] <= 0x39:
        n = n * 10 + chars[i] - 0x30; i += 1
    return -n if neg else n


def atoip(raw, i):
    num, base, neg = 0, 10, False
    while True:
        while i < len(raw) and raw[i] in (SP, TAB):
            i += 1
        if i < len(raw) and raw[i] == ord('-'):
            neg = True; i += 1
            continue
        break
    if i < len(raw) and raw[i] == ord('0'):
        base = 8; i += 1
    while i < len(raw) and 0x30 <= raw[i] <= 0x39:
        num = num * base + raw[i] - 0x30; i += 1
    return (-num if neg else num), i


def wordtext(chars, what):
    out = []
    for c in chars:
        if c in (SP | HB, TAB | HB):
            out.append('^')
        elif c >= 0x80 or c < 0x20:
            raise WorldError(f"unsupported character {c:#x} in {what} {bytes(x & 0x7f for x in chars)!r}")
        else:
            out.append(chr(c))
    s = ''.join(out)
    LONGEST[0] = max(LONGEST[0], len(s))
    if len(s) > WORDMAX:
        raise WorldError(f"{what} longer than {WORDMAX} characters: {s}")
    return s


def text_encode(chars):
    """Text for msgfmt(): returns list of lines (str); '%%' stands for an escaped '%'."""
    lines, cur = [], []
    for c in chars:
        if c in (NL, NL | HB):
            lines.append(''.join(cur)); cur = []
        elif c == VARCHAR | HB:
            cur.append('%%')
        elif c in (TAB, TAB | HB):
            cur.append('^')
        elif c & 0x7F in (0x0D, 0x08, 0x07):
            continue  # carriage return, backspace, bell: no 5250 equivalent
        else:
            c &= 0x7F
            if c < 0x20 or c > 0x7E:
                raise WorldError(f"unsupported character {c:#x} in text")
            cur.append(chr(c))
    lines.append(''.join(cur))
    return lines


def operand_atov(chars):
    """atov(): ('N', number) or ('W', word); var flag set by the caller's test of '%'."""
    if not chars:
        return 'N', 0, ''
    s = chars
    if s[0] == VARCHAR:
        s, _ = movchars(s, 1, {VARCHAR})
    if s and (0x30 <= s[0] <= 0x39 or s[0] == ord('-')):
        return 'N', catoi(s), ''
    name = bytes(x & 0x7F for x in s).decode('ascii')
    if name in SPVAR and all(x < 0x80 for x in s):
        return 'N', SPVAR[name], ''
    return 'W', 0, wordtext(s, 'operand')


class Compiler:
    def __init__(self, name, misc, wrld):
        self.name = name
        self.misc, self.wrld = Source(misc), Source(wrld)
        self.recs = []           # structural records (strings, before text placement)
        self.texts = []          # list of (lines, key)
        self.textkey = {}
        self.stats = {"actions": 0, "fields": 0, "locations": 0, "texts": 0, "words": 0}

    # ---------- text items ----------
    def text(self, chars, key):
        if key in self.textkey:
            return self.textkey[key]
        self.texts.append(text_encode(chars))
        tid = ('T', len(self.texts) - 1)
        self.textkey[key] = tid
        return tid

    def emit(self, *parts):
        self.recs.append(list(parts))

    # ---------- actions: code_act() ----------
    def code_act(self, src, line, baddr, rk_out=None):
        chars = line
        bp = 0
        while bp < len(chars) and chars[bp] in (SP, TAB):
            bp += 1
        wdbuf, bp = movchars(chars, bp)
        rloc_kind, rloc, rcont, msg = 'N', 0, 0, None
        fields = []
        first_field_end = None
        while bp < len(chars):
            f, bp = movchars(chars, bp)
            if first_field_end is None:
                first_field_end = bp - 1 if bp <= len(chars) and bp > 0 and \
                    bp - 1 < len(chars) and chars[bp - 1] in FLDELS else bp
            if f and (0x30 <= f[0] <= 0x39 or f[0] == ord('-')):
                rloc_kind, rloc = 'N', catoi(f); continue
            if f and f[0] == VARCHAR:
                rloc_kind, rloc = 'V', catoi(f[1:]); continue
            if len(f) >= 2 and f[0] == ord('m') and f[1] == ord('='):
                if msg is None:
                    msg = self.text(src.msglin(baddr), (src.path.name, 'msg', baddr))
                continue
            if f[:3] == [ord('.')] * 3:
                rcont = 1; continue
            if f[:3] == [ord(',')] * 3:
                rcont = 2; continue
            if len([x for x in fields if x[0] != '??']) >= MAXFIELDS:
                raise WorldError(f"{src.path}: too many fields at {baddr}")
            if not f:
                continue
            code = bytes(f[:2]).decode('latin-1')
            arg = f[2:]
            if code in ('o?', 'o~', 't?', 't~', 'o-', 'o+', 't-', 't+'):
                fields.append((code, self.atpair(arg)))
            elif code in ('s?', 's~', 'v?', 'v~', 'v<', 'v>', 'b?', 'b~', 'b<', 'b>',
                          's=', 's+', 's-', 'v=', 'v+', 'v-', 'v*', 'v/', 'b=', 'b+', 'b-'):
                fields.append((code, self.dotpair(arg)))
            elif code == 'c?':
                k, n, w = operand_atov(arg)
                fields.append((code, [(k, 1 if arg[:1] == [VARCHAR] else 0, n, w)]))
            elif code == 'c=':
                words = wdparse(arg)
                fields.append((code, [('W', 0, 0, wordtext(w, 'csub word')) for w in words]))
            elif code == 'w=':
                raise WorldError(f"{src.path}: w= (world change) is not supported")
            else:
                # wand1.c prints this every time the action is decoded; its `buf' then
                # ends where the first field after the words was cut off
                warn = list(b'??') + f + list(b'?? unrecognized action field in `') + \
                    chars[:first_field_end] + list(b"'.")
                fields.append(('??', self.text(warn, (src.path.name, 'warn', baddr, bp))))
                print(f"note: {src.path.name}: unrecognized field {bytes(f)!r} kept as a "
                      f"load-time warning", file=sys.stderr)
        sets = []
        rest = wdbuf
        while rest:
            one, cut = movchars(rest, 0, {ord('|')})
            rest = rest[cut:]
            sets.append([wordtext(w, 'action word') for w in wdparse(one)])
        if any(not s for s in sets):
            raise WorldError(f"{src.path}: empty word set at {baddr}")
        self.emit('A', rloc_kind, rloc, rcont, msg, len(fields), len(sets))
        for code, ops in fields:
            if code == '??':
                self.emit('U', ops)
                continue
            self.emit('F', code, len(ops))
            for op in ops:
                self.emit('G', *op)
        for s in sets:
            self.emit('S', len(s))
            for w in s:
                self.emit('K', w)
        self.stats["actions"] += 1
        self.stats["fields"] += len(fields)
        return len(sets)

    def atpair(self, arg):
        cut = None
        for i, c in enumerate(arg):
            if c == ATCHAR and not (i + 1 < len(arg) and arg[i + 1] == ATCHAR):
                cut = i; break
        s1, s2 = (arg, []) if cut is None else (arg[:cut], arg[cut + 1:])
        ops = []
        done = False
        if s1[:1] == [VARCHAR]:
            name, _ = movchars(s1, 1, {VARCHAR})
            nm = bytes(x & 0x7F for x in name).decode('ascii')
            if nm in SPVAR and all(x < 0x80 for x in name):
                ops.append(('N', 1, SPVAR[nm], ''))
                done = True
            else:
                s1 = [VARCHAR] + name   # the C code leaves "%name" to be added as a word
        if not done:
            ops.append(('W', 0, 0, wordtext(s1, 'object')))
        k, n, w = operand_atov(s2)
        ops.append((k, 1 if s2[:1] == [VARCHAR] else 0, n, w))
        return ops

    def dotpair(self, arg):
        cut = None
        for i, c in enumerate(arg):
            if c == DOTCHAR:
                cut = i; break
        s1, s2 = (arg, []) if cut is None else (arg[:cut], arg[cut + 1:])
        ops = []
        for s in (s1, s2):
            k, n, w = operand_atov(s)
            ops.append((k, 1 if s[:1] == [VARCHAR] else 0, n, w))
        return ops

    # ---------- .misc: get_files() ----------
    def compile_misc(self):
        src = self.misc
        intro, pos, buf, nxt, val = src.getpara(0)
        self.emit('I', self.text(intro, ('intro',)))
        if not buf or buf[0] != FIELDELIM:
            raise WorldError(f"{src.path}: line following intro is not a header")
        pos = nxt
        nacts = {'P': 0, 'O': 0}
        while True:
            while not buf and val > 0:
                buf, pos, val = src.getlin(pos)
            if len(buf) > 1 and buf[1] == ord('n'):
                while True:
                    buf, pos, val = src.getlin(pos)
                    if not (val and buf):
                        break
                buf, pos, val = src.getlin(pos)
                if val == 0:
                    break
            elif len(buf) > 1 and buf[1] == ord('p'):
                kind = 'P' if len(buf) > 2 and buf[2] == ord('r') else 'O'
                limit = MAXPREACTS if kind == 'P' else MAXPOSTACTS
                self.emit(kind)
                while True:
                    lbeg = pos
                    buf, pos, val = src.getlin(pos)
                    if not (val and buf):
                        break
                    nacts[kind] += self.code_act(src, buf, lbeg)
                    if nacts[kind] > limit:
                        raise WorldError(f"{src.path}: more than {limit} actions in a section")
                self.emit('E')
                buf, pos, val = src.getlin(pos)
                if val == 0:
                    break
            elif len(buf) > 2 and buf[1] == ord('v') and buf[2] == ord('a'):
                while True:
                    buf, pos, val = src.getlin(pos)
                    if not (val and buf):
                        break
                    f, cp = movchars(buf, 0)
                    i = catoi(f)
                    if i == 0 and (not f or f[0] != ord('0')):
                        nm = bytes(f).decode('latin-1')
                        if nm not in SPVAR:
                            raise WorldError(f"{src.path}: bad variable {nm}")
                        i = SPVAR[nm]
                    if i < 0 or i > 127:
                        raise WorldError(f"{src.path}: variable {i} out of range")
                    self.emit('V', i, catoi(buf[cp:]))
                buf, pos, val = src.getlin(pos)
                if val == 0:
                    break
            elif len(buf) > 1 and buf[1] == ord('w'):
                self.emit('B')
                while True:
                    buf, pos, val = src.getlin(pos)
                    if not (val and buf):
                        break
                    w, cp = movchars(buf, 0)
                    syn = catoi(buf[cp:])
                    _, cp = movchars(buf, cp)
                    iloc = catoi(buf[cp:])
                    _, cp = movchars(buf, cp)
                    flg = catoi(buf[cp:])
                    self.emit('D', 1 if syn > 0 else 0, iloc, flg, wordtext(w, 'word'))
                    self.stats["words"] += 1
                buf, pos, val = src.getlin(pos)
                if val == 0:
                    break
            else:
                raise WorldError(f"{src.path}: {bytes(buf)!r} is a header?")
        self.emit('X')

    # ---------- .wrld: index and get_loc() ----------
    def compile_wrld(self):
        src = self.wrld
        raw = src.data
        ndx = []
        addr = 0
        for line in raw.splitlines(keepends=True):
            for k in range(0, len(line), 4095):          # fgets(buf, 4096)
                chunk = line[k:k + 4095]
                if chunk[:1] == b'#' and len(chunk) > 1 and 0x30 <= chunk[1] <= 0x39:
                    loc, i = atoip(chunk, 1)
                    state = -1
                    if i < len(chunk) and chunk[i] == DOTCHAR:
                        state, _ = atoip(chunk, i + 1)
                    if loc >= MAXLOCS or loc < 0:
                        raise WorldError(f"{src.path}: location {loc} out of range")
                    ndx.append((loc, state, addr))
                addr += len(chunk)
        if len(ndx) > MAXINDEX:
            raise WorldError(f"{src.path}: too many states")
        first = {}
        for loc, state, a in ndx:
            first.setdefault((loc, state), a)

        def read_entry(loc, a):
            line, nxt, _ = src.getlin(a)
            if catoi(line[1:]) != loc:
                raise WorldError(f"{src.path}: looking for #{loc} at {a}")
            _, cp = movchars(line, 0)
            has_sdesc = cp < len(line) and SP < line[cp] < 0x80
            para, tpos, tline, tnext, tval = src.getpara(nxt)
            acts = []
            lbeg, buf, pos, val = tpos, tline, tnext, tval
            while val > 0 and buf and buf[0] == FIELDELIM:
                acts.append((buf, lbeg))
                lbeg = pos
                buf, pos, val = src.getlin(pos)
            return has_sdesc, a + 1, para, nxt, acts

        for loc, state, a in ndx:
            sd = ld = None
            st_has, st_sd, st_para, st_ld, acts = read_entry(loc, a)
            if st_has:
                sd = ('line', st_sd)
            if st_para:
                ld = ('para', st_ld, st_para)
            base = first.get((loc, -1))
            allacts = list(acts)
            if state != -1 and base is not None:
                b_has, b_sd, b_para, b_ld, b_acts = read_entry(loc, base)
                if sd is None:
                    sd = ('line', b_sd)
                if ld is None:
                    ld = ('para', b_ld, b_para)
                allacts += b_acts
            if sd is None:
                sd = ('line', 0)
            if ld is None:
                p0, *_ = src.getpara(0)
                ld = ('para', 0, p0)
            sdesc = self.text(src.msglin(sd[1]), (src.path.name, 'line', sd[1]))
            ldesc = self.text(ld[2], (src.path.name, 'para', ld[1]))
            # get_loc() for a state with no entry of its own jumps to base_case: the base
            # line and paragraph are then used even when they are empty
            if state == -1:
                fsd = self.text(src.msglin(a + 1), (src.path.name, 'line', a + 1))
                fld = self.text(st_para, (src.path.name, 'para', st_ld))
            else:
                fsd = fld = None
            self.emit('L', loc, state, sdesc, ldesc, ('ACT', len(self.recs)), fsd, fld)
            mark = len(self.recs) - 1
            n = 0
            for buf, lbeg in allacts:
                n += self.code_act(src, buf, lbeg)
            if n > MAXACTS:
                raise WorldError(f"{src.path}: more than {MAXACTS} actions at #{loc}.{state}")
            self.emit('E')
            self.recs[mark][5] = ('ACT', mark + 1)
            self.stats["locations"] += 1


def wdparse(chars):
    words, bp = [], 0
    while len(words) < MAXACTWDS:
        w, bp = movchars(chars, bp, WRDELS)
        if not w:
            break
        words.append(w)
    return words


def num(v, width):
    if v < 0 or v >= 10 ** width:
        raise WorldError(f"number {v} does not fit {width} digits")
    return f"{v:0{width}d}"


def snum(v, width):
    return ('-' if v < 0 else '+') + num(abs(v), width)


def text_records(lines):
    out = []
    for li, line in enumerate(lines):
        last = li == len(lines) - 1
        chunks = [line[i:i + 76] for i in range(0, len(line), 76)] or ['']
        # never split a '%%' pair
        fixed = []
        carry = ''
        for ch in chunks:
            ch = carry + ch
            carry = ''
            if ch.endswith('%') and (len(ch) - len(ch.rstrip('%'))) % 2 == 1 and len(ch) > 76:
                ch, carry = ch[:-1], '%'
            fixed.append(ch)
        if carry:
            fixed.append(carry)
        # re-chunk anything that grew past 76
        final = []
        for ch in fixed:
            while len(ch) > 76:
                final.append(ch[:76]); ch = ch[76:]
            final.append(ch)
        for ci, ch in enumerate(final):
            if ci < len(final) - 1:
                flag = 'C'
            else:
                flag = 'Z' if last else 'N'
            out.append(f"T{flag}{len(ch):02d}{ch}")
    return out


def assemble(worlds):
    """worlds: list of Compiler.  Returns list of 80-char records."""
    ndir = len(worlds) + 1
    blocks = []
    rrn = ndir + 1
    for w in worlds:
        # text ids: structural records first, then texts
        start = rrn
        nstruct = len(w.recs)
        tstart = start + nstruct
        tids = []
        t = tstart
        trecs = []
        for lines in w.texts:
            recs = text_records(lines)
            tids.append(t)
            t += len(recs)
            trecs += recs
        out = []
        for r in w.recs:
            out.append(render(r, start, tids))
        out += trecs
        out.append('W')
        blocks.append((w.name, start, start + len(out) - 1, out))
        rrn = start + len(out)
    recs = [f"H{name:<10}{num(s, 6)}{num(e, 6)}" for name, s, e, _ in blocks] + ['Z']
    for _, _, _, out in blocks:
        recs += out
    for r in recs:
        if len(r) > 80 or any(not 32 <= ord(c) <= 126 for c in r):
            raise WorldError(f"bad record {r!r}")
    return [r.ljust(80) for r in recs]


def render(r, start, tids):
    def tid(x):
        if x is None:
            return num(0, 7)
        assert x[0] == 'T'
        return num(tids[x[1]], 7)
    k = r[0]
    if k == 'I':
        return 'I' + tid(r[1])
    if k in ('P', 'O', 'X', 'E', 'B'):
        return k
    if k == 'V':
        return 'V' + num(r[1], 3) + snum(r[2], 9)
    if k == 'D':
        return 'D' + str(r[1]) + snum(r[2], 5) + num(r[3], 3) + r[4]
    if k == 'L':
        return ('L' + num(r[1], 5) + snum(r[2], 3) + tid(r[3]) + tid(r[4]) +
                num(start + r[5][1], 7) + tid(r[6]) + tid(r[7]))
    if k == 'A':
        return 'A' + r[1] + snum(r[2], 5) + str(r[3]) + tid(r[4]) + str(r[5]) + num(r[6], 2)
    if k == 'F':
        return 'F' + r[1] + str(r[2])
    if k == 'G':
        return 'G' + r[1] + str(r[2]) + snum(r[3], 7) + r[4]
    if k == 'S':
        return 'S' + str(r[1])
    if k == 'U':
        return 'U' + tid(r[1])
    if k == 'K':
        return 'K' + r[1]
    raise AssertionError(r)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('worlds', nargs='+', help='world base paths, e.g. path/to/a3')
    ap.add_argument('-o', '--output', type=Path, required=True, help='80-column text file')
    ap.add_argument('--host', type=Path, help='also write 92-column records for host tests')
    a = ap.parse_args()
    comps = []
    for base in a.worlds:
        b = Path(base)
        name = b.name.upper()
        if len(name) > 10:
            raise SystemExit(f"world name {name} longer than 10")
        c = Compiler(name, b.with_suffix('.misc'), b.with_suffix('.wrld'))
        c.compile_misc()
        c.compile_wrld()
        c.stats["texts"] = len(c.texts)
        comps.append(c)
        print(name, json.dumps(c.stats), file=sys.stderr)
    recs = assemble(comps)
    a.output.write_text('\n'.join(r.rstrip() for r in recs) + '\n', encoding='ascii')
    if a.host:
        a.host.write_text(''.join(f"{i:06d}000000{r}\n" for i, r in enumerate(recs, 1)),
                          encoding='ascii')
    print(f"{a.output}: {len(recs)} records; sha256 "
          f"{hashlib.sha256(a.output.read_bytes()).hexdigest()}", file=sys.stderr)


if __name__ == '__main__':
    main()
