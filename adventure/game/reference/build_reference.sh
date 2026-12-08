#!/bin/sh
# Build the reference C Adventure (NetBSD games/adventure at the pinned commit) as the
# behavioural oracle for the AS/400 port, plus the database exporter and a traced build.
#
#   reference/build_reference.sh [OUTDIR]        (default build/reference)
#
# The C sources are downloaded from GitHub at the pinned commit (they are not vendored);
# the database is the repository's adventure/data/glorkz, checked against the pinned
# Git blob.  oracle.patch makes the program reproducible and portable -- see README.md.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-$HERE/../build/reference}
COMMIT=051ba035c1fa8c12b25f4f45e6a3d1cd72809efc
BLOB=a00d400f00c9f136920e81a98c677c7e4608baac
GLORKZ=$HERE/../../data/glorkz
URL=https://raw.githubusercontent.com/NetBSD/src/$COMMIT/games/adventure
mkdir -p "$OUT/src"
cd "$OUT/src"
for f in hdr.h extern.h main.c init.c done.c save.c subr.c vocab.c wizard.c io.c crc.c setup.c; do
    [ -s "$f.orig" ] || curl -fsS -o "$f.orig" "$URL/$f"
    cp "$f.orig" "$f"
done
[ "$(git hash-object "$GLORKZ")" = "$BLOB" ] || { echo "glorkz is not blob $BLOB" >&2; exit 1; }
# apply the oracle patch (paths a/... b/... as diff -u wrote them)
patch -s -p1 < "$HERE/oracle.patch"
printf '#define __RCSID(x)\n#define __COPYRIGHT(x)\n#include <sys/cdefs.h>\n' > compat.h
CC="${CC:-cc} -O1 -w -include compat.h"
$CC -o setup setup.c
./setup "$GLORKZ" > data.c
SRC="init.c done.c save.c subr.c vocab.c wizard.c io.c data.c crc.c"
$CC -o "$OUT/adventure" main.c $SRC
$CC -o "$OUT/dumpdb" "$HERE/dumpdb.c" -I. $SRC
"$OUT/dumpdb" 2> "$OUT/db.dump"
# traced build: echoes input and marks each read (tests/advtrace.py, tests/agent)
printf '#include <stdio.h>\nint tgetchar(void);\n#define getchar() tgetchar()\n' > tcompat.h
cat compat.h >> tcompat.h
sed 's/getin(&wd1, &wd2);/if (getenv("ADVTRACE")) printf("[[loc %d limit %d turns %d hold %d tally %d dflag %d]]\\n", loc, limit, turns, holdng, tally, dflag);\n\t\tgetin(\&wd1, \&wd2);/' main.c > main-trace.c
${CC:-cc} -O1 -w -include tcompat.h -o "$OUT/adv-trace" main-trace.c $SRC "$HERE/tget.c"
echo "reference built in $OUT"
