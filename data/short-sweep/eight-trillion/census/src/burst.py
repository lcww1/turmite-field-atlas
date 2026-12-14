"""Check a finite four-side pattern on the independently replayed K = 4 excursion."""

from crossing import ROOT, read, save
from figures import Figure, teal, rust, ink, muted, paper, line
import gzip, sys

out = ROOT / "followup"
rule = "LLLRLLRLLLL"


def tape(q):
    a = q[273]
    g = {}
    letters = ".0123456789A"
    lines = gzip.decompress((out / "field.txt.gz").read_bytes()).decode().splitlines()
    assert len(lines) == a["ymax"] - a["ymin"] + 1
    for y, row in enumerate(lines, a["ymin"]):
        assert len(row) == a["xmax"] - a["xmin"] + 1
        for x, ch in enumerate(row, a["xmin"]):
            if ch != ".":
                g[x, y] = letters.index(ch) - 1
    assert len(g) == a["area"]
    x, y, h = a["x"], a["y"], a["h"]
    left, right = min(x for x, y in g), max(x for x, y in g)
    bottom, top = min(y for x, y in g), max(y for x, y in g)
    assert (left, right, bottom, top) == (a["xmin"], a["xmax"], a["ymin"], a["ymax"])
    assert (x, y) in g and g[x, y] == 0
    t = a["t"]
    side = 273
    stream = gzip.decompress((out / "reads.txt.gz").read_bytes()).decode().strip()
    assert len(stream) == q[468]["t"] - t == 1404266
    for c in stream:
        assert g[x, y] == int(c, 16)
        z = g[x, y]
        g[x, y] = (z + 1) % len(rule)
        h = (h + (1 if rule[z] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[h]
        y += (1, 0, -1, 0)[h]
        t += 1
        if (x, y) not in g:
            g[x, y] = 0
            left = min(left, x)
            right = max(right, x)
            bottom = min(bottom, y)
            top = max(top, y)
            n = 1 + max(right - left, top - bottom)
            if n > side:
                assert n == side + 1
                side = n
                assert q[side] == dict(
                    t=t,
                    side=side,
                    area=len(g),
                    x=x,
                    y=y,
                    h=h,
                    xmin=left,
                    xmax=right,
                    ymin=bottom,
                    ymax=top,
                )
    assert side == 468 and t == q[468]["t"]
    print("Replayed", len(stream), "raw departures, T(273) through T(468).")


def table(q, check):
    rows = []
    for s in range(281, 470):
        a, b, c = q[s - 8], q[s - 4], q[s]
        delta = lambda key: c[key] - 2 * b[key] + a[key]
        outward = 1 if s % 2 else -1
        pose = (
            c["h"] == b["h"] == (0 if s % 2 else 2)
            and c["x"] - b["x"] == c["y"] - b["y"] == outward * 2
        )
        box = all(
            c[k] - b[k] == d
            for k, d in [("xmin", -2), ("xmax", 2), ("ymin", -2), ("ymax", 2)]
        )
        rows.append(
            dict(
                start_side=s - 8,
                middle_side=s - 4,
                end_side=s,
                d2_time=delta("t"),
                d2_area=delta("area"),
                shifted_pose=int(pose),
                expanded_box=int(box),
                agree=int(delta("t") == 432 and delta("area") == 36 and pose and box),
            )
        )
    relations = {r["end_side"]: r for r in rows}
    full = [r for r in rows if 341 <= r["end_side"] <= 406]
    assert len(full) == 66 and all(r["agree"] for r in full)
    assert relations[340]["d2_time"] == 384
    assert all(
        (r["d2_time"], r["d2_area"], r["shifted_pose"], r["expanded_box"])
        == (440, 36, 1, 1)
        for r in rows
        if 407 <= r["end_side"] <= 410
    )
    assert (
        relations[411]["d2_time"],
        relations[411]["d2_area"],
        relations[411]["shifted_pose"],
        relations[411]["expanded_box"],
    ) == (57370, -128, 0, 0)
    # Independently check all initial phases with their respective intercepts and slopes.
    for start in range(333, 337):
        a, b = q[start], q[start + 4]
        for j, s in enumerate(range(start, 407, 4)):
            assert q[s]["t"] == a["t"] + (b["t"] - a["t"]) * j + 216 * j * (j - 1)
            assert q[s]["area"] == a["area"] + (b["area"] - a["area"]) * j + 18 * j * (
                j - 1
            )
            assert q[s]["h"] == a["h"] == (0 if s % 2 else 2)
            for key in ["x", "y"]:
                assert q[s][key] == a[key] + (2 if s % 2 else -2) * j
            for key in ["xmin", "xmax", "ymin", "ymax"]:
                assert q[s][key] == a[key] + (-2 if key.endswith("min") else 2) * j
    save(out / "four-side.csv", rows, check)
    a, b = q[333], q[337]
    assert a["area"] == 82235 and b["area"] - a["area"] == 1978
    assert a["xmax"] - a["xmin"] + 1 == 270 and a["ymax"] - a["ymin"] + 1 == 333
    hypothetical = lambda j: 82235 + 1978 * j + 18 * j * (j - 1)
    first = next(j for j in range(500) if hypothetical(j) > (333 + 4 * j) ** 2)
    early = next(
        j for j in range(500) if hypothetical(j) > (333 + 4 * j) * (270 + 4 * j)
    )
    assert (first, hypothetical(first), (333 + 4 * first) ** 2) == (
        389,
        3568453,
        3568321,
    )
    assert (early, hypothetical(early), (333 + 4 * early) * (270 + 4 * early)) == (
        242,
        1610707,
        1610638,
    )
    print(
        "Four-side differences agree at 341–406, diverge at 407. Indefinite area recurrence impossible."
    )


def figure(q):
    a = Figure(
        "A regular burst with a measurable end",
        "After a long wait at side 272, the K = 4 walk reached sides 273 through 468 in about 1.4 million moves. The second difference in first arrival times breaks at side 407.",
        637,
    )
    a.text(
        36,
        79,
        "Eleven letters, gap 3, K = 4. The interval begins at move 31,375,401,322. The highlighted portion covers sides 333 through 406.",
        18,
        muted,
    )
    a.text(37, 125, "First arrivals in the burst", 21, ink, 700)
    a.text(767, 125, "Observed four-side differences", 21, ink, 700)
    x = lambda s: round(91 + 587 * (q[s]["t"] - q[273]["t"]) / 1404266, 3)
    y = lambda s: round(454 - 284 * (s - 273) / 195, 3)
    a.rect(x(333), 159, x(406) - x(333), 305, "#deeee8")
    for s in [273, 300, 333, 370, 406, 440, 468]:
        a.rect(91, y(s), 587, 1, line)
        a.text(77, y(s) + 5, s, 15, ink, 400, "end")
    for v in range(0, 1400001, 350000):
        u = round(91 + 587 * v / 1404266, 3)
        a.rect(u, 159, 1, 305, line)
        a.text(u, 487, format(v / 1e6, ".2f"), 15, ink, 400, "middle")
    for lo, hi, c in [(273, 333, muted), (333, 406, teal), (406, 468, muted)]:
        path = f"M{x(lo)} {y(lo)}" + "".join(
            f" H{x(i)} V{y(i)}" for i in range(lo + 1, hi + 1)
        )
        a.svg.append(f'<path d="{path}" stroke="{c}" stroke-width="3.5" fill="none"/>')
    for s, c in [(333, teal), (406, teal), (407, rust)]:
        a.svg.append(f'<circle cx="{x(s)}" cy="{y(s)}" r="4.5" fill="{c}"/>')
    a.text(386, 520, "Millions of moves since side 273", 16, ink, 600, "middle")
    for u, lab in [(767, "Last side"), (1050, "Time"), (1218, "Area")]:
        a.text(u, 183, lab, 17, muted, 600, "start" if u == 767 else "end")
    for i, (span, t, z, c) in enumerate(
        [
            ("340", "384", "36", muted),
            ("341–406", "432", "36", teal),
            ("407–410", "440", "36", rust),
            ("411", "57,370", "−128", rust),
        ]
    ):
        Y = 225 + i * 46
        a.rect(767, Y - 29, 478, 1, line)
        for u, value in [(767, span), (1050, t), (1218, z)]:
            a.text(u, Y, value, 20, c, 600, "start" if u == 767 else "end")
    a.text(767, 424, "Compare three arrivals four sides apart.", 17, ink, 600)
    a.text(767, 454, "For sides 399, 403 and 407 the last jump", 17, muted)
    a.text(767, 481, "took eight more moves than expected.", 17, muted)
    a.text(
        36,
        567,
        "For the row ending at s, the difference is T(s) − 2T(s−4) + T(s−8), and likewise for visited area at first arrival.",
        16,
        muted,
    )
    a.text(
        36,
        600,
        "The area pattern could never continue indefinitely. Its quadratic growth would eventually exceed the available square.",
        16,
        muted,
    )
    a.save(out / "burst.svg")


def main(check, paired=out):
    arrivals = read(out / "burst-arrivals.csv")
    assert len(arrivals) == 469
    assert arrivals == read(paired / (rule + ".arrivals.csv"))[:469]
    q = {int(r["side"]): {k: int(v) for k, v in r.items()} for r in arrivals}
    assert set(q) == set(range(1, 470))
    tape(q)
    table(q, check)
    figure(q)


if __name__ == "__main__":
    if sys.argv[1:2] == ["--collect"]:
        from pathlib import Path

        raw = Path(sys.argv[2])
        (out / "burst-arrivals.csv").write_bytes((raw / "arrivals.csv").read_bytes())
        for name in ["reads.txt", "field.txt"]:
            (out / (name + ".gz")).write_bytes(
                gzip.compress((raw / name).read_bytes(), mtime=0)
            )
        main(False, Path(sys.argv[3]) if len(sys.argv) > 3 else out)
    else:
        main("--check" in sys.argv)
