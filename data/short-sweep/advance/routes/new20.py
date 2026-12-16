"""Apply the second frozen comparison to all 80 targeted length-20 words."""

from extras import *
from four import P16, ground, pair, prepare, construct, check
from survey import record, canon, write
import csv, hashlib, os, subprocess as sp, sys
from collections import Counter

classes = {"A15": A[:15], "B15": P15, "C16": P16}


def cohorts():
    for group, prefix in classes.items():
        for extra in product("LR", repeat=20 - len(prefix)):
            yield group, prefix + "".join(extra)


def build_engines():
    target = Path("work")
    target.mkdir()
    (target / "longer").mkdir()
    Path("tests").mkdir()
    for name in (ROOT / "source").glob("*"):
        text = name.read_text()
        if name.suffix == ".cpp" and name.name.startswith("longer_"):
            text = (
                text.replace("==19", "==20")
                .replace("<=19", "<=20")
                .replace(",19,2097152", ",20,2097152")
            )
        (target / name.name).write_text(text)
    sp.run(
        "clang++ -std=c++17 -O3 -mcpu=native -I/opt/homebrew/include work/longer_trial.cpp -L/opt/homebrew/lib -lzstd -lz -o work/longer_trial".split(),
        check=True,
    )
    sp.run(
        "clang++ -std=c++17 -O2 -pedantic-errors work/longer_certificate.cpp -o work/longer_certificate".split(),
        check=True,
    )


def frames4(word, t, r):
    n, rem = divmod(len(t) - 1104, 80)
    if rem or n < 0 or not word.startswith(P16):
        return None
    for h0 in range(4):
        h = h0
        x = y = 0
        trace = []
        for ch in t:
            d = (h + (1 if ch == "R" else -1)) % 4
            trace.append((x, y, h, d))
            x += DX[d]
            y += DY[d]
            h = d
        if (x, y, h) != (-4, 4, h0):
            continue
        bot = min(x + y for x, y, h, g in trace)
        for cut, (a, b, d, _) in enumerate(trace):
            if a + b != bot or d != 2:
                continue
            rows = defaultdict(list)
            for j in range(cut, cut + len(trace)):
                x, y, h, g = trace[j % len(t)]
                rows[x + y - bot].append((x - a - 4 * (j >= len(t)), h, g))
            if len(rows) != 31 + 2 * n or rows[0] != ground:
                continue
            rows = [rows[i] for i in range(len(rows))]
            u = idx = 0
            for k in range(n):
                choices = [
                    b for b in (0, 1) if rows[10 + k * 2 : 12 + k * 2] == pair(u, b)
                ]
                if len(choices) != 1:
                    break
                u = choices[0]
                idx += u << k
            else:
                if rows != construct(n, idx):
                    continue
                se = prepare(word, rows)
                assert (
                    se["turns"] == t[cut:] + t[:cut]
                    and se["reads"] == r[cut:] + r[:cut]
                )
                check(se, 3)
                return cut, idx, "double", se
    return None


@lru_cache(maxsize=None)
def added(key):
    return Extra(key)


def test_new(group, w, s, r, graphs):
    if group == "C16":
        e = frames4(w, s, r)
        if e:
            return e, "four"
    if group == "B15":
        mark = compare(graphs["switch"], w, s, r)
        if mark:
            return mark, "switch"
    if group in ("B15", "C16"):
        mark = compare(graphs["joined"], w, s, r)
        if mark:
            return mark, "reentry"
    if group in ("A15", "B15"):
        key = w[:19] if w[:19] == W376 else w[:18] if w[:18] == W532[:18] else w[:16]
        mark = compare(added(key), w, s, r)
        if mark:
            return mark, "extra"
    return None, ""


def main(run):
    all0 = list(cohorts())
    assert len(set(w for _, w in all0)) == len(all0) == 80
    if run:
        build_engines()
    graphs = {name: Routes(name) for name in profiles}
    graphs.update(joined=Full(), switch=Switch())
    output = []
    for group, w in all0:
        t, a, status, cert = record(w, run)
        d = dict(
            group=group,
            rule=w,
            cycle=canon(w),
            time=t,
            area=a,
            status=status,
            period="",
            dx="",
            dy="",
            onset="",
            read_onset="",
            prior="",
            new="",
            method="",
            cut="",
            rank="",
            order="",
        )
        if cert:
            lines = cert.read_text().splitlines()
            wd, s, r = read(cert)
            assert wd == w
            d["period"], d["dx"], d["dy"] = lines[0].split()[2:5]
            d["onset"], _, d["read_onset"] = lines[1].split()[:3]
            d["order"] = hashlib.sha256(
                min(s[i:] + s[:i] for i in range(len(s))).encode()
            ).hexdigest()
            hit = compare(graphs[profile(w)], w, s, r)
            d["prior"] = int(bool(hit))
            if hit:
                method = hit[2]
            else:
                hit, method = test_new(group, w, s, r, graphs)
            d["new"] = int(bool(hit))
            if hit:
                d["method"] = method
                d["cut"], d["rank"] = hit[:2]
        print(group, w, status, d["period"], d["method"], flush=True)
        output.append(d)
    write(Path("fresh20.csv"), output)
    for group in [*classes, "all"]:
        rows = [z for z in output if group in (z["group"], "all")]
        print(
            group,
            len(rows),
            len(set(z["cycle"] for z in rows)),
            "cycles",
            Counter((z["status"], z["method"]) for z in rows),
            len(set(z["order"] for z in rows if z["order"])),
            "orders",
            len(set(z["order"] for z in rows if z["new"] == 1 and z["prior"] == 0)),
            "rescued orders",
        )


if __name__ == "__main__":
    assert sys.argv[1:] in (["--run"], ["--score"])
    sp.run(["shasum", "-a", "256", "-c", "next.sha256"], check=True)
    os.chdir(ROOT / "twenty")
    main(sys.argv[1] == "--run")
