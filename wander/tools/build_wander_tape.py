#!/usr/bin/env python3
"""Build the Wander/400 source installation tape (standard labeled SIMH .tap).

  build_wander_tape.py UPSTREAM_DIR OUTPUT.tap [--work DIR]

UPSTREAM_DIR is a checkout of github.com/shmup/wander at the pinned commit below
(the 1980 Wander release, GPL-3.0); its world files are compiled here and are not
kept in this repository.  The tape holds, in order: the WINSTALL installer (CL), the
WANDERCL front end (CL), the WANDER command source, the WANDERD display file (DDS),
the WANDER program (COBOL/400, the AS/400 variant of WANDER.cbl) and the WORLDS data.
WINSTALL is generated from the manifest, so its imports always match the tape.
"""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WANDER = HERE.parent
REPO = WANDER.parent
sys.path.insert(0, str(REPO / 'tools'))
from build_source_tape import build  # noqa: E402  (the repo's V1R1-tested tape writer)

UPSTREAM_COMMIT = 'd3f0780'
WORLDS = ('tut', 'a3', 'castle', 'library')
LIB = 'WANDER'

MEMBERS = [  # (member, source file, path relative to the work directory)
    ('WINSTALL', 'QCLSRC', 'WINSTALL.cl'),
    ('WANDERCL', 'QCLSRC', 'WANDERCL.cl'),
    ('WANDERCMD', 'QCMDSRC', 'WANDERCMD.cmd'),
    ('WANDERD', 'QDDSSRC', 'WANDERD.dds'),
    ('WANDER', 'QLBLSRC', 'WANDER.cbl'),
    ('WORLDS', 'WORLDS', 'WORLDS.dat'),
]


def cl_import(seq, member, srcfile, records):
    return [
        f"             CHGVAR VAR(&STEP) VALUE('Import {member}')",
        f"             CPYFRMTAP FROMFILE(QSYS/QSYSTAP) TOFILE({LIB}/{srcfile}) +",
        f"               FROMSEQNBR({seq}) FROMLABEL({member}) TOMBR({member}) +",
        "               FROMDEV(&TAPDEV) FROMREELS(*SL 1) FROMRCDLEN(80) +",
        "               FROMBLKLEN(2560) FROMRCDBLK(*FB) FROMVOL(SOURCE) +",
        f"               FROMENDOPT(*REWIND) MBROPT(*REPLACE) NBRRCDS({records})",
    ]


