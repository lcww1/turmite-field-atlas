"""Recompute the short-sweep tables and check the supplied physical period traces."""

import argparse
import csv
import hashlib
import io
import itertools
import json
import math
import subprocess
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

DATA = Path(__file__).resolve().parents[1] / "data" / "short-sweep"


def rows(name):
    with (DATA / (name + ".csv")).open() as stream:
        return list(csv.DictReader(stream))


def phase(word):
    def variants(s):
        for mirror in (False, True):
            v = s.translate(str.maketrans("LR", "RL")) if mirror else s
            for k in range(len(v)):
                yield v[k:] + v[:k], k, int(mirror)

    rep = min(variants(word))[0]
    return next((rep, k, m) for v, k, m in variants(rep) if v == word)


def fit(x, y, min_range=0.3):
    """Unweighted regression with intercept, using centred natural logarithms."""
    if len(x) < 4:
        return None
    xx, yy = np.log(x), np.log(y)
    if np.ptp(xx) < min_range:
        return None
    xx -= xx.mean()
    return float(xx @ (yy - yy.mean()) / (xx @ xx))


def decade(track, t):
    window = [(k, a) for k, (a, w, h) in track.items() if t / 10 <= k <= t]
    return fit(*zip(*window))


def measure(record, track, include_stop=False):
    """Measure either the scheduled fit or the alternative window ending at the cap."""
    if record["stop"] in ("highway", "confined"):
        return record["stop"], None, None, None
    t = int(record["moves" if include_stop else "last_sample"])
    a, w, h = track[t]
    b, fill = decade(track, t), a / (w * h)
    data = [(k, n, math.sqrt(u * v) / 2) for k, (n, u, v) in track.items() if t / 10**1.5 <= k <= t]
    pairs = [((r + s) / 2, (m - n) / (j - i)) for (i, n, r), (j, m, s) in itertools.pairwise(data) if m > n]
    x = fit(*zip(*pairs)) if pairs else None
    if b < 0.40:
        label = "confined"
    elif record["eps4"] and float(record["eps4"]) >= 0.10 and fill >= 0.90 and float(record["circ4"]) < 2:
        label = "square"
    elif b > 0.76:
        label = "filler" if fill >= 0.90 else "sprawl"
    elif b >= 0.58 and fill >= 0.45:
        label = "compact"
    else:
        label = "other"
    return label, b, fill, x


def analyse():
    tracks = defaultdict(dict)
    for q in rows("samples"):
        v = tracks[q["rule"]]
        t, a, w, h = (int(q[k]) for k in ("moves", "visited", "width", "height"))
        assert 0 < a <= min(t + 1, w * h)
        if v:
            s = next(reversed(v))
            assert s < t and 0 <= a - v[s][0] <= t - s
            assert w >= v[s][1] and h >= v[s][2]
        v[t] = a, w, h
    words = ["L" + "".join(p) for n in range(8) for p in itertools.product("LR", repeat=n)]
    assert list(tracks) == [s for s in words if s not in (s + s)[1:-1]]
    assert len(tracks) == 236
    survey = {v["rule"]: int(v["visited"]) for v in rows("../blank-start-100000")}
    assert all(tracks[r][100000][0] == survey[r] for r in tracks)
    cohort = {x["rule"]: x["group"] for x in rows("cohort")}
    assert Counter(cohort.values()) == {"compact": 106, "square": 13, "confined": 53}
    runs = defaultdict(dict)
    for q in rows("records"):
        r = q["rule"]
        assert q["source"] not in runs[r]
        assert int(q["last_sample"]) <= int(q["moves"]) and int(q["moves"]) in tracks[r]
        runs[r][q["source"]] = q
        label = measure(q, tracks[r])[0]
        assert q["label"] == ("large" if q["stop"] == "large" else label), (r, q, label)
    assert {r for r in runs if "stage1" in runs[r]} == cohort.keys()
    assert {r for r in runs if "stage2" in runs[r]} == (
        {r for r in cohort if runs[r]["stage1"]["stop"] == "budget"} | {"LRRRLRLR"}
    )
    result = {}
    for r, v in tracks.items():
        history = runs[r]
        first = history["stage0"]
        end = max(history.values(), key=lambda q: int(q["moves"]))
        assert int(end["moves"]) == max(v)
        if r in cohort:
            assert first["label"] == cohort[r]
        orbit, k, mirrored = phase(r)
        label, beta, _, x = measure(end, v)
        a, w, h = v[max(v)]
        coast = int(end["outer"]) / (2 * math.pi * float(end["mean_radius"])) if end["outer"] else None
        rho = None
        if cohort.get(r) == "confined":
            u, z, y = (v[10**i][0] for i in (7, 9, 11))
            rho = math.log(y / z) / math.log(z / u)
            assert label == "confined" and y > v[10**10][0]
        result[r] = {
            "rule": r,
            "orbit": orbit,
            "K": k,
            "mirrored": mirrored,
            "baseline": first["label"],
            "stage1": history.get("stage1", {}).get("label"),
            "final": end["label"],
            "display": label,
            "source": end["source"],
            "stop": end["stop"],
            "moves": max(v),
            "visited": a,
            "width": w,
            "height": h,
            "end_fill": a / (w * h),
            "fit_to": end["last_sample"] if beta else None,
            "beta": beta,
            "x": x,
            "coast": coast,
            "eps4": end["eps4"],
            "rho": rho,
            "cap_beta": measure(end, v, True)[1] if end["stop"] == "large" else None,
        }
    assert len({q["orbit"] for q in result.values()}) == 38
    assert Counter(q["baseline"] for q in result.values()) == {
        "compact": 112,
        "highway": 38,
        "square": 30,
        "confined": 54,
        "sprawl": 2,
    }
    assert Counter(q["display"] for q in result.values()) == {
        "compact": 102,
        "highway": 45,
        "square": 29,
        "confined": 54,
        "sprawl": 5,
        "filler": 1,
    }
    changed = {r for r, q in result.items() if q["baseline"] != q["display"]}
    assert len(changed) == 11 and changed == {q["rule"] for q in rows("golly")}
    assert {r for r in cohort if r not in changed and result[r]["stage1"] != cohort[r]} == {"LLLRRRRR"}
    return tracks, cohort, result


