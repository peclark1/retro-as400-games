#!/usr/bin/env python3
"""Original Santa/400 character art and deterministic animation frames."""
import json
import random
from pathlib import Path

WIDTH, HEIGHT = 78, 22

FIR = r"""
     +
    /o\
   /*  \
  /_o_*_\
   /* o\
  /o *  \
 /___o___\
     ||
"""
PINE = r"""
    ^
   /|\
  /_|_\
   /|\
  /_|_\
 /__|__\
    |
"""
SANTA = r"""
    _/\o
   /___\
  | o o |
  (\_v_/)
  /|~~~|\
 / |[_]| \
   /   \
  (_/ \_)
"""
ELF = r"""
  _/\*
 /___\
 ('.')
 /|+|\
  / \
"""
GIFT = [
    r"""
\ /
[+]
|_|
""",
    r"""
)(
+-+
|+|
+-+
""",
]
HOUSE = r"""
                      __
          /\         |__|
         /  \        |  |
        / *  \_______|__|__
       /                   \
      /_____________________\
      |  .--.       .--.   |
      |  |++|  ___  |++|   |
      |  '--' | o | '--'   |
      |_______|___|________|
"""
DEER = r"""
      \ | /  \ | /
       \|/____\|/
    .---/  o   \
 __/    \____,-'
/   ____/|
\__/ |  ||
   \_\  \_\
"""
SLEIGH = r"""
        __     _/\o
    ___/  \   /___\
   / [] [] \  ('.')____
  (  [] []  \_|~~~|   _\________
   \_________________/  )
    \__________________/
      )  (         )  (
   __/____\_______/____\____,
"""
MOON = r"""
   .-----.
 .'  ..   '.
(   (       )
 '._ '.. _.'
    '---'
"""
FONT = {
    "A": [".###.", "#...#", "#####", "#...#", "#...#"],
    "C": [".####", "#....", "#....", "#....", ".####"],
    "E": ["#####", "#....", "####.", "#....", "#####"],
    "H": ["#...#", "#...#", "#####", "#...#", "#...#"],
    "I": ["#####", "..#..", "..#..", "..#..", "#####"],
    "M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"],
    "R": ["####.", "#...#", "####.", "#..#.", "#...#"],
    "S": [".####", "#....", ".###.", "....#", "####."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#.."],
    "Y": ["#...#", ".#.#.", "..#..", "..#..", "..#.."],
}


def art(picture):
    return picture.strip("\n").splitlines()


def draw(canvas, x, y, picture, opaque=False):
    for row, line in enumerate(art(picture) if isinstance(picture, str) else picture):
        for col, char in enumerate(line):
            px, py = x + col, y + row
            if 0 <= px < WIDTH and 0 <= py < HEIGHT and (opaque or char != " "):
                canvas[py][px] = char


