"""Typeset the four-page note with ReportLab and export an editable Markdown copy."""

import io
import os
import sys
from contextlib import redirect_stdout
from pathlib import Path
from reportlab.pdfgen.canvas import Canvas
from reportlab.lib.colors import HexColor as hx
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.utils import simpleSplit
from reportlab.lib.pagesizes import A4
from verify import graph

with redirect_stdout(io.StringIO()):
    B = graph()
DIR = Path(__file__).resolve().parent
fonts = Path(os.environ.get("FONTS", "/System/Library/Fonts/Supplemental"))
for label, face in [
    ("Body", "Georgia"),
    ("Title", "Georgia Bold"),
    ("Text", "Arial"),
    ("Strong", "Arial Bold"),
    ("Code", "Courier New Bold"),
]:
    pdfmetrics.registerFont(TTFont(label, str(fonts / (face + ".ttf"))))
W, Y = A4
L, R = 49, W - 49
D = R - L
ink = "#132D3D"
muted = "#486275"
teal = "#006962"
ochre = "#93410C"
line = "#CADADD"
paper = "#F0F6F5"
doc = Canvas(str(DIR / "TwelveTrips.pdf"), pagesize=A4, invariant=True)
doc.setTitle("Twelve consecutive long returns in RLLLLRRRRR")
doc.setAuthor("Liam Welsh (lcww1)")
md = [
    "# Twelve consecutive long returns in RLLLLRRRRR",
    "",
    "Liam Welsh (lcww1) · 24 December 2026",
    "",
]


def text(x, y, t, font="Text", pt=10, col=ink, align="left"):
    doc.setFont(font, pt)
    doc.setFillColor(hx(col))
    {
        "left": doc.drawString,
        "right": doc.drawRightString,
        "mid": doc.drawCentredString,
    }[align](x, Y - y, t)


def bar(x, y, w, h, color=teal):
    doc.setFillColor(hx(color))
    doc.rect(x, Y - y - h, w, h, stroke=0, fill=1)


def rule(y):
    bar(L, y, D, 0.7, line)


def header(n, label):
    global cursor
    bar(L, 32, 19, 3)
    text(L + 27, 37, "DISCRETE DYNAMICS     /     RESEARCH NOTE", "Strong", 8.2, teal)
    text(R, 37, label.upper(), "Strong", 8.2, muted, "right")
    rule(50)
    rule(793)
    text(L, 810, "LIAM WELSH     /     lcww1", "Strong", 8.4, muted)
    text(W / 2, 810, "24 DEC 2026", "Strong", 8.4, muted, "mid")
    text(R, 810, f"{n}   /   4", "Strong", 8.4, ink, "right")
    cursor = 60


def end():
    print("Bottom", cursor)
    if cursor > 786:
        raise OverflowError(cursor)
    doc.showPage()


def title(label):
    global cursor
    text(L, 91, label, "Title", 21.3)
    md.extend(["## " + label, ""])
    cursor = 119


def sub(label):
    global cursor
    text(L, cursor + 13, label, "Strong", 12.6, teal)
    cursor += 35
    md.extend(["### " + label, ""])


def para(t, pt=10.9, leading=16.0, gap=9):
    global cursor
    md.extend([t, ""])
    for part in simpleSplit(t, "Body", pt, D):
        text(L, cursor, part, "Body", pt)
        cursor += leading
    cursor += gap


def box(name, t):
    global cursor
    parts = simpleSplit(t, "Body", 11.6, D - 37)
    h = 42 + len(parts) * 17
    bar(L, cursor, D, h, paper)
    bar(L, cursor, 3, h)
    text(L + 16, cursor + 20, name.upper(), "Strong", 9, teal)
    for j, s in enumerate(parts):
        text(L + 16, cursor + 40 + 17 * j, s, "Body", 11.6)
    cursor += h + 22
    md.extend(["> **" + name + "**", ">", "> " + t, ""])


def figure(lines):
    md.extend(["```text", *lines, "```", ""])


header(1, "Result and example")
text(L, 98, "Twelve consecutive long returns", "Title", 24.8)
text(L, 133, "in RLLLLRRRRR", "Title", 24.8)
text(L, 161, "Liam Welsh  (lcww1)", "Strong", 11.4, teal)
text(R, 161, "24 December 2026", "Text", 10.6, muted, "right")
cursor = 191
para(
    "A single ant on the square lattice can take very different routes between visits home. For this rule, the digits on just two neighbouring cells bound how often those returns can avoid the shortest circuit.",
    12,
    17,
)
box(
    "Theorem 1   /   Sharp bound",
    "From any home reached from the blank board, at most twelve consecutive first returns take more than four moves each. After twelve, the next two trips must each be a clockwise square of four moves. A walk from blank attains twelve.",
)
sub("What counts as a return")
para(
    "Start at (0,0) facing north with every cell zero. North increases y. Read the current digit, turn left on 1 through 4 and right otherwise, increment the digit modulo ten, then move one cell. Home is the full pose (0,0,N). A trip ends at the next visit to that pose. A long trip takes more than four moves. Every trip inherits all earlier writes."
)
sub("The first example from blank")
para(
    "The run starts after 388,970,720 moves and ends at 388,971,120. The twelve lengths sum to 400. Each two-digit code lists the digits at (0,0) and (1,0), in that order. The final pair 55 forces six clockwise squares. The next trip takes 20 moves."
)
lengths = [36, 44, 44, 36, 52, 28, 44, 44, 12, 12, 12, 36]
pairs = "11 21 31 41 51 72 93 04 15 25 35 45 55".split()
y0 = cursor + 78
dx = D / 12
for j, n in enumerate(lengths):
    x = L + (j + 0.5) * dx
    bar(x - 12, y0 - n * 1.21, 24, n * 1.21, teal if n > 12 else "#529690")
    text(x, y0 - n * 1.21 - 6, str(n), "Strong", 9, ink, "mid")
    text(x, y0 + 15, str(j + 1), "Strong", 9, muted, "mid")
    text(x, y0 + 36, pairs[j], "Code", 11, ink, "mid")
