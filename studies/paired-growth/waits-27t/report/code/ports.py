"""Diagnostic after locking: where did the first change actually happen?
Use only the initial pair of circuits, stop at the first turn change."""

from predict import *
import history27, holdout
from hashlib import sha256


def measure(trial):
    item, meta, traffic = trial
    i, r, f, a, b, k, end, _ = item
    x, y = r["x"], r["y"]
    dx, dy = D[k]
    p = (x + dx, y + dy, k)
    q = (x - dx, y - dy, k)
    u, v = set(orbit(p, f)), set(orbit(q, f))
    occ = Counter(ix(*z[:2]) for z in u | v)
    sites = {ix(*z[:2]): z for z in u | v if occ[ix(*z[:2])] == 1}
    score = {j: traffic[j] * (60 // price(f[j])) for j in sites}
    mx = max(score.values())
    need(-mx == meta["first"] and meta["start_mask"] == 0)
    # If a split occurs there must have been a link into the circuit first.
    mask = bytearray(20064)
    for j, n in occ.items():
        mask[j] = n
    arg = f"{r['after_open']} {end} {r['opening_rank'] + 1}\n".encode() + f + mask
    dest = (
        Path("work/ports-cache")
        / sha256(Path("report/code/ports.cpp").read_bytes() + arg).hexdigest()
    )
    if not dest.exists():
        dest.write_bytes(
            subprocess.check_output(["nice", "-n", "18", "work/ports"], input=arg)
        )
    hits = [list(map(int, s.split())) for s in dest.read_text().splitlines()]
    need(len(hits) == bool(meta["touched"]) + bool(meta["changed"]), i, hits)
    top = [j for j in sites if score[j] == mx]
    out = dict(
        trial=i,
        gap=meta["gap"],
        complete=meta["complete"],
        ports=len(sites),
        max_score_x60=mx,
        leaders=len(top),
        top=" ".join(f"{sites[j][0]}/{sites[j][1]}" for j in sorted(top)),
    )
    for n, prefix in enumerate(("touch", "switch")):
        names = "clock x y h read visits side rank best ratio".split()
        data = [""] * len(names)
        if len(hits) > n:
            t, g, j, h, c, m = hits[n]
            z = sites[j]
            need(
                h == (z[2] + 2) % 4
                and g - r["opening_rank"] == meta["first_" + prefix]
                and (f[j] + m - 1) % 10 == c
            )
            if n:
                need(m == price(f[j]) and c in (0, 4))
            side = int(z in u) - int(z in v)
            data = [
                t,
                *z[:2],
                h,
                c,
                m,
                side,
                1 + sum(xx > score[j] for xx in score.values()),
                int(score[j] == mx),
                round(score[j] / mx, 6) if mx else "",
            ]
        out.update({prefix + "_" + k: v for k, v in zip(names, data, strict=True)})
    return out


def one(name):
    path, traffic = (
        (ROOT / "reference", exposure(25))
        if name == "old"
        else (P, exposure(26))
        if name == "new"
        else (history27.folder(int(name)), history27.traffic(int(name)))
    )
    data = {r["trial"]: r for r in holdout.load(name)}
    Path("work/ports-cache").mkdir(exist_ok=True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        rows = list(
            pool.map(
                measure,
                [
                    (a, data[a[0]], traffic)
                    for a in catalog(path)
                    if not data[a[0]]["start_mask"]
                ],
            )
        )
    save(name + "-ports.csv", rows)
    show(name, rows, data)
    if name == "new":
        keep = {int(r["trial"]) for r in read(P / "estimates.csv") if int(r["strict"])}
        show("strict", [r for r in rows if r["trial"] in keep], data)


def show(name, rows, data):
    a = [r for r in rows if r["complete"]]
    b = [data[q["trial"]] for q in a]
    print(
        name,
        len(a),
        len(rows),
        "top touch / switch",
        sum(r["touch_best"] for r in a),
        sum(r["switch_best"] for r in a),
        "unique top",
        sum(r["leaders"] == 1 for r in a),
        "rank <=3",
        sum(r["switch_rank"] <= 3 for r in a),
        "same side",
        sum(r["switch_side"] == m["side"] for r, m in zip(a, b) if r["switch_side"]),
        sum(bool(r["switch_side"]) for r in a),
    )
    print(
        "median share before touch, switch, longest hiatus",
        *[
            round(median(r[k] / r["gap"] for r in b), 3)
            for k in ("first_touch", "first_switch", "longest_gap")
        ],
        "no pair, no matched",
        sum(not r["pair"] for r in b),
        sum(not r["both"] for r in b),
    )


if __name__ == "__main__":
    for name in sys.argv[1:]:
        one(name)
