"""Recompute scores and replay evidence without the live run directories."""

from score28 import *
from observe import board, pose, R, H
import local4


def numeric(r):
    def one(k, v):
        if k in ("group", "bridges") or k.endswith(("_sites", "_leads")):
            return v
        if not v:
            return None if k in ("estimate", "recomputed") else ""
        try:
            return int(v)
        except ValueError:
            return float(v)

    return {k: one(k, v) for k, v in r.items()}


def ident(r):
    return r["group"], int(r["trial"])


def verify(v, path):
    want = read(path)
    got = [{k: str(x) if x is not None else "" for k, x in r.items()} for r in v]
    need(got == want, path, len(v), len(want))


def arm(j, r, b):
    m = {k: r[k] for k in "group trial strict x y rotation home end matched".split()}
    return arcs28.trace(m, bytearray(b[20064 * j : 20064 * (j + 1)]))


def compute(folder):
    cases = list(map(numeric, read(folder / "windows.csv")))
    data = list(map(numeric, read(folder / "waits.csv")))
    positions = {ident(r): r for r in cases}
    need(len(set(map(key, cases))) == len(cases) == len(positions))
    for r in cases:
        need(
            r["strict"] == int(key(r) not in previous)
            and (r["group"] == "main" or r["strict"] == 1)
        )
        need(r["through"] - r["home"] <= 10**9)
    need([ident(r) for r in data] == [ident(r) for r in cases if r["switch"]])
    verify(table(cases, data), folder / "forecast.csv")
    verify([comparison(r) for r in data if r["reset"]], folder / "separations.csv")
    verify(arcs28.prior(), P / "earlier-arcs.csv")
    raw = (folder / "arcs.bin").read_bytes()
    rows = list(map(numeric, read(folder / "arcs.csv")))
    need(len(raw) == 20064 * len(rows))
    verify([arm(j, r, raw) for j, r in enumerate(rows)], folder / "arcs.csv")
    boards = {ident(r): raw[n * 20064 : (n + 1) * 20064] for n, r in enumerate(rows)}
    need(list(boards) == [ident(r) for r in data if r["reset"]])
    native = []
    with (folder / "frozen.bin").open("rb") as f:
        for r in data:
            base = positions[ident(r)]
            need(key(base) == key(r) and r["complete"] == int(bool(base["split"])))
            need(
                r["gap"]
                == (base["split_rank"] if r["complete"] else base["trips"] - 1)
                - r["opening"]
            )
            need(r["side"] == (base["up_a"] - base["up_b"] if r["complete"] else 0))
            if r["complete"]:
                need((r["gap"] - r["both"]) % 2 == 1)
            for reset in range(1 + r["reset"]):
                info = json.loads(f.readline())
                d = f.read(20064)
                need(
                    ident(info) == ident(r)
                    and key(info) == key(r)
                    and len(d) == 20064
                    and max(d) < 10
                )
                need(
                    info["stage"] == ("S" if reset else "O")
                    and info["strict"] == r["strict"]
                )
                need(all(info[k] == v for k, v in estimate(r, d).items()))
                if reset:
                    prior = bytearray(boards[ident(r)])
                    path = waits.home(prior)
                    need(d == prior and not info["shared"] and r["start_together"])
                    need(
                        info["clock"] == r["reset_at"]
                        and info["rank"] == r["opening"] + r["elapsed"]
                    )
                    need(
                        info["estimate"] == r["recomputed"]
                        and info["call"] == r["new_call"]
                    )
                    need((r["elapsed"] - r["paired_to_reset"]) % 2 == 0)
                    need(
                        (arcs28.poses(r)[0] in [z[:3] for z in path])
                        == bool(info["matched"])
                        == bool(r["matched"])
                    )
                else:
                    need(
                        info["clock"] == r["clock"] == base["after_open"]
                        and info["rank"] == r["opening"] == base["opening_rank"]
                    )
                    need(
                        info["estimate"] == r["estimate"]
                        and info["call"] == r["call"]
                        and info["score60"] == r["score60"]
                    )
                    need(info["shared"] == r["start_together"])
                    native.append((r, base, d))
        need(not f.read())
    print(
        "Recomputed",
        len(cases),
        "windows,",
        len(data),
        "opening forecasts,",
        len(rows),
        "resets, and 24 historical separations.",
    )
    return native