def installer(counts):
    s = [
        "             PGM PARM(&TAPDEV)",
        "/* WINSTALL - install Wander/400 from its source tape.        */",
        "/* Creates library WANDER (refuses if it exists), imports the  */",
        "/* tape, compiles DDS, COBOL, CL and the WANDER command.       */",
        "             DCL VAR(&TAPDEV) TYPE(*CHAR) LEN(10)",
        "             DCL VAR(&STEP) TYPE(*CHAR) LEN(60)",
        "             MONMSG MSGID(CPF0000 MCH0000) EXEC(GOTO +",
        "               CMDLBL(FAILED))",
        f"             CHGVAR VAR(&STEP) VALUE('Create library {LIB}')",
        f"             CRTLIB LIB({LIB}) TEXT('Wander 1974 - COBOL/400 port')",
        f"             CHGVAR VAR(&STEP) VALUE('Add {LIB} to library list')",
        f"             ADDLIBLE LIB({LIB})",
    ]
    for f in ('QCLSRC', 'QCMDSRC', 'QDDSSRC', 'QLBLSRC', 'WORLDS', 'WSAVE'):
        s += [f"             CHGVAR VAR(&STEP) VALUE('Create file {f}')",
              f"             CRTSRCPF FILE({LIB}/{f}) RCDLEN(92)"]
    for seq, (member, srcfile, _) in enumerate(MEMBERS, 1):
        s += [f"             ADDPFM FILE({LIB}/{srcfile}) MBR({member})"]
        s += cl_import(seq, member, srcfile, counts[member])
    s += [
        "             CHGVAR VAR(&STEP) VALUE('Create save member')",
        f"             ADDPFM FILE({LIB}/WSAVE) MBR(WSAVE)",
        "             CHGVAR VAR(&STEP) VALUE('Compile WANDERD')",
        f"             CRTDSPF FILE({LIB}/WANDERD) SRCFILE({LIB}/QDDSSRC) +",
        "               SRCMBR(WANDERD)",
        f"             CHKOBJ OBJ({LIB}/WANDERD) OBJTYPE(*FILE)",
        "             CHGVAR VAR(&STEP) VALUE('Compile WANDER (COBOL)')",
        f"             CRTCBLPGM PGM({LIB}/WANDER) SRCFILE({LIB}/QLBLSRC) +",
        "               SRCMBR(WANDER)",
        f"             CHKOBJ OBJ({LIB}/WANDER) OBJTYPE(*PGM)",
        "             CHGVAR VAR(&STEP) VALUE('Compile WANDERCL')",
        f"             CRTCLPGM PGM({LIB}/WANDERCL) SRCFILE({LIB}/QCLSRC) +",
        "               SRCMBR(WANDERCL)",
        f"             CHKOBJ OBJ({LIB}/WANDERCL) OBJTYPE(*PGM)",
        "             CHGVAR VAR(&STEP) VALUE('Create the WANDER command')",
        f"             CRTCMD CMD({LIB}/WANDER) PGM({LIB}/WANDERCL) +",
        f"               SRCFILE({LIB}/QCMDSRC) SRCMBR(WANDERCMD)",
        f"             CHKOBJ OBJ({LIB}/WANDER) OBJTYPE(*CMD)",
        "             SNDPGMMSG MSG('WANDER INSTALL COMPLETE.')",
        "             RETURN",
        " FAILED:     SNDPGMMSG MSG(&STEP)",
        "             SNDPGMMSG MSG('WANDER INSTALL STOPPED. SEE JOB LOG.')",
        "             ENDPGM",
    ]
    if any(len(l) > 72 for l in s):
        raise SystemExit('installer line past column 72')
    return s


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('upstream', type=Path)
    ap.add_argument('output', type=Path)
    ap.add_argument('--work', type=Path, default=WANDER / 'build' / 'tape')
    a = ap.parse_args()
    head = subprocess.run(['git', '-C', str(a.upstream), 'rev-parse', '--short=7', 'HEAD'],
                          capture_output=True, text=True).stdout.strip()
    if head != UPSTREAM_COMMIT:
        raise SystemExit(f"upstream is at {head or '?'}, expected {UPSTREAM_COMMIT}")
    work = a.work
    work.mkdir(parents=True, exist_ok=True)
    subprocess.run([sys.executable, str(HERE / 'wander_build.py'), '--out',
                    str(WANDER / 'build')], check=True)
    subprocess.run([sys.executable, str(HERE / 'wander_compile.py'),
                    *[str(a.upstream / w) for w in WORLDS], '-o', str(work / 'WORLDS.dat'),
                    '--host', str(work / 'worlds.host')], check=True)
    (work / 'WANDER.cbl').write_text((WANDER / 'build' / 'as400' / 'WANDER.cbl').read_text())
    for name in ('WANDERCL.cl', 'WANDERCMD.cmd', 'WANDERD.dds'):
        (work / name).write_text((WANDER / name).read_text())
    counts = {}
    for member, _, path in MEMBERS[1:]:
        counts[member] = len((work / path).read_text(encoding='ascii').splitlines())
    cl = installer({**counts, 'WINSTALL': 0})
    counts['WINSTALL'] = len(cl)
    cl = installer(counts)
    (work / 'WINSTALL.cl').write_text('\n'.join(cl) + '\n')
    manifest = [{'sequence': i, 'member': m, 'file': f, 'records': counts[m]}
                for i, (m, f, _) in enumerate(MEMBERS, 1)]
    (work / 'manifest.json').write_text(json.dumps(manifest, indent=2) + '\n')
    data = build([work / p for _, _, p in MEMBERS])
    a.output.write_bytes(data)
    for m in manifest:
        print(f"{m['sequence']:>2} {m['member']:<10} {m['file']:<8} {m['records']:>6}")
    print(f"{a.output}: {len(data)} bytes; SHA-256 {hashlib.sha256(data).hexdigest()}")


if __name__ == '__main__':
    main()
