"""Offline inspector built from the same physical stepper as the short witnesses."""

from pathlib import Path
import csv, json, sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "witness"))
from delayed import *


def collect(demo=False):
    cases = []

    def add(label, clock, f, count, level, pick, explain):
        runs = []
        for i in range(count):
            v = pair(f)
            path = home(f)
            entries = [x for x, y, h, c in path if y == level and h == 0]
            exits = [x for x, y, h, c in path if y == level - 1 and h == 2]
            require(len(entries) == len(exits))
            runs.append(
                dict(
                    start=clock,
                    points=path,
                    pre=divmod(v, 10),
                    post=divmod(pair(f), 10),
                    contacts=list(zip(entries, exits)),
                )
            )
            if clock:
                clock += len(path)
        cases.append(
            dict(
                label=label,
                kind="Measured" if clock else "Constructed",
                level=level,
                pick=pick,
                runs=runs,
                note=explain,
            )
        )

    if not demo:
        from splice import boards
        from centre_controls import CHANGES, T

        d = dict(boards("guard-clocks"))[T]

        def focus(label, t, d, n, pick, pose, offset, explain):
            add(label, t, d.copy(), n, 2, pick, explain)
            c = cases[-1]
            c.update(target=pose, offset=offset)
            for trip in c["runs"]:
                trip["contacts"] = [
                    [j] for j, p in enumerate(trip["points"]) if tuple(p[:3]) == pose
                ]

        from return_marker import prior, MARK, delay, T as marker_time

        focus(
            "The natural centre read",
            22930523353864,
            dict(boards("guard-clocks"))[22930523353864],
            2,
            2,
            (44, 0, 2),
            144,
            "Trip 1 opens the route at (37,3,S). On trip 2 the walker reads 6 at the centre, ten moves after (41,3,S). Two digits differ from the 13-read prediction. All turns match.",
        )
        start, waiting = prior()
        focus(
            "Two visits after a failed opening",
            start,
            waiting,
            10,
            8,
            MARK,
            232,
            "Trip 1 opens the route for 119 moves, then cuts it. Four squares and two 12-move trips follow. Trip 8 reads 4 at offset 232 and trip 9 reads 5 at offset 172. Trip 10 misses.",
        )
        focus(
            "Delay the turn at (42,6)",
            0,
            delay(dict(boards("guard-clocks"))[marker_time]),
            6,
            1,
            MARK,
            204,
            "Edited with reflection and balancing. At 204 the walker reads 9 instead of 1 and leaves west. It misses the marker. Reachability from blank is unknown.",
        )
        for changed in (False, True):
            t2 = 22731432764088
            a = dict(boards("guard-clocks"))[t2]
            if changed:
                for y in (3, -4):
                    for x in (40, -41):
                        a[ix(x, y)] -= 2
            focus(
                "Ten steps to the centre" if changed else "One move before the cut",
                0 if changed else t2,
                a,
                2,
                2 if changed else 1,
                (44, 0, 2),
                324 if changed else 138,
                "With reflected and balancing edits, the first trip has the same 300 poses. On trip 2 the port at 314 leads to digit 6 at 324. Reachability remains open."
                if changed
                else "At offset 138 the port opens. Offset 139 closes it. The next 644-move trip misses the centre.",
            )
        focus(
            "Release and arrival at (42,2,S)",
            22399200308000,
            dict(boards("release"))[22399200308000],
            2,
            2,
            (42, 2, 2),
            136,
            "Trip 1 opens the four-pose circuit at offset 161. All 24 later turn changes leave a route to the target. Trip 2 reads 0 there at offset 136.",
        )
        focus(
            "The nine reads before the cut",
            T,
            d,
            2,
            1,
            (44, 0, 2),
            156,
            "From offset 156 the reads are 117782052. The write at 162 opens a projected route to the centre. The write at 165 closes it. The next trip misses the centre.",
        )
        for bits, label in enumerate(
            ["", "Change (25,5) only", "Change (41,2) only", "Change both cells"], 0
        ):
            if bits == 0:
                continue
            u = d.copy()
            for j, (x, y, X) in enumerate(CHANGES):
                if not bits >> j & 1:
                    continue
                for z in (y, -1 - y):
                    u[ix(x, z)] -= 2
                    u[ix(X, z)] -= 2
            focus(
                label + " · with balancing edits",
                0,
                u,
                2,
                2,
                (44, 0, 2),
                176,
                "The edits include reflected and balancing cells. Trip 1 keeps all 468 poses. Only the combined changes reach the centre on trip 2. Reachability of these boards from blank is unknown.",
            )
        focus(
            "Earlier centre contact",
            20071332007364,
            dict(boards("prior-centre"))[20071332007364],
            2,
            2,
            (44, 0, 2),
            172,
            "The preceding square opens a connection that survives. The actual centre read is 5 at offset 172.",
        )
    t = 21136968641932
    add(
        "The interrupted shift",
        t,
        field(t),
        9,
        2,
        9,
        "Trips 5 and 6 leave the strip untouched. Trip 9 enters two columns farther east and returns two farther west.",
    )
    for g in (76, 66, 65):
        k, n = setting(g)
        f = bytearray(20064)
        for x, y, c in json.loads((P / f"free-{g}-{n}.json").read_text()):
            f[ix(x, y)] = f[ix(x, -1 - y)] = c
        add(
            f"Group {g} · second shift",
            0,
            f,
            n,
            3,
            n,
            f"After 12 entries, {n - 13} trips miss the strip. Contact 13 enters at x = 3 and lands at x = −6. This board passes the conservation tests. Reachability from blank is open.",
        )
    for c in (1, 2):
        f = field(t)
        for y, row in enumerate([[1, 2, c, 5, 1], [1, 2, 2, 5, 2, 1]]):
            for x, d in enumerate(row, -3):
                f[ix(x, y)] = f[ix(x, -y - 1)] = d
        gap = 3 * c
        add(
            f"One gap after contact {gap}",
            0,
            f,
            8,
            2,
            8,
            "Changing one mirrored pair moves the gap. The two controls give the same strip reads as the measured shift. These raw interior edits fail the conservation tests.",
        )
    if not demo:
        raw = (P / "gaps.bin").read_bytes()
        for i, r in enumerate(csv.DictReader((P / "gaps.csv").open())):
            if r["inlets"] == "2" and r["landings"] == "1" and r["gap_after"] == "6":
                add(
                    "One gap · correct inlet only",
                    int(r["first"]),
                    bytearray(raw[i * 20064 : (i + 1) * 20064]),
                    8,
                    2,
                    8,
                    "One trip misses the strip after contact six. The next trip enters at +2 but lands at +1. Compare this with the two-gap example that lands at −3.",
                )
                break
        for i, r in enumerate(csv.DictReader((P / "height-three.csv").open())):
            t = int(r["first"])
            n = 7 + len(r["silent"].split())
            add(
                f"Height three · sequence {i + 1}",
                t,
                field(t),
                n,
                3,
                n,
                f"The actual first six trips enter at x = −1. On a separate copy, an entrance at x = 1 after trip six lands at x = {r['exit_if_shifted']}. Here you can inspect what actually happened.",
            )
        for r in csv.DictReader((P / "examples.csv").open()):
            t = int(r["first"])
            add(
                f"Twelve trips · pair {r['final']}",
                t,
                field(t),
                13 + int(r["forced_squares"]),
                2,
                13,
                "After twelve longer trips, the two neighbouring digits force repeated right squares. Follow them until one changes turn.",
            )
    return cases


def render(demo=False):
    template = Path(__file__).with_name("viewer.html").read_text()
    return template.replace(
        "@@DATA@@", json.dumps(collect(demo), separators=(",", ":"), ensure_ascii=False)
    )


if __name__ == "__main__":
    if "--verify" in sys.argv:
        require(render() == Path("report/inspect.html").read_text())
        print("Inspector matches witness boards.")
    elif "--demo" in sys.argv:
        Path("work/demo.html").write_text(render(True))
    else:
        Path("report/inspect.html").write_text(render())