def physical():
    from axis import reverse_arc, sprout, cuts
    import chain, prospective, analogues

    items = list(records("report/raw/walk"))
    need(len(items) == 101)
    first, last = items[0], items[-1]
    path = reverse_arc(R, sprout(152), board(first))
    need(len(path) == 570)
    with first["src"].open("rb") as f:
        need(f.read(321024) == (ROOT / "input/twenty-seven-trillion.bin").read_bytes())
        f.seek(last["off"])
        need(f.read(321024) == (ROOT / "resume/twenty-eight-trillion.bin").read_bytes())
    for j, r in enumerate(items):
        b = board(r)
        t, f = cuts(R, r)
        need(sum(b.values()) == r["t"] == 27 * 10**12 + j * 10**10 and r["side"] == 152)
        need(
            reverse_arc(R, sprout(152), b) == path
            and all(f[x, y] == f[x, -1 - y] for x, y in f)
        )
    q = list(chain.frames())
    verify(prospective.replay(q), P / "prospective.csv")
    z, s = chain.analyse(q)
    verify(z, P / "openings.csv")
    verify(s, P / "links.csv")
    observed = [
        {k: v for k, v in r.items() if k not in ("group", "trial", "strict")}
        for r in read(P / "windows.csv")
        if r["group"] == "main"
    ]
    need(read(P / "translated.csv") == observed)
    analogues.verify(
        [waits.integer(r) for r in observed], (P / "analogues.bin").read_bytes(), False
    )
    print(
        "Checked all 101 checkpoint count sums, home reflections, reverse paths and selected trips."
    )


def native_wait(job):
    r, base, d = job
    x, y, k = key(r)
    dx, dy = D[k]
    meta, events = waits.worker(
        (
            r["trial"],
            base,
            d,
            ix(x, y),
            ix(x - dx, y - dy),
            k,
            base["split"] or base["through"],
            None,
        )
    )
    need(all(r[q] == v for q, v in meta.items()))
    if r["start_together"]:
        sep = next((e for e in events if not e["next_together"]), None)
        need(bool(sep) == bool(r["reset"]))
        if sep:
            need(
                sep["end"] == r["reset_at"]
                and sep["rank"] == r["opening"] + r["elapsed"]
            )


def local(p, d):
    rows = list(map(numeric, read(p)))
    need(len(d) == len(rows) * 20064)
    jobs = []
    arcs = {ident(r): r for r in read(p.with_name(p.name.replace("local", "arcs")))}
    for j, r in enumerate(rows):
        case = r | dict(after_open=r["opening"], through=r["until"])
        arc = arcs.get(ident(r))
        jobs.append((r["group"], r["trial"], case, d[j * 20064 : (j + 1) * 20064], arc))
    with ThreadPoolExecutor(max_workers=2) as pool:
        verify(list(pool.map(local4.check, jobs)), p)


if __name__ == "__main__":
    live = "--live" in sys.argv
    folder = Path("work/preview") if live else P
    native = compute(folder)
    if not live:
        physical()
    if "--waits" in sys.argv:
        Path("work/waits").mkdir(exist_ok=True, parents=True)
        with ThreadPoolExecutor(max_workers=2) as pool:
            list(pool.map(native_wait, native))
        if not live:
            waits.run(P, "new-", True)
        local(P / "earlier-local.csv", (LOCK / "earlier-opening.bin").read_bytes())
        local(
            folder / "local.csv",
            b"".join(d for r, b, d in native if r["start_together"]),
        )
        print("All waiting histories and four-move observations reproduced.")
