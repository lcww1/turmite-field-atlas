"""Audit the first-changed circuit under turn- and parity-preserving pigment edits."""

from race29 import *
from predict import price, R
import hashlib, subprocess

storage = Path("work/copy-tests")
storage.mkdir(exist_ok=True)


def experiments():
    for old, g, i in [
        (True, "extra", 174),
        (True, "extra", 177),
        (False, "main", 31),
        (False, "extra", 150),
    ]:
        source = (
            LOCK / "last"
            if old
            else Path("work/preview")
            if "--live" in sys.argv
            else P
        )
        rows = [r for r in read(source / "race.csv") if r["pre_split"] == "1"]
        (rec,) = [numeric(r) for r in rows if ident(r) == (g, i)]
        j = next(n for n, r in enumerate(rows) if ident(r) == (g, i))
        d = bytearray((source / "first.bin").read_bytes()[j * 20064 : (j + 1) * 20064])
        home(d)
        (w,) = [numeric(r) for r in read(source / "windows.csv") if ident(r) == (g, i)]
        ch = [numeric(r) for r in read(source / "changes.csv") if ident(r) == (g, i)]
        fc = rec["change_mask"]
        t = rec["first_clock"]
        need(fc in [1, 2] and rec["after_mask"] == 0)
        next_at = next(
            (r["end"] for r in ch if r["end"] > t and r["changed"] & fc), w["split"]
        )
        seq = rings(d, *poses(rec))[fc - 1]
        need(len(seq) == rec["changed_length"])
        visits = Counter(ix(x, y) for x, y, h in seq)
        x, y, k = key(rec)
        dx, dy = D[k]
        a, b = ix(x, y), ix(x - dx, y - dy)
        info = dict(
            period=27 if old else 28,
            group=g,
            trial=i,
            start=t,
            side=rec["first_side"],
            length=len(seq),
            base=rec["solo"],
            base_end=w["split"],
            base_trips=rec["remaining"],
            next_at=next_at,
        )
        yield (
            info | dict(x="", y="", heads="", digit="", copy="", cost="", new_cost=""),
            d,
            a,
            k,
            -1,
            -1,
        )
        for c, m in sorted(visits.items()):
            if c in (a, b):
                continue
            for z in range(10):
                if z == d[c] or (z - d[c]) % 2 or R[z] != R[d[c]]:
                    continue
                yield (
                    info
                    | dict(
                        x=c % 132 - 55,
                        y=c // 132 - 76,
                        heads=m,
                        digit=d[c],
                        copy=z,
                        cost=price(d[c]),
                        new_cost=price(z),
                    ),
                    d,
                    a,
                    k,
                    c,
                    z,
                )


def run_copy(job):
    info, d, a, k, c, z = job
    t = info["start"]
    arg = f"{t} {a} {k} {c} {z}\n".encode() + d
    path = (
        storage
        / hashlib.sha256(Path("report/code/copies.cpp").read_bytes() + arg).hexdigest()
    )
    if not path.exists():
        path.write_bytes(
            subprocess.check_output(["nice", "-n", "17", "work/copies"], input=arg)
        )
    fields = [
        "status",
        "end",
        "trips",
        "solo",
        "first_read",
        "diverge",
        "on_visit",
        "stopped",
    ]
    r = info | dict(zip(fields, map(int, path.read_bytes().split()), strict=True))
    if c < 0 or not r["diverge"]:
        need(
            (r["status"], r["end"], r["trips"], r["solo"])
            == (1, r["base_end"], r["base_trips"], r["base"]),
            r,
        )
    if c >= 0:
        if r["heads"] == 2:
            need(not r["first_read"] or r["first_read"] >= info["next_at"])
        if r["diverge"]:
            need(t <= r["first_read"] <= r["diverge"] < r["base_end"])
            need(r["on_visit"] == min(info["cost"], info["new_cost"]) + 1)
    return r | dict(flip=int(r["solo"] != r["base"]) if r["solo"] else "")


def main():
    with ThreadPoolExecutor(max_workers=4) as pool:
        rows = list(pool.map(run_copy, experiments()))
    for item in [r for r in rows if r["x"] == ""]:
        sub = [r for r in rows if r["trial"] == item["trial"] and r["x"] != ""]
        print(
            item["trial"],
            len(sub),
            Counter(
                (r["status"], r["heads"], bool(r["diverge"]), r["flip"]) for r in sub
            ),
            flush=True,
        )
    dump(Path("work/preview") if "--live" in sys.argv else P, "copies", rows)


if __name__ == "__main__":
    main()
