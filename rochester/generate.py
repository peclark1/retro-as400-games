#!/usr/bin/env python3
"""Generate fixed-column ROCH3 COBOL from the canonical world definition."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
WORLD = ROOT / "rochester/world.json"
TEMPLATE = ROOT / "rochester/ROCH3.cbl"

def generate():
    w = json.loads(WORLD.read_text())
    assert len(w["rooms"]) == len(w["objects"]) == 30
    assert len(w["rules"]) == 20 and len(w["aliases"]) == 59
    assert (w["start"], w["capacity"], w["finish"]) == (10, 12, 20)
    assert sum(r["points"] for r in w["rules"]) == 100
    lines = []
    def move(value, target):
        if isinstance(value, str):
            if len(value) > 76 or not value.isascii():
                raise ValueError(value)
            # Fixed-format COBOL continued literal; split only at spaces.
            # Use two explicit MOVE operations via a generated literal if short.
            literal = value.replace("'", "''")
            if len(literal) <= 48:
                lines.extend(["           MOVE '" + literal + "'",
                              "               TO " + target])
            else:
                # COBOL STRING joins literal chunks without adding padding.
                lines.append("           MOVE SPACE TO " + target)
                lines.append("           STRING")
                while literal:
                    n = min(40, len(literal))
                    if n < len(literal) and literal[n-1:n+1] == "''":
                        n -= 1
                    lines.append("               '" + literal[:n] + "'")
                    lines.append("               DELIMITED BY SIZE")
                    literal = literal[n:]
                lines.append("               INTO " + target)
                lines.append("           END-STRING")
        else:
            lines.append(f"           MOVE {value} TO {target}")
    for r in w["rooms"]:
        i = r["id"]
        move(r["name"], f"ROOM-NAME({i})")
        move(r["description"], f"ROOM-DESC({i})")
    for i in range(1, 121):
        move(0, f"EXIT-DEST({i})")
        move(0, f"EXIT-GATE({i})")
    seen = set()
    for e in w["exits"]:
        i = (e["from"] - 1) * 4 + "NSEW".index(e["direction"]) + 1
        assert i not in seen
        seen.add(i)
        move(e["to"], f"EXIT-DEST({i})")
        move(e["gate"], f"EXIT-GATE({i})")
    for o in w["objects"]:
        i = o["id"]
        move(o["name"], f"OBJ-NAME({i})")
        move(o["description"], f"OBJ-DESC({i})")
        move(o["room"], f"OBJ-START({i})")
    for r in w["rules"]:
        i = r["id"]
        a, b = (r["items"] + [0, 0])[:2]
        c, d = (r["flags"] + [0, 0])[:2]
        for name, value in (("CMD", r["command"]), ("ROOM", r["room"]),
            ("ITEM1", a), ("ITEM2", b), ("FLAG1", c), ("FLAG2", d),
            ("USE", r["consume"]), ("POINTS", r["points"]),
            ("OK", r["success"]), ("NO", r["failure"])):
            move(value, f"RULE-{name}({i})")
    for i, (src, dest) in enumerate(w["aliases"].items(), 1):
        move(src, f"ALIAS-FROM({i})")
        move(dest, f"ALIAS-TO({i})")
    source = TEMPLATE.read_text().replace("      * WORLD-TABLES",
                                          "\n".join(lines))
    for n, line in enumerate(source.splitlines(), 1):
        if len(line) > 72 or not line.isascii():
            raise ValueError(f"Generated line {n}: {line}")
    return source
