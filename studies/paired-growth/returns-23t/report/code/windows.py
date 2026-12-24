"""Check every change of projected access to the two targets, including the inner walks."""

from guards import *
import subprocess


def check(live):
    now = ORIGIN
    f = digitfield(cuts(R, seed())[1])
    covers = []
    inner = {}
    out = []
    targets = [CENTRE, KEY]

    def gap(t, b):
        if t == now:
            need(f == b, "consecutive", t)
            return
        need(t > now, "order")
        for p in targets:
            path = orbit(p, f)
            m = min(map(radius, path))
            covers.append(
                dict(
                    start=now,
                    end=t,
                    target=p,
                    minimum=m,
                    method="outer" if m >= 34 else "physical",
                )
            )
            if m >= 34:
                need(path == orbit(p, b) and H not in path, "protection", now)
                continue
            dst = Path("work/window.bin")
            job = subprocess.run(
                ["work/window", str(now), str(t), str(ix(p)), str(p[2]), dst],
                input=f + b,
                stdout=subprocess.PIPE,
                check=True,
            )
            labels = []
            for line in job.stdout.splitlines():
                u, a, k, h, c, yes = map(int, line.split())
                if not labels or a != labels[-1]:
                    labels.append(a)
                out.append(
                    dict(
                        home=a,
                        clock=u,
                        site=(k % 132 - 55, k // 132 - 76, h),
                        read=c,
                        target=p,
                        opened=yes,
                    )
                )
            data = dst.read_bytes()
            need(len(data) == SIZE * len(labels), "boards")
            for i, a in enumerate(labels):
                d = bytearray(data[i * SIZE : (i + 1) * SIZE])
                inner[a] = d
                cmp = [(v["clock"], v["opened"]) for v in changes(a, d, [p])]
                need(
                    cmp
                    == [
                        (r["clock"], r["opened"])
                        for r in out
                        if r["home"] == a and r["target"] == p
                    ],
                    "independent gap windows",
                )

    used = set()
    for t, r, b in frames():
        if t in used:
            continue
        used.add(t)
        gap(t, b)
        f = b.copy()
        tr = tape(H, f)
        now = t + len(tr)
        sites = {q[:2] for p in targets for q in orbit(p, b)}
        if any(q[:2] in sites and c in (0, 4) for q, c in tr):
            out.extend(changes(t, b, targets))
    if not live:
        q = list(scans())[-1]
        t, d = cuts(R, q)
        need(q["t"] == T1, "end")
        if t >= now:
            gap(t, digitfield(d))
            f = digitfield(d)
            if t < T1:
                out.extend(changes(t, f, targets))
    out = sorted([r for r in out if T0 <= r["clock"] < T1], key=lambda r: r["clock"])
    for p in targets:
        connected = False
        for r in out:
            if r["target"] == p:
                need(bool(r["opened"]) != connected, "toggle", r)
                connected = not connected
        if not live:
            need((H in orbit(p, digitfield(board(q)))) == connected, "endpoint")
    w = Path("report/witness")
    (w / "inner.txt").write_text("".join(str(t) + "\n" for t in sorted(inner)))
    (w / "inner.bin").write_bytes(b"".join(inner[t] for t in sorted(inner)))
    print(
        "Full gaps",
        [(r["start"], r["end"]) for r in covers if r["method"] == "physical"],
    )
    for r in out:
        print(*(r[k] for k in ("home", "clock", "site", "read", "target", "opened")))
    if not live:
        needed = {r["home"] for r in out if r["target"] == CENTRE}
        chosen = {u: f for u, n, f in frames() if u in needed}
        chosen.update({u: f for u, f in inner.items() if u in needed})
        need(set(chosen) == needed, "centre boards")
        (w / "centre-windows.txt").write_text(
            "".join(str(u) + "\n" for u in sorted(chosen))
        )
        (w / "centre-windows.bin").write_bytes(
            b"".join(chosen[u] for u in sorted(chosen))
        )
        save("coverage.csv", covers)
        csvout(
            "all-windows.csv",
            [
                {k: r[k] for k in ("home", "clock", "site", "read", "target", "opened")}
                for r in out
            ],
            "home,clock,site,read,target,opened",
        )


if __name__ == "__main__":
    check("--live" in sys.argv)
