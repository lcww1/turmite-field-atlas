"""Schematic generated from the actual logged departure cells and headings."""

from burst import out
from crossing import read
from figures import Figure, teal, rust, ink, muted, line, navy, paper
import math

rows = [r for r in read(out / "detour.csv") if r["changes"] == "0"]
assert len(rows) == 10
xy = [(int(r["x"]), int(r["y"])) for r in rows]
assert xy[0] == xy[4] == xy[8] == (97, 33) and xy[-1] == (98, 33)

a = Figure(
    "Where the eight extra moves came from",
    "At the third visit to cell (97,33) after side 406, the head turns west instead of east, circles two adjacent squares and takes the projected eastward step after eight extra moves.",
    646,
)
a.text(
    36,
    79,
    "Eleven letters, gap 3, K = 4. The first five read mismatches at one site preserve the turns. The sixth changes a turn.",
    18,
    muted,
)
for name, x, c in [
    ("First loop", 52, rust),
    ("Second loop", 243, navy),
    ("Step east", 454, teal),
]:
    a.rect(x, 117, 23, 5, c, 2)
    a.text(x + 33, 125, name, 17, ink, 600)


def position(p):
    return 136 + (p[0] - 96) * 180, 335 - (p[1] - 33) * 148


for x in range(96, 99):
    u, v = position((x, 32))
    a.text(u, 525, x, 16, muted, 600, "middle")
    a.rect(u, 168, 1, 332, line)
for y in range(32, 35):
    u, v = position((96, y))
    a.text(81, v + 6, y, 16, muted, 600, "middle")
    a.rect(u - 19, v, 400, 1, line)
for j, (p, q) in enumerate(zip(xy, xy[1:])):
    x, y = position(p)
    X, Y = position(q)
    colour = rust if j < 4 else navy if j < 8 else teal
    if j in (0, 4):
        y = Y = y + (5 if j == 0 else -5)
    dx = X - x
    dy = Y - y
    norm = math.hypot(dx, dy)
    vx, vy = dx / norm, dy / norm
    mx, my = (x + X) / 2, (y + Y) / 2
    a.svg.append(
        f'<path d="M{x} {y} L{X} {Y}" fill="none" stroke="{colour}" stroke-linecap="round" stroke-width="5"/>'
    )
    a.svg.append(
        f'<path d="M{mx + 11 * vx} {my + 11 * vy} l{-18 * vx - 8 * vy} {-18 * vy + 8 * vx} l{16 * vy} {-16 * vx} Z" fill="{colour}"/>'
    )
for p in sorted(set(xy)):
    x, y = position(p)
    a.svg.append(
        f'<circle cx="{x}" cy="{y}" fill="{ink if p == (97, 33) else paper}" r="{11 if p == (97, 33) else 5}" stroke="{ink}" stroke-width="2"/>'
    )
a.text(226, 267, "2", 24, navy, 700, "middle")
a.text(226, 419, "1", 24, rust, 700, "middle")
a.text(337, 314, "(97, 33)", 16, ink, 600)
a.text(354, 213, "Faces south", 16, muted)
a.svg.append(
    f'<path d="M354 226 v41 m-6 -8 l6 8 l6 -8" stroke="{muted}" stroke-width="2" fill="none"/>'
)
a.text(650, 128, "First three reads at (97, 33)", 22, ink, 700)
for x, txt in [
    (650, "Starting side"),
    (873, "Expected"),
    (1032, "Observed"),
    (1208, "Turn 3"),
]:
    a.text(x, 180, txt, 16, muted, 600, "start" if x == 650 else "middle")
for y, s, expected, actual, end, col in [
    (228, 404, "8  9  10", "9  10  0", "L → L", ink),
    (283, 406, "0  1  2", "1  2  3", "L → R", rust),
]:
    a.rect(650, y - 34, 613, 1, line)
    for x, txt in [(650, s), (873, expected), (1032, actual), (1208, end)]:
        a.text(x, y, txt, 19, col, 600, "start" if x == 650 else "middle", x != 1208)
a.text(650, 351, "After 31,376,187,418 moves", 21, ink, 700)
a.text(650, 390, "The head faces south. Reading 3 sends it west.", 18, muted)
a.text(650, 420, "It makes two four-move loops before taking", 18, muted)
a.text(650, 450, "the eastward step. The remaining 3,959 reads", 18, muted)
a.text(650, 480, "then agree with the projected sequence.", 18, muted)
a.rect(36, 555, 1246, 1, line)
a.text(
    36,
    589,
    "On a copy of the side-404 field, changing only (97, 33) from 9 to 8 removes both loops. Side 407 arrives eight moves earlier.",
    17,
    ink,
    600,
)
a.text(
    36,
    620,
    "This is a local test on an edited state. The blank walk is the one with both loops.",
    16,
    muted,
)
a.save(out / "detour.svg")
