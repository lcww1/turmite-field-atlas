"""Score the seven selected extensions, counting only new odd entries."""

import csv
import struct
import subprocess
import sys
from pathlib import Path

from tabulate import base, get, need, save
from transfer import D, records


def table(filename):
    with filename.open() as f:
        return list(csv.reader(f))


def family_word(a, b):
    return "0021" + "0011" * (a - 1) + "0002" + "1001" * b + "10"


def alignment(ev, s, a, b):
    # Resolve geometry without fitting a rotation. Project on the actual entry axes.
    x, y, h = ev[s]
    u, v, g = ev[s - 1]
    j, k, f = ev[s - 2]
    ex, ey = D[(h + 1) % 4]
    nx, ny = D[h]
    anchor = ((x - u) * ex + (y - v) * ey, (x - u) * nx + (y - v) * ny, (g - h) % 4)
    shift = ((x - j) * ex + (y - k) * ey, (x - j) * nx + (y - k) * ny, (f - h) % 4)
    return int(anchor == (2 * a, 2 * b + 2, 2)), int(shift == (1, 1, 0))


def poses(path):
    return {int(v[0]): tuple(map(int, v[2:5])) for v in table(path)}


def broad_features(src):
    rows = []
    early = {(r["atlas"], int(r["side"])): r for r in get(base / "routes.csv")}
    for record in get(base / "roster.csv"):
        w = record["atlas"]
        ev = poses(src / (w + ".events"))
        for s, t, *_, raw, previous, gap, found in records(src, w):
            if not found:
                continue
            row = early[w, s]
            _, a, b = found
            anchor, shift = alignment(ev, s, a, b)
            rows.append(
                {
                    "atlas": w,
                    "side": s,
                    "inset": s // 2 - a,
                    "second": b,
                    "family_raw": int(raw[:gap] == family_word(a, b)),
                    "two_write": row["two_write"],
                    "corner": anchor,
                    "entry_shift": shift,
                }
            )
    need(len(rows) == len(early), "route totals")
    save(base / "family.csv", rows)


def score(src, original, runner):
    roster = {r["atlas"]: r for r in get(base / "roster.csv")}
    late, scores, answers, metadata = [], [], [], []
    buf = bytearray()
    for sel in get(src / "selection.csv"):
        w = sel["atlas"]
        d = int(sel["inset"]) if sel["fit"] == "True" else 4
        checks = table(src / (w + ".checks"))
        need(checks[:-1] == table(original / (w + ".checks")), w + " early checks")
        final = checks[-1]
        need(int(final[0]) == 10**11 and final[1] == roster[w]["s1e11"], w + " endpoint")
        old = table(original / (w + ".events"))
        new = table(src / (w + ".events"))
        need(
            len(old) <= len(new)
            and all(x[:10] == y[:10] and y[10].startswith(x[10]) for x, y in zip(old, new)),
            w + " early landings",
        )
        ledger = {int(s): list(map(int, values)) for s, *values in table(src / (w + ".ledger"))}
        for s, *values in table(original / (w + ".transfers")):
            need(list(map(int, values)) == ledger[int(s)], (w, s, "early writes"))
        ev = poses(src / (w + ".events"))
        rows = []
        for s, t, x, y, h, l, r, lo, hi, raw, prev, gap, found in records(src, w):
            if t <= 10**10:
                continue
            need(len(raw) == min(8 * s + 64, 10**11 - t), w)
            n = s // 2
            ori, a, b = found or ("", 0, 0)
            meta = (
                x,
                y,
                h,
                l,
                r,
                lo,
                hi,
                len(buf),
                len(raw),
                sum((c == "R") << i for i, c in enumerate(w)),
            )
            metadata.append(meta)
            buf.extend(bytes(int(c) for c in raw))
            answers.append(
                (
                    gap if gap and gap <= len(raw) else 0,
                    {"direct": 0, "reflected": 1, "": -1}[ori],
                    a,
                    b,
                )
            )
            pred = 4 * s - 4 * d - 2
            ordered = (a, b) == (n - d, n - 1)
            need((s in ledger) == bool(gap and gap <= len(raw)), (w, s, "ledger coverage"))
            two, exact, corner, shift = 0, 0, "", ""
            if found:
                _cells, changed, touched, count, at_start, at_end = ledger[s]
                two = int(changed == touched == count == 2 and at_start and at_end)
                exact = int(raw[:gap] == family_word(a, b))
                corner, shift = alignment(ev, s, a, b)
            rows.append(
                {
                    "tim": sel["tim"],
                    "atlas": w,
                    "side": s,
                    "previous": prev,
                    "start": t,
                    "gap": gap or "",
                    "predicted": pred,
                    "inset": d,
                    "orientation": ori,
                    "across": a,
                    "down": b,
                    "ordered": int(ordered),
                    "family_raw": exact,
                    "family_two": two,
                    "corner": corner,
                    "entry_shift": shift,
                    "joint": int(ordered and exact and two),
                }
            )
        late.extend(rows)
        complete = [x for x in rows if x["gap"]]
        scores.append(
            {
                "tim": sel["tim"],
                "atlas": w,
                "inset": d,
                "side100": final[1],
                "new_odd": len(rows),
                "complete": len(complete),
                "timed": sum(x["gap"] == x["predicted"] for x in complete),
                "ordered": sum(x["ordered"] for x in complete),
                "any_family": sum(bool(x["orientation"]) for x in complete),
                "any_two": sum(x["family_two"] for x in complete),
                "joint": sum(x["joint"] for x in complete),
            }
        )
    if metadata:
        if runner:
            with (src / "metal-input").open("wb") as f:
                f.write(struct.pack("<II", len(metadata), len(buf)))
                for meta in metadata:
                    f.write(struct.pack("<10i", *meta))
                f.write(buf)
            subprocess.run([runner, src / "metal-input", src / "metal-result"], check=True)
        need(
            answers == list(struct.iter_unpack("<4i", (src / "metal-result").read_bytes())),
            "late Metal",
        )
        save(base / "later-windows.csv", late)
    save(base / "later.csv", scores)
    print((base / "later.csv").read_text())


if __name__ == "__main__":
    src, original = map(Path, sys.argv[1:3])
    broad_features(original)
    score(src, original, sys.argv[3] if len(sys.argv) > 3 else None)
