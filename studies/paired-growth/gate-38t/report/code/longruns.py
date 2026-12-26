"""Join the forward scan to the independent backward scan of lower tracts."""

from walk21 import *
import sys

WIT = Path("report/witness")
sys.path.insert(0, str(WIT))
import pairs


def check(live=False):
    pairs.test()
    forward = Counter()
    edges = Counter()
    finishes = Counter()
    n = short = expected_rank = 0
    records = []
    expected_time = ORIGIN
    expected = T0
    chosen = {}
    for b in sorted(Path("work/backruns").glob("*/ok")):
        a = Path("work/streaks") / b.parent.name / "ok"
        if not a.exists():
            break
        q = list(map(int, a.read_text().split()))
        if q[0] != expected:
            break
        need(
            a.read_bytes() == b.read_bytes()
            and (q[10], q[12]) == (expected_time, expected_rank),
            "block",
        )
        run = Counter()
        for line in csv.reader(a.with_name("runs").open()):
            k, m, count, t = map(int, line)
            need(0 <= k <= m <= 12, "length")
            forward[k, m] += count
            run[k] += count
        prev = sum(edges.values())
        for line in csv.reader(a.with_name("edges").open()):
            v, w, large, count = map(int, line)
            need(
                w in pairs.EDGES[v] and (not large or pairs.active(v)),
                "transition",
                line,
            )
            edges[v, w, large] += count
        got = int(b.with_name("short").read_text())
        need(
            got == run[0]
            and sum(run.values()) == sum(edges.values()) - prev == q[13] - q[12],
            "counters",
        )
        short += got
        data = b.with_name("homes.bin").read_bytes()
        count = 0
        for row in csv.reader(b.with_name("starts").open()):
            t, i, stop, off = map(int, row)
            need(i + 12 > q[12] and i + 12 <= q[13] and off == SIZE * count, "rank")
            d = data[off : off + SIZE]
            need(len(d) == SIZE and max(d) < 10 and (t - ORIGIN) % 8 == 4 * (i % 2), "field")
            f = bytearray(d)
            trips, initial, final, delay = pairs.replay(f)
            path = [p for u in trips for p in u]
            need(
                t + len(path) == stop and t >= ORIGIN and stop + 4 * delay <= T1,
                "clock",
            )
            # Test the first further trip too. A left square can also be short.
            following = pairs.home(f)
            need(stop + 4 * delay + len(following) <= T1, "following")
            budget = pairs.budget(initial)
            need(budget == 12, "budget")
            count += 1
            finishes[final] += 1
            h_count = sum(v[:2] == (0, 0) for v in path)
            e_count = sum(v[:2] == (1, 0) for v in path)
            need(
                h_count + e_count >= 18 and h_count + e_count + delay >= 24,
                "central departure bound",
            )
            records.append(
                dict(
                    first=t,
                    rank=i,
                    after=stop,
                    initial=f"{initial:02}",
                    final=final,
                    forced_squares=delay,
                    home_visits=h_count,
                    east_visits=e_count,
                    excess=h_count + e_count + delay - 24,
                    next_length=len(following),
                    moves=len(path),
                    peak_y=max(z[1] for z in path),
                    lengths=" ".join(str(len(q)) for q in trips),
                )
            )
            if final not in chosen or t < chosen[final][0]:
                chosen[final] = (t, d)
        need(count == run[12] and len(data) == count * SIZE, "twelves")
        n += 1
        expected, expected_rank, expected_time = q[5], q[13], q[11]
    need(sum(edges.values()) == sum(forward.values()) == expected_rank, "sum")
    ll = expected_rank - short
    need(ll == sum(n for (v, w, k), n in edges.items() if k), "long")
    records.sort(key=lambda r: r["first"])
    need(len(set(z["first"] for z in records)) == len(records), "unique")
    print(
        "Blocks",
        n,
        "through",
        expected_time,
        "completed",
        expected_rank,
        "short",
        short,
        "long",
        ll,
        "twelves",
        len(records),
        "final",
        finishes,
        Counter(r["excess"] for r in records),
    )
    if live:
        return
    need(n == 100 and expected == T1, "end clock")
    save("twelve.csv", records)
    save(
        "lengths.csv",
        [
            dict(long_suffix=k, active_suffix=j, count=c)
            for (k, j), c in sorted(forward.items())
        ],
    )
    save(
        "pair-edges.csv",
        [
            dict(source=f"{v:02}", target=f"{w:02}", long=k, count=c)
            for (v, w, k), c in sorted(edges.items())
        ],
    )
    sample = []
    for v, (t, d) in sorted(chosen.items()):
        (WIT / f"{t}.bin").write_bytes(d)
        sample.append(next(r for r in records if r["first"] == t))
    csvout("examples.csv", sample, ",".join(records[0]))
    (WIT / "examples.csv").write_bytes((P / "examples.csv").read_bytes())
    save(
        "pair-table.csv",
        [
            dict(
                home=v // 10,
                east=v % 10,
                budget=pairs.budget(v),
                age=pairs.age(v),
                credit=pairs.CREDIT[v],
                edges=" ".join(f"{w:02}" for w in sorted(pairs.EDGES[v])),
            )
            for v in range(100)
        ],
    )


if __name__ == "__main__":
    check("--live" in sys.argv)