rule(y0)
text(
    L,
    y0 + 59,
    "Figure 1.   Moves per trip. Below each bar are the trip number and its starting pair.",
    "Text",
    9.8,
    muted,
)
figure(
    [
        "Trip       " + " ".join(f"{j:>3}" for j in range(1, 13)),
        "Moves      " + " ".join(f"{j:>3}" for j in lengths),
        "Start pair " + " ".join(f"{x:>3}" for x in pairs[:-1]),
        "End pair   55",
    ]
)
cursor = y0 + 85
para(
    "The upper bound is a general proof. A separate finite calculation supplies the example. Neither result requires a prediction about the next increase in the size of the visited region.",
    10.5,
    15,
)
end()
header(2, "Proof   /   physical walk")
title("From a whole trip to two digits")
sub("1    Freeze the turns at departure")
para(
    "Use the incoming directed edge to encode a pose. At even x + y the two possible headings are north and south. At odd x + y they are east and west. Fixing the turns pairs each incoming edge at a cell with a distinct outgoing edge. The resulting successor map F is injective."
)
para(
    "The contour argument of Gale, Propp, Sutherland and Troubetzkoy [1] applies here. We give the specific invariant used in the proof. At home every incoming edge has a binary label constant along F. The two incoming labels at a cell agree exactly when its digit is odd."
)
para(
    "Initially label an edge by the parity of x, reversed for east or south. During a move flip the label on the incoming edge used and the outgoing label on the edge taken. At that cell the pairing either stays fixed or swaps. A swap occurs only on 0 or 4, when the incoming labels differ, so in either case paired labels still agree. Equality of the incoming labels toggles with digit parity. The discrepancies between the two ends of each edge cancel along the walk, including at home on return."
)
para(
    "Consequently the physical trip follows its departure map. Until a first repeated pose, both visits to any repeated site have the home label. The first digit there was odd, and incrementing an odd digit preserves the turn. The frozen step therefore gives the next physical step by induction. Injectivity makes home the only possible first repeated pose, since a different repeated pose would have a repeated predecessor. Each site is therefore read at most twice per trip."
)
sub("2    Use reflection at home")
para(
    "Reflect an edge across y = -1/2 and reverse its direction. This fixes the home edge and takes a frozen orbit on a symmetric board to its inverse. On a completed trip, corresponding cells have equal visit counts. Their updated digits agree, preserving symmetry at every home by induction from blank."
)
para(
    "Let h and e be the home and east digits. If both turn right, reflection gives the same two right turns below the axis. The trip is exactly the clockwise square through (0,0), (1,0), (1,-1) and (0,-1). Call all other pairs active. A long trip requires an active pair. The converse can fail."
)
sub("3    Count visits at home and east")
para(
    "Write i and j for visits to the two cells. Then i is 1 or 2 and j is 0, 1 or 2. A count of two requires an odd starting digit. When h turns right, the first step reaches east, so j is positive. When h turns left, j is at most i. Indeed, two visits to east include an eastbound arrival from home, which then needs a second visit to home, facing south. This proves all the restrictions used below."
)
para(
    "Only completed first returns are used. The calculation requires no upper bound on excursion length and makes no assumption about the shape of the rest of the board.",
    10.7,
    16,
)
end()
header(3, "Proof   /   finite graph")
title("A certificate on 100 states")
para(
    "The vertices are the ordered digit pairs. Draw an edge from each active pair to every pair allowed by the visit counts on page 2. The new coordinates are h + i and e + j, reduced modulo ten. There are 64 active vertices and 184 such edges. The graph allows more transitions than a physical history may realise."
)
sub("4    A decreasing integer")
para(
    "Table 1 gives a budget B for each pair. Check that B decreases by at least one on every active edge. The values are non-negative and never exceed 12. A sequence of long trips follows active edges, so its length is at most 12."
)
y = cursor + 5
left = L + 24
for j in range(10):
    text(left + 15 + 28 * j, y, str(j), "Strong", 9.4, teal, "mid")