def statistics(tracks, cohort, result):
    compact = [r for r in cohort if cohort[r] == "compact"]
    assert Counter(result[r]["final"] for r in compact) == {
        "compact": 96,
        "highway": 7,
        "sprawl": 2,
        "large": 1,
    }
    assert sum(result[r]["stage1"] == "highway" for r in compact) == 7
    keep = [r for r in compact if r != "LLLRRRRL" and result[r]["final"] == "compact"]
    assert len(keep) == 95
    b = np.array([[decade(tracks[r], 10**d) for r in keep] for d in range(8, 12)])

    def estimate(a):
        return [round(float(x), 4) for x in (a.mean(), a.std(ddof=1) / math.sqrt(len(a)))]

    excess = [estimate(v - 2 / 3) for v in b]
    assert excess == [[0.0111, 0.0021], [0.0115, 0.0017], [0.006, 0.001], [0.0057, 0.0006]]
    assert estimate(b[-1] - b[1]) == [-0.0058, 0.0017]
    assert estimate(b[-1] - b[2]) == [-0.0003, 0.0013]
    assert sum(b[-1] > 2 / 3) == 73
    slow = [r for r in cohort if cohort[r] == "confined"]
    rho = np.array([result[r]["rho"] for r in slow])
    rng = np.random.default_rng(20261211)
    boots = np.median(rng.choice(rho, (10000, len(rho))), axis=1)
    interval = np.round([np.median(rho), *np.percentile(boots, [2.5, 97.5])], 3)
    assert list(interval) == [0.732, 0.699, 0.760]
    print("Mean excess and SE", excess, "· paired changes", estimate(b[-1] - b[1]), estimate(b[-1] - b[2]))
    print("Confined median and bootstrap limits", interval)
    print(
        "Orbits represented in the compact fit and confined group",
        *(len({result[r]["orbit"] for r in group}) for group in (keep, slow)),
    )
    # Exploratory sensitivity to multiple phases of the same cycle.
    reps = sorted({result[r]["orbit"] for r in keep})
    equal = (
        np.mean([b[:, [result[r]["orbit"] == o for r in keep]].mean(axis=1) for o in reps], axis=0) - 2 / 3
    )
    omit = [
        np.median([result[r]["rho"] for r in slow if result[r]["orbit"] != o])
        for o in {result[r]["orbit"] for r in slow}
    ]
    assert np.round(equal, 4).tolist() == [0.0095, 0.0100, 0.0049, 0.0060]
    assert np.round([min(omit), max(omit)], 3).tolist() == [0.714, 0.751]
    print("Equal-orbit excess", equal, "· leave-one-orbit-out medians", min(omit), max(omit))
    return b


