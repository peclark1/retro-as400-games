#!/usr/bin/env python3
"""Build the Adventure/400 source installation tape (standard labeled SIMH .tap).

  build_advent_tape.py OUTPUT.tap [--work DIR] [--dump db.dump]

The tape holds, in order: the AINSTALL installer (CL), the ADVENTCL front end (CL),
the ADVENTURE command source, the ADVENTD display file (DDS), the ADVENT program
(COBOL/400, the AS/400 variant of ADVENT.cbl) and CAVEDB, the game database built
from adventure/data/glorkz through the reference program (reference/build_reference.sh).
AINSTALL is generated here, so its imports always match the tape; it installs into a
new ADVENT library or upgrades an existing one without touching saved games.
"""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
GAME = HERE.parent
REPO = GAME.parent.parent
sys.path.insert(0, str(REPO / 'tools'))
from build_source_tape import build, source_records  # noqa: E402  (V1R1-tested writer)

LIB = 'ADVENT'
MEMBERS = [  # (member = tape label, source file, file in the work directory)
    ('AINSTALL', 'QCLSRC', 'AINSTALL.cl'),
    ('ADVENTCL', 'QCLSRC', 'ADVENTCL.cl'),
    ('ADVENTCMD', 'QCMDSRC', 'ADVENTCMD.cmd'),
    ('ADVENTD', 'QDDSSRC', 'ADVENTD.dds'),
    ('ADVENT', 'QLBLSRC', 'ADVENT.cbl'),
    ('CAVEDB', 'CAVEDB', 'CAVEDB.txt'),
]
FILES = ('QCLSRC', 'QCMDSRC', 'QDDSSRC', 'QLBLSRC', 'CAVEDB')


def c(line):
    return '             ' + line


def installer(counts):
    s = [
        "             PGM PARM(&TAPDEV)",
        "/* AINSTALL - install or upgrade Adventure/400 from its tape. */",
        "/* A new ADVENT library is created; an existing one is        */",
        "/* upgraded: sources are replaced, programs rebuilt, and the  */",
        "/* ASAVE saved games and all other members are kept.         */",
        "             DCL VAR(&TAPDEV) TYPE(*CHAR) LEN(10)",
        "             DCL VAR(&STEP) TYPE(*CHAR) LEN(60)",
        "             DCL VAR(&MODE) TYPE(*CHAR) LEN(8)",
        "             MONMSG MSGID(CPF0000 MCH0000) EXEC(GOTO +",
        "               CMDLBL(FAILED))",
        c("CHGVAR VAR(&STEP) VALUE('Check tape device')"),
        c("CHKOBJ OBJ(QSYS/&TAPDEV) OBJTYPE(*DEVD)"),
        c("CHGVAR VAR(&STEP) VALUE('Check COBOL/400 compiler')"),
        c("CHKOBJ OBJ(QSYS/CRTCBLPGM) OBJTYPE(*CMD)"),
        c("CHGVAR VAR(&MODE) VALUE('INSTALL')"),
        c(f"CHKOBJ OBJ(QSYS/{LIB}) OBJTYPE(*LIB)"),
        c("MONMSG MSGID(CPF9801) EXEC(GOTO CMDLBL(NEWLIB))"),
        c("CHGVAR VAR(&MODE) VALUE('UPGRADE')"),
        c("GOTO CMDLBL(HAVELIB)"),
        f" NEWLIB:     CHGVAR VAR(&STEP) VALUE('Create library {LIB}')",
        c(f"CRTLIB LIB({LIB}) TEXT('Colossal Cave Adventure - +"),
        "               COBOL/400 port')",
        f" HAVELIB:    CHGVAR VAR(&STEP) VALUE('Add {LIB} to library list')",
        c(f"ADDLIBLE LIB({LIB})"),
        c("MONMSG MSGID(CPF2103)"),
    ]
    for f in FILES + ('ASAVE',):
        s += [c(f"CHGVAR VAR(&STEP) VALUE('Create file {f}')"),
              c(f"CHKOBJ OBJ({LIB}/{f}) OBJTYPE(*FILE)"),
              c(f"MONMSG MSGID(CPF9801) EXEC(CRTSRCPF FILE({LIB}/{f}) +"),
              "               RCDLEN(92))"]
    s += [c("CHGVAR VAR(&STEP) VALUE('Open ASAVE to all players')"),
          c(f"GRTOBJAUT OBJ({LIB}/ASAVE) OBJTYPE(*FILE) USER(*PUBLIC) +"),
          "               AUT(*ALL)"]
    for seq, (member, srcfile, _) in enumerate(MEMBERS, 1):
        s += [c(f"CHGVAR VAR(&STEP) VALUE('Import {member}')"),
              c(f"ADDPFM FILE({LIB}/{srcfile}) MBR({member})"),
              c("MONMSG MSGID(CPF5812 CPF7306)"),
              c(f"CPYFRMTAP FROMFILE(QSYS/QSYSTAP) TOFILE({LIB}/{srcfile}) +"),
              f"               FROMSEQNBR({seq}) FROMLABEL({member}) TOMBR({member}) +",
              "               FROMDEV(&TAPDEV) FROMREELS(*SL 1) FROMRCDLEN(80) +",
              "               FROMBLKLEN(2560) FROMRCDBLK(*FB) FROMVOL(SOURCE) +",
              f"               FROMENDOPT(*REWIND) MBROPT(*REPLACE) NBRRCDS({counts[member]})"]
    # compile into QTEMP first: an upgrade keeps the old objects until the new ones exist
    s += [
        c("CHGVAR VAR(&STEP) VALUE('Compile ADVENTD into QTEMP')"),
        c("DLTF FILE(QTEMP/ADVENTD)"),
        c("MONMSG MSGID(CPF2105)"),
        c(f"CRTDSPF FILE(QTEMP/ADVENTD) SRCFILE({LIB}/QDDSSRC) +"),
        "               SRCMBR(ADVENTD)",
        c("CHKOBJ OBJ(QTEMP/ADVENTD) OBJTYPE(*FILE)"),
        c("CHGVAR VAR(&STEP) VALUE('Compile ADVENT into QTEMP')"),
        c("DLTPGM PGM(QTEMP/ADVENT)"),
        c("MONMSG MSGID(CPF2105)"),
        c(f"CRTCBLPGM PGM(QTEMP/ADVENT) SRCFILE({LIB}/QLBLSRC) +"),
        "               SRCMBR(ADVENT)",
        c("CHKOBJ OBJ(QTEMP/ADVENT) OBJTYPE(*PGM)"),
        c("CHGVAR VAR(&STEP) VALUE('Compile ADVENTCL into QTEMP')"),
        c("DLTPGM PGM(QTEMP/ADVENTCL)"),
        c("MONMSG MSGID(CPF2105)"),
        c(f"CRTCLPGM PGM(QTEMP/ADVENTCL) SRCFILE({LIB}/QCLSRC) +"),
        "               SRCMBR(ADVENTCL)",
        c("CHKOBJ OBJ(QTEMP/ADVENTCL) OBJTYPE(*PGM)"),
        c("CHGVAR VAR(&STEP) VALUE('Replace the ADVENT objects')"),
    ]
    for obj, typ in (('ADVENTD', '*FILE'), ('ADVENT', '*PGM'), ('ADVENTCL', '*PGM')):
        dlt = 'DLTF FILE' if typ == '*FILE' else 'DLTPGM PGM'
        s += [c(f"{dlt}({LIB}/{obj})"),
              c("MONMSG MSGID(CPF2105)"),
              c(f"CRTDUPOBJ OBJ({obj}) FROMLIB(QTEMP) OBJTYPE({typ}) +"),
              f"               TOLIB({LIB})"]
    s += [
        c("CHGVAR VAR(&STEP) VALUE('Create the ADVENTURE command')"),
        c(f"DLTCMD CMD({LIB}/ADVENTURE)"),
        c("MONMSG MSGID(CPF2105)"),
        c(f"CRTCMD CMD({LIB}/ADVENTURE) PGM({LIB}/ADVENTCL) +"),
        f"               SRCFILE({LIB}/QCMDSRC) SRCMBR(ADVENTCMD)",
        c(f"CHKOBJ OBJ({LIB}/ADVENTURE) OBJTYPE(*CMD)"),
        c("IF COND(&MODE *EQ 'UPGRADE') THEN(SNDPGMMSG +"),
        "               MSG('ADVENTURE/400 UPGRADE COMPLETE. SAVES KEPT.'))",
        c("IF COND(&MODE *EQ 'INSTALL') THEN(SNDPGMMSG +"),
        "               MSG('ADVENTURE/400 INSTALL COMPLETE.'))",
        c("RETURN"),
        " FAILED:     SNDPGMMSG MSG(&STEP)",
        "             SNDPGMMSG MSG('ADVENTURE/400 INSTALL STOPPED. +",
        "               SEE JOB LOG.')",
        "             ENDPGM",
    ]
    bad = [l for l in s if len(l) > 72]
    if bad:
        raise SystemExit(f'installer line past column 72: {bad[0]!r}')
    return s


