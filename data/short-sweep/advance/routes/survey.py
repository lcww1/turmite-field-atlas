"""Freeze-aware comparison of the specified length-19 families."""

from pathlib import Path
from itertools import product
from collections import Counter
import subprocess as sp, sys, csv, json, hashlib
from routes import *


def write(p, rows):
    with p.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def words():
    for tail in product("LR", repeat=6):
        w = B[:13] + "".join(tail)
        yield w


def canon(w):
    x = w.translate(str.maketrans("LR", "RL"))
    return min(v[i:] + v[:i] for v in (w, x) for i in range(len(v)))


def record(w, run):
    raw = Path("work/longer") / (w + ".log")
    target = Path("tests") / (w + ".log")
    cert = target.with_suffix(".proof")
    if run:
        sp.run(["work/longer_trial", w], check=True)
        target.write_bytes(raw.read_bytes())
    lines = target.read_text().splitlines()
    kind, t, z, guard, *ans = lines[-1].split()
    src = lines[-2].split()
    assert kind == "test" and src[:2] == ["read", t]
    if ans == ["none"]:
        assert int(z) > 2097152 and (int(guard) or int(t) == 4000000000)
        return t, src[2], "guard" if int(guard) else "finite", None
    period, dx, dy = ans
    if run:
        cert.write_bytes(
            sp.check_output(["work/longer_certificate", w, t, period, dx, dy])
        )
    header = cert.read_text().splitlines()[0].split()
    assert header == [w, t, period, dx, dy, src[2], *src[5:]]
    return t, src[2], "proved", cert


def evaluate(run):
    results = []
    graphs = {n: Routes(n) for n in profiles}
    for w in words():
        group = profile(w)
        t, a, status, cert = record(w, run)
        d = dict(
            rule=w,
            cycle=canon(w),
            sample="primary" if group in ("first", "second") else "secondary",
            opening=group,
            step=t,
            area=a,
            status=status,
            period="",
            dx="",
            dy="",
            path="",
            pose="",
            read="",
            order="",
            previous="",
            extended="",
            family="",
            cut="",
            rank="",
            multiplicity="",
        )
        if cert:
            lines = cert.read_text().splitlines()
            wd, s, r = read(cert)
            assert wd == w
            d["period"], d["dx"], d["dy"] = lines[0].split()[2:5]
            d["path"], d["pose"], d["read"] = lines[1].split()[:3]
            d["order"] = hashlib.sha256(
                min(s[i:] + s[:i] for i in range(len(s))).encode()
            ).hexdigest()
            g = graphs[group]
            old = compare(graphs["base"], w, s, r)
            new = compare(g, w, s, r)
            assert not old or new
            d["previous"] = int(bool(old))
            d["extended"] = int(bool(new))
            if new:
                d["cut"], d["rank"], d["family"], se = new
                d["multiplicity"] = g.ways(len(s))
        results.append(d)
        print(w, group, status, d["period"], d["family"], flush=True)
    write(Path("fresh.csv"), results)
    print(
        "Full",
        len(results),
        "literal words",
        len(set(v["cycle"] for v in results)),
        "cycles",
    )
    for name in ("first", "second", "third", "base", "primary", "secondary"):
        sub = [r for r in results if name in (r["opening"], r["sample"])]
        print(
            name,
            len(sub),
            Counter((r["status"], r["family"]) for r in sub),
            len(set(r["order"] for r in sub if r["order"])),
            "orders",
        )


if __name__ == "__main__":
    assert sys.argv[1:] in (["--run"], ["--score"])
    sp.run(["shasum", "-a", "256", "-c", "protocol.sha256"], check=True)
    evaluate(sys.argv[1] == "--run")
