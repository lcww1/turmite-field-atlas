"""Classify every outcome after six matching strip contacts, joining boundaries."""

from walk21 import *


def collect(live=False):
    history = defaultdict(list)
    rows = []
    expected = T0

    def score(a, b, chunk):
        if len(chunk) < 6:
            return
        t0, i0, u, _, _ = chunk[0]
        if not all(z[2:] == [u, u - 1, 1] for z in chunk[:6]):
            return
        t5, i5 = chunk[5][:2]
        continuous = int(i5 - i0 == 5)
        skipped = [y[1] - x[1] - 1 for x, y in zip(chunk[:5], chunk[1:6])]
        clocks = [y[0] - x[0] for x, y in zip(chunk[:5], chunk[1:6])]
        need(
            all(x % 2 == 0 for x in skipped) and all(v % 8 == 4 for v in clocks),
            "spacing",
            chunk,
        )
        if len(chunk) == 7:
            t, i, x, y, n = chunk[6]
            gap = i - i5 - 1
            if x == u:
                need(gap % 2 == 0 and (t - t5) % 8 == 4, "same arrival")
            if n != 1:
                out = "multiple"
            elif y == -999:
                out = "no exit"
            elif x == u + 2:
                out = "match" if y == u - 3 else "shift only"
            elif x == u and y == u - 1:
                out = "repeat"
            elif x == u:
                out = "same entry"
            else:
                out = "other entry"
        else:
            t = i = x = y = n = gap = ""
            out = "pending"
        rows.append(
            dict(
                side=["top", "east"][a],
                line=b,
                first=t0,
                sixth=t5,
                rank=i0,
                sixth_rank=i5,
                consecutive=continuous,
                interruptions=" ".join(map(str, skipped)),
                separations=" ".join(map(str, clocks)),
                inlet=u,
                next_contact=t,
                next_rank=i,
                silent=gap,
                entries=n,
                next_inlet=x,
                exit=y,
                shifted=int(x == u + 2),
                outcome=out,
            )
        )

    for f in sorted(Path("work/follow").glob("*/ok")):
        z = list(map(int, f.read_text().split()))
        if z[0] != expected:
            break
        if live and not (Path("work/inlets") / f.parent.name / "ok").exists():
            break
        expected = z[5]
        need(
            f.with_name("seams").read_bytes()
            == (Path("work/inlets") / f.parent.name / "seams").read_bytes(),
            "independent seam",
            f,
        )
        for row in csv.reader(f.with_name("sequences").open()):
            a, b, *values = map(int, row)
            need(len(values) == 35, "record")
            score(a, b, [values[j : j + 5] for j in range(0, 35, 5)])
        seams = defaultdict(list)
        for row in csv.reader(f.with_name("seams").open()):
            a, b, k, *values = map(int, row)
            seams[a, b].append(values)
        for (a, b), items in seams.items():
            old = history[a, b]
            both = old + items[:6]
            for j in range(6, len(both)):
                score(a, b, both[j - 6 : j + 1])
            history[a, b] = (old + items)[-6:]
    for (a, b), old in history.items():
        score(a, b, old)
    rows.sort(key=lambda v: (v["first"], v["side"], v["line"]))
    if not live:
        need(expected == T1, "incomplete")
        for s in read(P / "cadence.csv"):
            seq = [
                r
                for r in rows
                if r["side"] == s["side"]
                and r["line"] == int(s["line"])
                and (r["consecutive"] or s["mode"] == "allow_silent")
            ]
            need(len(seq) == int(s["six"]), "six", s, len(seq))
            need(
                sum(
                    r["outcome"] == "match"
                    and (r["silent"] == 0 or s["mode"] == "allow_silent")
                    for r in seq
                )
                == int(s["shift"]),
                "seven",
            )
        save("after-six.csv", rows)
    print("through", expected)
    for strict in (True, False):
        test = [r for r in rows if not strict or r["consecutive"]]
        now = [r for r in test if not strict or r["silent"] == 0]
        print(
            "adjacent" if strict else "contact",
            len(test),
            "immediate" if strict else "total",
            len(now),
            Counter(r["outcome"] for r in now),
            "first inlet shifted",
            sum(r["shifted"] for r in now),
        )
    return rows


if __name__ == "__main__":
    collect("--live" in sys.argv)