def prepare(work, dump):
    work.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(HERE / 'advent_build.py'), '--out', str(GAME / 'build')],
                   check=True)
    subprocess.run([sys.executable, str(HERE / 'advent_db.py'), str(dump), '-o',
                    str(work / 'CAVEDB.txt')], check=True)
    (work / 'ADVENT.cbl').write_text((GAME / 'build' / 'as400' / 'ADVENT.cbl').read_text())
    for name in ('ADVENTCL.cl', 'ADVENTCMD.cmd', 'ADVENTD.dds'):
        (work / name).write_text((GAME / name).read_text())
    counts = {}
    for member, _, path in MEMBERS[1:]:
        counts[member] = len((work / path).read_text(encoding='ascii').splitlines())
    counts['AINSTALL'] = 0
    counts['AINSTALL'] = len(installer(counts))
    (work / 'AINSTALL.cl').write_text('\n'.join(installer(counts)) + '\n')
    return counts


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('output', type=Path)
    ap.add_argument('--work', type=Path, default=GAME / 'build' / 'tape')
    ap.add_argument('--dump', type=Path, default=GAME / 'build' / 'reference' / 'db.dump')
    a = ap.parse_args()
    counts = prepare(a.work, a.dump)
    paths = [a.work / p for _, _, p in MEMBERS]
    data = build(paths)
    manifest = {
        'tape': a.output.name, 'volume': 'SOURCE', 'library': LIB,
        'members': [{'sequence': i, 'member': m, 'file': f, 'records': counts[m],
                     'sha256': hashlib.sha256(source_records(a.work / p)).hexdigest()}
                    for i, (m, f, p) in enumerate(MEMBERS, 1)],
        'sha256': hashlib.sha256(data).hexdigest(), 'bytes': len(data),
    }
    a.output.write_bytes(data)
    (a.work / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    for m in manifest['members']:
        print(f"{m['sequence']:>2} {m['member']:<10} {m['file']:<8} {m['records']:>6}")
    print(f"{a.output}: {len(data)} bytes; SHA-256 {manifest['sha256']}")


if __name__ == '__main__':
    main()