def text(canvas, y, message):
    draw(canvas, (WIDTH - len(message)) // 2, y, [message], opaque=True)


def ground(canvas, y, pattern=".-"):
    draw(canvas, 0, y, [(pattern * WIDTH)[:WIDTH]])


def snow(canvas, t, ceiling=21, amount=47):
    randomizer = random.Random(400)
    for flake in range(amount):
        x = (randomizer.randrange(WIDTH) - t * (1 + flake % 2)) % WIDTH
        y = (randomizer.randrange(HEIGHT) + t * (1 + (flake % 3 == 0))) % HEIGHT
        if y < ceiling and canvas[y][x] == " ":
            canvas[y][x] = "." if flake % 4 else "*"


def sky(canvas, t, moon_y=3):
    for index, (x, y) in enumerate([(4, 3), (14, 2), (26, 4), (34, 1),
                                     (47, 3), (57, 1), (73, 2), (67, 6)]):
        spark = ["*", "+", "."][(t + index) % 3]
        draw(canvas, x, y, [spark])
    draw(canvas, 62, moon_y, MOON)


def tree(canvas, x, y, t, lit=True):
    picture = FIR.replace("o", "*" if t % 2 else "o") if lit else PINE
    draw(canvas, x, y, picture)


def boot(canvas, t):
    draw(canvas, 8, 1, ["+" + "=" * 59 + "+"])
    draw(canvas, 8, 4, ["+" + "=" * 59 + "+"])
    text(canvas, 2, "N O R T H   P O L E   O P E R A T I N G   S Y S T E M")
    text(canvas, 3, "NP/400 V1R1M0   |   DECEMBER 24")
    text(canvas, 6, "INITIAL PROGRAM LOAD")
    checks = [
        "Checking naughty and nice database",
        "Starting ELF subsystem",
        "Varying on reindeer",
        "Loading sleigh",
        "Starting Christmas delivery services",
    ]
    for index, check in enumerate(checks):
        if t >= index + 1:
            draw(canvas, 13, 8 + index * 2, [f"{check:.<46} [ OK ]"])
    if t >= 6:
        text(canvas, 19, "All systems merry.  Stand by for snow.")


def christmas_eve(canvas, t):
    sky(canvas, t)
    draw(canvas, 0, 14, ["       __...--...__                 __...---....__",
                         "__..--'            '---......---''''              '---..__"])
    for x, y in [(1, 11), (12, 12), (56, 12), (68, 12)]:
        tree(canvas, x, y, t + x)
    draw(canvas, 23, 9, HOUSE)
    chimney = [(44, 8), (45, 7), (47, 6), (50, 5)]
    for index, (x, y) in enumerate(chimney):
        if (index + t) % 4 != 0:
            draw(canvas, x + (t % 2), y, ["~" if index < 2 else "."])
    if t % 3 == 0:
        draw(canvas, 32, 16, ["**"])
        draw(canvas, 46, 16, ["**"])
    ground(canvas, 19)
    snow(canvas, t, 20)
    text(canvas, 21, "CHRISTMAS EVE   /   A light still burns at the North Pole")


def workshop(canvas, t):
    draw(canvas, 2, 1, ["+" + "=" * 71 + "+", "|", "|"])
    draw(canvas, 74, 2, ["|", "|"])
    text(canvas, 2, "ELF SUBSYSTEM   /   FINAL LOAD")
    draw(canvas, 4, 3, ["  .------. ", "  |  *   | ", "  | /+\\  | ", "  |______| "])
    draw(canvas, 56, 4, ["[ NORTH POLE ]", "   \\ * * /", "    \\___/"])
    ground(canvas, 9, "- ")
    draw(canvas, 6, 9, ["+------------------+", "|    WRAP BENCH    |",
                         "+------------------+", "  ||            ||"])
    draw(canvas, 55, 16, ["   .--------.", "  /          \\", " /  PRESENTS  \\",
                           " \\____________/"])
    draw(canvas, 59, 7, SANTA)
    draw(canvas, 19 + min(t % 6, 4), 12, ELF)
    draw(canvas, 38 + (t % 5), 13, ELF)
    draw(canvas, 26 + min(t % 6, 4), 13, GIFT[t % 2])
    draw(canvas, 47 + (t % 5), 14 - (t % 4 == 3), GIFT[(t + 1) % 2])
    for x in range(6, 6 + (t // 3 + 1) * 3, 3):
        draw(canvas, x, 17, GIFT[0])
    ground(canvas, 20, "._")
    messages = ["One last parcel...", "Ribbon? Check.  Gift tag? Check.",
                "Sack loaded.  Next stop: the chimney."]
    text(canvas, 21, messages[min(t // 5, 2)])


def team(canvas, x, y, t):
    draw(canvas, x, y + 1, SLEIGH)
    for index, offset in enumerate((32, 51)):
        deer = art(DEER)
        if (t + index) % 2:
            deer[-2:] = ["  _/|  _/", " /_/  /_/"]
        draw(canvas, x + offset, y + (index + t) % 2, deer)
    draw(canvas, x + 30, y + 5, ["--"])
    draw(canvas, x + 47, y + 5, ["----"])


def flight(canvas, t):
    sky(canvas, t, moon_y=0)
    skyline = "___..---^^^-..____.---^^^.---...___..-^^^--...____"
    offset = (t * 2) % len(skyline)
    draw(canvas, 0, 19, [(skyline * 3)[offset:offset + WIDTH]])
    for n in range(6):
        x = (n * 17 - 3 * t) % (WIDTH + 10) - 5
        tree(canvas, x, 13 + n % 2, t, False)
    x = min(8, t - 4) if t < 14 else max(3, 8 - (t - 14))
    y = [7, 6, 5, 5, 6, 7, 8, 8][t % 8]
    team(canvas, x, y, t)
    snow(canvas, t + 17, 19, 53)
    text(canvas, 21, "CHRISTMAS DELIVERY SERVICE   /   On reindeer power")


def delivery(canvas, t):
    sky(canvas, t)
    draw(canvas, 21, 10, HOUSE)
    ground(canvas, 20)
    tree(canvas, 2, 12, t, False)
    tree(canvas, 65, 12, t)
    if t < 3:
        team(canvas, max(0, 8 - 2 * t), 2 + t, t)
        caption = "Easy, Rudolph... mind the chimney!"
    elif t < 12:
        draw(canvas, 2, 2, SLEIGH)
        draw(canvas, 53, 4, DEER)
        draw(canvas, 29, 7, ["__"])
        if t < 6:
            draw(canvas, 35 + t, t, SANTA)
            caption = "Down the chimney"
        elif t < 9:
            draw(canvas, 29, 12, GIFT[t % 2])
            draw(canvas, 35, 17, ["[+] [+]"])
            draw(canvas, 26, 16, ["##"])
            draw(canvas, 43, 13, [" /\\o", "/__\\", "('.' )", "/|~~|\\", " / \\"])
            caption = "Presents delivered.  The cookies are missing."
        else:
            draw(canvas, 39 - (t - 9) * 3, 12 - (t - 9) * 3, SANTA)
            draw(canvas, 34, 17, ["[+] [+]"])
            caption = "Back to the sleigh"
    else:
        team(canvas, (t - 11) * 5, max(0, 5 - (t - 12) * 2), t)
        caption = "On to the next house!"
    snow(canvas, t + 34, 20)
    text(canvas, 21, caption)


def big(canvas, title, y):
    lines = [" ".join(FONT[letter][row].replace(".", " ") for letter in title)
             for row in range(5)]
    for index, line in enumerate(lines):
        text(canvas, y + index, line)


def greeting(canvas, t):
    sky(canvas, t)
    ground(canvas, 20, ".-")
    tree(canvas, 1, 11, t)
    tree(canvas, 68, 11, t + 1)
    draw(canvas, 35, 12, SANTA)
    draw(canvas, 24, 16, GIFT[0])
    draw(canvas, 52, 16, GIFT[1])
    snow(canvas, t + 55, 20)
    big(canvas, "MERRY", 2)
    big(canvas, "CHRISTMAS", 8)
    text(canvas, 21, "*   F R O M   T H E   A S / 4 0 0   *")


SCENES = (
    ("North Pole IPL", 8, boot),
    ("Christmas Eve", 15, christmas_eve),
    ("Santa's workshop", 15, workshop),
    ("Santa takes flight", 20, flight),
    ("Christmas delivery", 15, delivery),
    ("Merry Christmas", 15, greeting),
)


def make_frames():
    frames = []
    for name, duration, paint in SCENES:
        for tick in range(duration):
            canvas = [[" "] * WIDTH for _ in range(HEIGHT)]
            paint(canvas, tick)
            frames.append((name, ["".join(row) for row in canvas]))
    return frames


if __name__ == "__main__":
    preview = Path(__file__).with_name("preview") / "frames.js"
    preview.write_text("const FRAMES = " + json.dumps(make_frames()) + ";\n",
                       encoding="ascii")
