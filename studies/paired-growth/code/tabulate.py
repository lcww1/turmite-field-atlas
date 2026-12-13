"""Check the CPU logs against Metal and the source census, then classify the observed crossings."""

import csv
import hashlib
import struct
import subprocess
import sys
from pathlib import Path

from transfer import records

base = Path("data")


def get(path):
    with path.open() as f:
        return list(csv.DictReader(f))


def save(path, values):
    with path.open("w", newline="") as f:
        w = csv.DictWriter(f, list(values[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(values)


def need(v, detail):
    if not v:
        raise ValueError(detail)


def chain(sides):
    longest = current = 0
    last = None
    for s in sides:
        current = current + 1 if last == s - 2 else 1
        last = s
        longest = max(longest, current)
    return longest


def verify():
    src = Path(sys.argv[1])
    roster = get(base / "roster.csv")
    early = {r["atlas"]: r for r in get(base / "blank-gpu.csv")}
    need(len(early) == len(roster) == 143, "roster")
    trials = []
    poses = []
    rawbuf = bytearray()
    for row in roster:
        w = row["atlas"]
        with (src / (w + ".checks")).open() as f:
            checks = [list(map(int, r)) for r in csv.reader(f)]
        need(len(checks) == 5, w)
        g = early[w]
        need(
            [checks[0][k] for k in [0, 6, 7, 2, 3, 4, 5]]
            == [
                int(g[k])
                for k in ["clock", "width", "height", "east", "north", "heading", "visited"]
            ],
            w + " blank",
        )
        for power, rowdata in enumerate(checks[1:], 7):
            t, side, x, y, h, sites, width, height = rowdata
            need(t == 10**power, (w, t))
            poses.append(
                {
                    "atlas": w,
                    "clock": t,
                    "east": x,
                    "north": y,
                    "heading": h,
                    "visited": sites,
                    "width": width,
                    "height": height,
                    "census": int(row[f"s1e{power}"]),
                    "matched": int(side == int(row[f"s1e{power}"])),
                }
            )
        for v in records(src, w):
            s, t, x, y, h, l, r, b, u, raw, last, gap, found = v
            need(max(r - l, u - b) + 1 == s and len(raw) == min(8 * s + 64, 10**10 - t), "coverage")
            meta = (
                x,
                y,
                h,
                l,
                r,
                b,
                u,
                len(rawbuf),
                len(raw),
                sum((c == "R") << i for i, c in enumerate(w)),
            )
            trials.append((w, v, meta))
            rawbuf.extend(bytes(ord(c) - 48 for c in raw))
    save(base / "endpoints.csv", poses)
    with (src / "metal-input").open("wb") as f:
        f.write(struct.pack("<II", len(trials), len(rawbuf)))
        for _, __, meta in trials:
            f.write(struct.pack("<10i", *meta))
        f.write(rawbuf)
    if sys.argv[2] != "--recorded":
        subprocess.run([sys.argv[2], src / "metal-input", src / "metal-result"], check=True)
    answers = list(struct.iter_unpack("<4i", (src / "metal-result").read_bytes()))
    need(len(trials) == len(answers), "length")
    dataset = []
    for (w, v, _), answer in zip(trials, answers):
        s, t, x, y, h, l, r, b, u, raw, last, gap, found = v
        mirror, a, z = found if found else ("", 0, 0)
        expected = (
            gap if gap and gap <= len(raw) else 0,
            {"direct": 0, "reflected": 1, "": -1}[mirror],
            a,
            z,
        )
        need(expected == answer, (w, s, expected, answer))
        n = s // 2
        plan = "0021" + "0011" * (n - 5) + "0002" + "1001" * (n - 1) + "10"
        strict = int((a, z) == (n - 4, n - 1))
        exposed = int(len(raw) >= len(plan) or (gap is not None and gap < len(plan)))
        # A completed family has at most s/2 full blocks on each leg before expansion.
        dataset.append(
            {
                "atlas": w,
                "side": s,
                "previous": last,
                "start": t,
                "east": x,
                "north": y,
                "heading": h,
                "wait": t - last,
                "gap": gap or "",
                "reads": len(raw),
                "eligible": exposed,
                "time_match": int(gap == len(plan)),
                "orientation": mirror,
                "across": a,
                "down": z,
                "strict_turns": strict,
                "raw_match": int(strict and raw[:gap] == plan),
                "window_sha256": hashlib.sha256(raw.encode()).hexdigest(),
            }
        )
    save(base / "windows.csv", dataset)
    print("endpoint mismatches", sum(1 - r["matched"] for r in poses))
    need(all(r["matched"] for r in poses), "census endpoint mismatch")
    print("Window checks and recorded blank endpoints agree")


def tabulate():
    src = Path(sys.argv[1])
    windows = get(base / "windows.csv")
    roster = get(base / "roster.csv")
    allpairs = []
    counts = []
    for row in roster:
        w = row["atlas"]
        rows = [r for r in windows if r["atlas"] == w]
        with (src / (w + ".transfers")).open() as f:
            meta = {int(s): tuple(map(int, data)) for s, *data in csv.reader(f)}
        need(set(meta) == {int(r["side"]) for r in rows if r["orientation"]}, w)
        for r in rows:
            s = int(r["side"])
            if s not in meta:
                continue
            cells, changed, touched, writes, at_start, at_end = meta[s]
            two = int(changed == 2 and touched == 2 and writes == 2 and at_start and at_end)
            r.update(
                cells=cells,
                colour_differences=changed,
                distinct_writes=touched,
                writes=writes,
                write_at_previous=at_start,
                write_two_before=at_end,
                two_write=two,
            )
            allpairs.append(r)
        exact = [int(r["side"]) for r in rows if r["strict_turns"] == "1"]
        generic = [int(r["side"]) for r in rows if r["orientation"]]
        transfer = [int(r["side"]) for r in rows if r.get("two_write", 0)]
        joint = [int(r["side"]) for r in rows if r.get("two_write", 0) and r["strict_turns"] == "1"]
        counts.append(
            {
                "tim": row["tim"],
                "atlas": w,
                "role": row["role"],
                "odd_arrivals": len(rows),
                "eligible": sum(int(r["eligible"]) for r in rows),
                "complete": sum(bool(r["gap"]) for r in rows),
                "time_match": sum(int(r["time_match"]) for r in rows),
                "strict_turns": len(exact),
                "strict_raw": sum(int(r["raw_match"]) for r in rows),
                "family": len(generic),
                "family_two_writes": len(transfer),
                "family_longest_streak": chain(transfer),
                "strict_two_writes": len(joint),
                "strict_longest_streak": chain(joint),
                "raw_and_two": sum(int(r["raw_match"]) for r in rows if r.get("two_write", 0)),
            }
        )
    save(base / "routes.csv", allpairs)
    save(base / "rules.csv", counts)
    comp = counts[1:]
    print(counts[0])
    for k in list(counts[0])[3:]:
        print(
            k,
            sum(r[k] for r in comp),
            sum(r[k] > 0 for r in comp),
            sum(r[k] >= 2 for r in comp),
            sum(r[k] >= 3 for r in comp),
        )
    print(
        "strict",
        [
            (r["tim"], r["strict_turns"], r["strict_two_writes"], r["raw_and_two"])
            for r in comp
            if r["strict_turns"]
        ],
    )
    print(
        "top",
        [
            (r["tim"], r["family_two_writes"], r["family_longest_streak"])
            for r in sorted(comp, key=lambda v: -v["family_longest_streak"])[:12]
        ],
    )


if __name__ == "__main__":
    if sys.argv[2] != "--summarise":
        verify()
    if "--windows-only" not in sys.argv:
        tabulate()