text(L, y, "h / e", "Strong", 8, muted)
for i in range(10):
    text(L + 6, y + 18 + 17 * i, str(i), "Strong", 9.3, teal, "mid")
    for j in range(10):
        v = B[10 * i + j]
        x = left + 28 * j
        bar(
            x + 1,
            y + 6 + 17 * i,
            26,
            15,
            teal if v == 12 else ("#E3F0EF" if v else "#F4F6F6"),
        )
        text(
            x + 14,
            y + 17 + 17 * i,
            str(v),
            "Strong" if v else "Text",
            9.3,
            "#FFFFFF" if v == 12 else (ink if v else muted),
            "mid",
        )
x = L + 324
text(x, y + 15, "Table 1   /   Remaining budget", "Strong", 9.6, teal)
for k, s in enumerate(
    simpleSplit(
        "Rows give h and columns give e. A zero forces the right square. Each dark cell permits a path of length 12 in this graph.",
        "Text",
        10.3,
        D - 324,
    )
):
    text(x, y + 38 + k * 14, s, "Text", 10.3, muted)
text(x, y + 118, "Example along Figure 1", "Strong", 9.6, teal)
for j in range(3):
    text(
        x,
        y + 138 + j * 14,
        "   ".join(f"B({v}) = {B[int(v)]}" for v in pairs[2 * j : 2 * j + 2]),
        "Code",
        9.1,
        ink,
    )
figure(
    ["h / e   " + " ".join(f"{i:>2}" for i in range(10))]
    + [
        f"{i:>2}      " + " ".join(f"{x:>2}" for x in B[i * 10 : i * 10 + 10])
        for i in range(10)
    ]
)
cursor = y + 209
sub("5    Which pairs can finish twelve?")
para(
    "Propagate the set of all vertices along active edges twelve times, dropping sources with budget zero. Exactly seven possible endpoints remain. They are 55, 56, 57, 58, 59, 65 and 75. Both digits turn right at every endpoint and still turn right after one increment modulo ten. Two successive clockwise squares follow. This completes the upper-bound proof."
)
sub("A frequency bound")
para(
    "For n completed trips with L long ones, 6L is at most 5n + 12. Assign an integer credit C between 0 and 12 to each pair. An active edge costs at least one credit. An inactive step adds at most five and always takes four moves. Summing gives 6L + C(end) ≤ 5n + C(start). The accompanying verifier constructs C and checks every inequality."
)
para(
    "This coefficient is sharp for the graph. The verifier exhibits a 24-edge cycle with 20 active sources. Whether the physical walk can sustain that frequency is a separate question.",
    10.6,
    15,
)
end()
header(4, "Evidence and scope")
title("Checking the result")
sub("A finite witness from blank")
para(
    "The first run starts after 28,489,302 completed trips. Through its end the visited coordinates lie in x = -27 to 48 and y = -48 to 47. The two implementations check array bounds and simulate every move."
)
para(
    "The formal witness proves existence at move 388,971,120. The earlier start time and the claim that this is the first such run come from the exhaustive prefix scan. A 20,064-byte snapshot permits the 400-move example to be checked separately."
)
sub("Independent checks in the accompanying files")
para(
    "The standard-library Python script rebuilds the graph and checks all three tables against the Lean definitions. It also replays four stored boards. "
)
commands = [
    "python3 -B verify.py",
    "sh check.sh",
    "sh check.sh --witness",
    "c++ -O3 -std=c++17 first.cpp -o first && ./first",
]
bar(L, cursor - 8, D, 89, paper)
for j, t in enumerate(commands):
    text(L + 13, cursor + 9 + j * 19, t, "Code", 10.3, ink)
figure(commands)
cursor += 103
para(
    "The Lean 4.35.0 proof of the bound and the two squares uses the standard kernel. Its main declarations are PairBounds.limit and PairBounds.afterTwelve. The separate Replay.sharp theorem uses native_decide for one finite computation. This adds trust in the evaluator only for the witness. "
)
sub("What remains open")
para(
    "The seven endpoint pairs are an upper bound on possibilities. The examples realise 55, 65 and 75. Whether the other four can follow twelve long trips from blank remains open here. The frequency inequality concerns completed trips and gives no bound on their durations or on the time until the next outward step."
)
sub("Credit and context")
para(
    "Tim McNamara’s slow-grower census [2] prompted this investigation. The contour method and symmetry argument follow earlier work [1]. The two-digit bounds, formalisation and checks presented here are the responsibility of the author.",
    10.3,
    14.8,
    7,
)


def reference(label, url):
    global cursor
    text(L, cursor, label, "Text", 9.35, muted)
    text(L, cursor + 14, url, "Text", 9.35, teal)
    doc.linkURL(url, (L, Y - cursor - 17, R, Y - cursor - 3), relative=0)
    md.extend([label, "", url, ""])
    cursor += 34


reference(
    "[1]  D. Gale, J. Propp, S. Sutherland and S. Troubetzkoy. Further travels with my ant (1995).",
    "https://arxiv.org/abs/math/9501233",
)
reference(
    "[2]  Tim McNamara. Turmite autoresearch. GitHub repository.",
    "https://github.com/timClicks/turmite-autoresearch",
)
end()
doc.save()
(DIR / "TwelveTrips.md").write_text("\n".join(md) + "\n", encoding="utf-8")