def check_short_states(tracks):
    """Rebuild canonical states from literal trajectories, with separate head history."""
    for q in rows("golly"):
        word = q["rule"]
        x = y = d = 0
        field, seen = {}, {(0, 0)}
        steps = int(q["steps"])
        assert steps == 100000
        for _ in range(steps):
            old = field.get((x, y), 0)
            d = (d + (1 if word[old] == "R" else -1)) % 4
            field[x, y] = (old + 1) % len(word)
            x += (0, 1, 0, -1)[d]
            y += (1, 0, -1, 0)[d]
            seen.add((x, y))
        cells = sorted([[i, j, c] for (i, j), c in field.items() if c], key=lambda z: (z[1], z[0]))
        state = {
            "format": "turmite-golly-state-v1",
            "rule": word,
            "step": steps,
            "head": [x, y, d, 1],
            "cells": cells,
        }
        payload = (json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n").encode()
        assert hashlib.sha256(payload).hexdigest() == q["state_sha256"]
        assert [x, y, d, len(cells), len(seen)] == [
            int(q[k]) for k in ["east", "north", "heading", "nonzero", "visited"]
        ]
        assert len(seen) == tracks[word][steps][0]


def check_other_records(tracks):
    for word in ("LRL", "LRR", "LRLL", "LRRR"):
        data = [(int(q["moves"]), int(q["visited"])) for q in rows("long-hunts") if q["rule"] == word]
        assert data[0] == (10**11, tracks[word][10**11][0])
        assert all(0 < b - a <= j - i for (i, a), (j, b) in itertools.pairwise(data))
    shell = rows("shell")
    assert tuple(map(int, shell[-1].values())) == (21664540532, 70723, 70712, 5000001203)
    a, b = shell[0], shell[-1]
    slope = (int(b["visited"]) - int(a["visited"])) / (int(b["moves"]) - int(a["moves"]))
    assert round(slope, 6) == 0.499490
    last = 0
    for q in rows("later-square"):
        area = int(q["visited"])
        assert (area - int(q["signed_track"])) % (2**32) == 0
        assert 0 <= area - last <= 1075000000 and area <= int(q["width"]) * int(q["height"])
        last = area
    assert last == 8048852124


def check_highways(result, replay):
    traces = defaultdict(list)
    for v in rows("periods"):
        traces[v["rule"]].append(tuple(int(v[k]) for k in ("phase", "x", "y", "incoming_heading", "read")))
    assert set(traces) == {r for r, q in result.items() if q["display"] == "highway"}
    records = rows("highways")
    assert len(records) == 45 and {v["rule"] for v in records} == set(traces)
    for q in records:
        r = q["rule"]
        p, dx, dy, start, path, pose, full = [
            int(q[k]) for k in ["period", "dx", "dy", "detected", "path", "pose", "full"]
        ]
        assert (dx or dy) and path <= pose <= full <= start and result[r]["moves"] - start > 10**7
        block = traces[r]
        assert p == len(block)
        known = {}
        for cycle in range(2):
            for i, (j, x, y, d, c) in enumerate(block):
                assert i == j and 0 <= d < 4 and 0 <= c < len(r)
                dest = (d + (1 if r[c] == "R" else -1)) % 4
                cell = (x + cycle * dx, y + cycle * dy)
                assert known.get(cell, c) == c
                known[cell] = (c + 1) % len(r)
                _, u, v, heading, _ = block[(i + 1) % p]
                assert (x + (0, 1, 0, -1)[dest], y + (1, 0, -1, 0)[dest], dest) == (
                    u + (dx if i + 1 == p else 0),
                    v + (dy if i + 1 == p else 0),
                    heading,
                )
        headings = [v[3] for v in block]
        assert all(headings[:k] * (p // k) != headings for k in range(1, p) if p % k == 0)
        if replay:
            run = subprocess.run(
                [replay, r, str(p), str(dx), str(dy), str(start)],
                text=True,
                check=True,
                capture_output=True,
            )
            assert run.stderr.strip() == f"onsets {path} {pose} {full}"
            assert [tuple(map(int, row)) for row in list(csv.reader(io.StringIO(run.stdout)))[1:]] == block
    print(
        "Checked 45 periods and",
        sum(map(len, traces.values())),
        "departures.",
        "Forward rays replayed." if replay else "Use --replay for blank ancestry and forward rays.",
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--replay", help="path to the Highway Atlas replay executable")
    parser.add_argument("--write", action="store_true", help="regenerate rules.csv")
    args = parser.parse_args()
    if not __debug__:
        raise RuntimeError("Run without -O so assertions are active.")
    tracks, cohort, result = analyse()
    statistics(tracks, cohort, result)
    check_short_states(tracks)
    check_other_records(tracks)
    check_highways(result, args.replay)
    stream = io.StringIO()
    writer = csv.DictWriter(stream, fieldnames=next(iter(result.values())).keys(), lineterminator="\n")
    writer.writeheader()
    for row in result.values():
        writer.writerow({k: format(v, ".9f") if isinstance(v, float) else v for k, v in row.items()})
    path = DATA / "rules.csv"
    if args.write:
        path.write_text(stream.getvalue())
    assert path.read_text() == stream.getvalue()
    print("Reproduced 236 words, 38 orbits, 172 follow-ups and 11 net changes.")


if __name__ == "__main__":
    main()
