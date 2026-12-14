"""Extra consistency checks independent of the summary statistics."""

from crossing import (
    DATA,
    END,
    FIT,
    ROOT,
    events,
    read,
    strip,
    target,
    classify,
    geometry,
)
from coverage import proof
import hashlib, gzip, datetime as dt, sys
from collections import Counter


def manifest(path):
    count = 0
    for line in path.read_text().splitlines():
        h, n = line.split("  ", 1)
        assert hashlib.sha256((ROOT / n).read_bytes()).hexdigest() == h, n
        count += 1
    assert count
    return count


def register():
    files = [
        "design.sha256",
        "census.sha256",
        "assay.sha256",
        "replication/design.sha256",
        "replication/code.sha256",
    ]
    print("Registration hashes", sum(manifest(ROOT / f) for f in files))

    def clock(p):
        return dt.datetime.fromisoformat(p.read_text().strip().replace("Z", "+00:00"))

    before = clock(ROOT / "frozen.utc")
    second = ROOT / "replication"
    assert (
        before
        < clock(second / "frozen.utc")
        < clock(DATA / "prediction.utc")
        < clock(second / "prediction.utc")
    )
    for dest in (DATA, second):
        tested = {q["rule"] for q in read(dest / "predictions.csv")}
        planned = {
            w + "." + ext for w in tested for ext in ("checks", "events", "ledger")
        } | {"predictions.csv"}
        for line in (dest / "prediction-inputs.sha256").read_text().splitlines():
            h, n = line.split("  ", 1)
            planned.remove(n)
            raw = (
                (dest / n).read_bytes()
                if n == "predictions.csv"
                else gzip.decompress((dest / "early" / (n + ".gz")).read_bytes())
            )
            assert hashlib.sha256(raw).hexdigest() == h, n
        assert not planned
        print("Forecast hashes", dest.name, len(tested), "rules")


def old_certificates():
    stops = {
        q["word"]: q
        for q in read(DATA / "previous_stops.csv")
        if q["status"] == "highway"
    }
    final = {
        q["word"]: q
        for q in read(DATA / "previous_samples.csv")
        if q["word"] in stops and q["t"] == stops[q["word"]]["t"]
    }
    assert final.keys() == stops.keys() and len(stops) == 4
    for w, s in stops.items():
        proof(w, s, {k: int(v) for k, v in final[w].items() if k != "word"})
    print("Archived translating witnesses", len(stops))


def direct_templates():
    tests = 0
    for n in range(10, 61):
        s = 2 * n + 1
        for d in range(1, n):
            fields = strip(s, d)
            used = set()
            turns, colours = target(s, d)
            p = (n - 2 * d, n)
            h = 0
            # Use the widest permitted prior span in both directions.
            low, high, bottom, top = -n - 1, n - 1, -n, n
            for j, (t, c) in enumerate(zip(turns, colours, strict=True), start=1):
                used.add(p)
                assert fields[p] == int(c) and t == "LRR"[fields[p]]
                fields[p] += 1
                h = (h + (1 if t == "R" else -1)) % 4
                x, y = p
                p = ((x, y + 1), (x + 1, y), (x, y - 1), (x - 1, y))[h]
                x, y = p
                low = min(low, x)
                high = max(high, x)
                bottom = min(bottom, y)
                top = max(top, y)
                assert 1 + max(high - low, top - bottom) == s + int(j == len(turns))
            assert (p, h) == ((-n - 1, -n - 1), 2)
            assert (
                set(fields) == used
                and len(fields) + 1 == len(turns) == 4 * s - 4 * d - 2
            )
            tests += 1
    print("Synthetic strip tests", tests)


def direct_logs(dest, limit=100000):
    checks = Counter()
    for plan in read(dest / "predictions.csv"):
        w = plan["rule"]
        rows, _, _ = events(dest / "late", w, END)
        g = {}
        seen = set()
        positions = []
        raw = []
        x = y = h = left = right = bottom = top = 0
        arrivals = {1: 0}
        for t in range(limit + 1):
            p = x, y
            if p not in seen:
                seen.add(p)
                left = min(x, left)
                right = max(x, right)
                bottom = min(y, bottom)
                top = max(y, top)
                s = max(right - left, top - bottom) + 1
                if s not in arrivals:
                    e = rows[s]
                    assert (t, x, y, h, left, right, bottom, top, len(seen)) == (
                        e.t,
                        e.x,
                        e.y,
                        e.h,
                        e.l,
                        e.r,
                        e.b,
                        e.u,
                        e.area,
                    )
                    arrivals[s] = t
                    checks["arrivals"] += 1
            if t == limit:
                break
            positions.append(p)
            c = g.get(p, 0)
            raw.append(c)
            g[p] = (c + 1) % len(w)
            h = (h + (-1 if w[c] == "L" else 1)) % 4
            if h == 0:
                y += 1
            elif h == 1:
                x += 1
            elif h == 2:
                y -= 1
            else:
                x -= 1
        if s + 1 in rows:
            assert rows[s + 1].t > limit
        for odd in range(21, s + 1, 2):
            e = rows[odd]
            j = arrivals[odd]
            assert e.pre2 == positions[j - 2]
            until = min(limit, j + len(e.trace))
            assert raw[j:until] == [int(c, 16) for c in e.trace[: until - j]]
            support = dict.fromkeys(
                positions[j : min(until, arrivals.get(odd + 1, until))]
            )
            visits = Counter(positions[arrivals[odd - 1] : j])
            assert e.deltas[: len(support)] == tuple(visits[p] for p in support)
            checks["crossings"] += 1
            checks["read symbols"] += until - j
            checks["site counters"] += len(support)
        checks["starts"] += 1
    print("Direct prefix audits", dest.name, limit, dict(checks))


if __name__ == "__main__":
    register()
    old_certificates()
    direct_templates()
    for dest in (DATA, ROOT / "replication"):
        direct_logs(dest)
