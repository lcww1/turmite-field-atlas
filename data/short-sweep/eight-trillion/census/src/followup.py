"""Matched trajectories and exact rolling decade labels, using every recorded side change."""

from crossing import DATA, ROOT, read, save
from figures import Figure, ink, muted, teal, rust, paper, line
from bisect import bisect_right
from pathlib import Path
import math, sys

directory = ROOT / "followup"
words = {3: "LLLLRLLRLLL", 4: "LLLRLLRLLLL"}
final = 10**12
decimal = lambda x: format(x, ".10f")


def states(w, suffix):
    return [
        {k: int(v) for k, v in q.items()}
        for q in read(directory / (w + "." + suffix + ".csv"))
    ]


def label(lo, hi):
    # This comparison is exact and avoids decisions at rounded decimal slopes.
    return "slow" if hi**5 < 10 * lo**5 else "growing"


def build(k, w):
    samples = states(w, "states")
    events = states(w, "arrivals")
    assert [a["side"] for a in events] == list(range(1, samples[-1]["side"] + 1))
    assert [q["t"] for q in samples] == [
        j * 10**m for m in range(4, 10) for j in range(100, 1000)
    ] + [final]
    times = [a["t"] for a in events]
    assert times[0] == 0 and all(a < b for a, b in zip(times, times[1:]))
    for q in samples:
        assert q["side"] == bisect_right(times, q["t"])
    series = {}
    for q in samples + events:
        t = q["t"]
        if t in series:
            assert q == series[t]
        series[t] = q
    last = None
    for t, b in sorted(series.items()):
        width = b["xmax"] - b["xmin"] + 1
        height = b["ymax"] - b["ymin"] + 1
        assert max(width, height) == b["side"]
        assert b["side"] <= b["area"] <= width * height
        assert (
            -4095 < b["xmin"] <= b["x"] <= b["xmax"] < 4095
            and -4095 < b["ymin"] <= b["y"] <= b["ymax"] < 4095
        )
        assert (b["x"] + b["y"] - t) % 2 == (b["h"] - t) % 2 == 0
        if last:
            assert 0 <= b["area"] - last["area"] <= t - last["t"]
            assert all(last[z] <= b[z] for z in ["xmax", "ymax"]) and all(
                last[z] >= b[z] for z in ["xmin", "ymin"]
            )
        last = b
    common = [q for q in read(DATA / "new_samples.csv") if q["word"] == w]
    assert len(common) == 6
    for q in common:
        b = series[int(q["t"])]
        assert all(
            b[z] == int(q["heading" if z == "h" else z]) for z in b if z != "side"
        )
    # Base u and final endpoint 10u are integers. The side at u changes
    # at T(s), and the side at 10u at ceil(T(s)/10).
    a = 10**8
    b = 10**11
    starts = sorted(
        {a, b + 1} | {x for t in times for x in (t, (t + 9) // 10) if a < x <= b}
    )
    spans = []
    labels = []
    for j, nxt in zip(starts, starts[1:]):
        lo, hi = bisect_right(times, j), bisect_right(times, 10 * j)
        assert lo == bisect_right(times, nxt - 1) and hi == bisect_right(
            times, 10 * (nxt - 1)
        )
        kind = label(lo, hi)
        v = dict(
            K=k,
            first_end=10 * j,
            last_end=10 * (nxt - 1),
            initial=lo,
            terminal=hi,
            slope=decimal(math.log10(hi / lo)),
            label=kind,
        )
        spans.append(v)
        if not labels or labels[-1]["label"] != kind:
            labels.append(
                dict(K=k, first_end=v["first_end"], last_end=v["last_end"], label=kind)
            )
        else:
            labels[-1]["last_end"] = v["last_end"]
    assert spans[0]["first_end"] == 10**9 and spans[-1]["last_end"] == final
    endpoints = []
    for j in range(7, 13):
        t = 10**j
        old = series[t // 10]
        z = series[t]
        side = z["side"]
        n = side - old["side"]
        intervals = [(times[i] - times[i - 1], i) for i in range(old["side"], side)]
        longest = max(intervals) if intervals else ("", "")
        width = z["xmax"] - z["xmin"] + 1
        height = z["ymax"] - z["ymin"] + 1
        endpoints.append(
            dict(
                K=k,
                rule=w,
                end=t,
                from_side=old["side"],
                side=side,
                added_sides=n,
                side_slope=decimal(math.log10(side / old["side"])),
                label=label(old["side"], side),
                from_area=old["area"],
                area=z["area"],
                area_slope=decimal(math.log10(z["area"] / old["area"])),
                width=width,
                height=height,
                fill=decimal(z["area"] / (width * height)),
                longest_completed_wait=longest[0],
                from_lower_side=longest[1],
                last_arrival=times[side - 1],
                open_wait=t - times[side - 1],
            )
        )
    return endpoints, spans, labels


def chart(spans):
    a = Figure(
        "How long does the difference between two starting colours last?",
        "At every integer start u, compare the longer side at 10u to the longer side at u. All changes are reconstructed from the first arrival at each side.",
        712,
    )
    a.text(
        36,
        80,
        "Eleven letters, gap 3. Every point compares the longer side at the displayed clock with its value one decade earlier.",
        18,
        muted,
    )
    for k, x, c in [(3, 37, teal), (4, 411, rust)]:
        a.rect(x, 109, 33, 4, c)
        a.text(x + 45, 117, f"K = {k}    {words[k]}", 17, c, 600, "start", True)
    a.text(837, 117, "Dotted line marks the 0.20 cutoff", 17, muted)
    left = 97
    top = 180
    bottom = 573
    right = 1272
    maxs = max(
        0.30, 0.05 * math.ceil((0.012 + max(float(q["slope"]) for q in spans)) / 0.05)
    )
    X = lambda dt: round(left + (right - left) * (math.log10(dt) - 9) / 3, 3)
    Y = lambda z: round(bottom - (bottom - top) * z / maxs, 3)
    a.rect(X(10**11), top, right - X(10**11), bottom - top, "#eff3ed")
    a.text(37, 157, "Side slope", 16, ink, 600)
    a.text(
        (right + X(10**11)) / 2, 157, "Exploratory extension", 16, muted, 600, "middle"
    )
    for j in range(0, round(maxs / 0.05) + 1):
        y = Y(0.05 * j)
        if j == 4:
            a.svg.append(
                f'<path d="M{left} {y} H{right}" stroke="{ink}" stroke-width="2" stroke-dasharray="4 5" />'
            )
        else:
            a.rect(left, y, right - left, 1, line)
        a.text(left - 14, y + 5, "%.2f" % (j * 0.05), 15, ink, 400, "end")
    for t, lab in [(10**9, "1B"), (10**10, "10B"), (10**11, "100B"), (10**12, "1T")]:
        x = X(t)
        a.rect(x, top, 1, bottom - top, line)
        a.text(x, bottom + 28, lab, 16, ink, 600, "middle")
    for k, c in [(3, teal), (4, rust)]:
        rows = [q for q in spans if q["K"] == k]
        coords = f"M{left} {Y(float(rows[0]['slope']))}"
        for q in rows[1:]:
            coords += f" H{X(q['first_end'])} V{Y(float(q['slope']))}"
        coords += f" H{right}"
        a.svg.append(
            f'<path fill="none" stroke="{c}" stroke-width="2.5" d="{coords}"/>'
        )
        for t in [10**9, 10**10, 10**11, 10**12]:
            q = next(r for r in rows if r["first_end"] <= t <= r["last_end"])
            a.svg.append(
                f'<circle cx="{X(t)}" cy="{Y(float(q["slope"]))}" r="6" stroke="{paper}" stroke-width="1.6" fill="{c}"/>'
            )
    a.text(685, 631, "End of decade in moves", 17, ink, 600, "middle")
    a.text(
        36,
        669,
        "The slope is log₁₀ of the side ratio. Each horizontal segment holds between first arrivals or their tenfold shifts.",
        16,
        muted,
    )
    a.text(
        36,
        695,
        "The two starts were selected after observing 100 billion moves. Adjacent windows overlap.",
        16,
        muted,
    )
    a.save(directory / "rolling.svg")


if __name__ == "__main__":
    tab = []
    spans = []
    labels = []
    for k, w in words.items():
        e, s, m = build(k, w)
        tab.extend(e)
        spans.extend(s)
        labels.extend(m)
        print(
            "Matched follow-up",
            k,
            "through",
            e[-1]["end"],
            "sides",
            e[-1]["from_side"],
            e[-1]["side"],
            "slope",
            e[-1]["side_slope"],
            e[-1]["label"],
        )
    for table, rows in [("endpoints", tab), ("decades", spans), ("episodes", labels)]:
        save(directory / (table + ".csv"), rows, "--check" in sys.argv)
    chart(spans)
