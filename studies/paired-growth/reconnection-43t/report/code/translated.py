"""Forward validation on the first occurrence per placement at sampled homes.
Search all four rotations. Restrict the centre of the local pattern to a box
inside the measured upper half. No mirroring. One billion moves per trial."""

from pairgate import *
from guards import read
from observe import records
from concurrent.futures import ThreadPoolExecutor
from collections import Counter
from hashlib import sha256
import subprocess

STEP = 10**9
FOLDER = Path("work/translated-tests")
CIRCUIT = ast.literal_eval(
    (P.parent / "lean/PairGate26.lean")
    .read_text()
    .split("def circuit : List Pose :=", 1)[1]
    .split("\n\n", 1)[0]
    .strip()
)
FIELDS = "through trips hit switch opening_home opening_rank after_open split split_home split_rank turns_differ left_right exact_eight".split()
TAIL = "site heading paired up_a up_b digit_a digit_b".split()


def placements(r):
    t, f = cuts(R, r)
    d = digitfield(f)
    for k in range(4):

        def move(x, y, h):
            x -= 47
            y -= 10
            for _ in range(k):
                x, y = y, -x
            return x, y, (h + k) % 4

        shifts = [move(*p) for p in CIRCUIT]
        off = {
            (u + 132 * v): ((x, y) in ((47, 7), (47, 8)))
            for (u, v, h), (x, y, _) in zip(shifts, CIRCUIT, strict=True)
        }
        dx, dy, _ = shifts[4]
        for x in range(-51, 73):
            for y in range(5 + (x + k) % 2, 72, 2):
                j = ix((x, y))
                if d[j] != d[j + dx + 132 * dy] or not all(
                    (1 <= d[j + w] <= 4) == v for w, v in off.items()
                ):
                    continue
                qs = [(x + u, y + v, h) for u, v, h in shifts]
                need(orbit(qs[0], d) == qs[:4] and orbit(qs[4], d) == qs[4:])
                need(len({colour(p, d) for p in qs}) == 1)
                phase = (t + 4 * int(colour(qs[0], d) == colour(H, d))) % 8
                row = dict(
                    checkpoint=r["t"],
                    home=t,
                    x=x,
                    y=y,
                    rotation=k,
                    initial=d[j],
                    switch_phase=phase,
                )
                params = f"{t} {t + STEP}\n" + "".join(f"{ix(p)} {p[2]}\n" for p in qs)
                yield row, params.encode() + bytes(d), qs


def run(trial):
    row, source, poses = trial
    ident = sha256(Path("report/code/translated.cpp").read_bytes() + source).hexdigest()
    path = FOLDER / ident
    if not path.exists():
        values = subprocess.check_output(
            ["nice", "-n", "15", "work/translated"], input=source
        )
        path.write_bytes(values)
    a, b = FIELDS, TAIL
    data = dict(zip(a + b, map(int, path.read_text().split()), strict=True))
    if data["switch"]:
        need(data["opening_home"] % 8 == row["switch_phase"])
        need(data["opening_home"] <= data["switch"] < row["home"] + STEP)
        p = (data["site"] % 132 - 55, data["site"] // 132 - 76, data["heading"])
        need(opposite(p) in poses and p not in poses and p[:2] != poses[4][:2])
        data["port"] = poses.index(opposite(p))
    else:
        data["port"] = -1
    return row | data


def main(live, recheck):
    FOLDER.mkdir(exist_ok=True)
    seen = set()
    tasks = []
    inputs = scans() if live else records("report/raw/walk")
    with ThreadPoolExecutor(max_workers=3) as pool:
        for r in inputs:
            if r["kind"] not in ("I", "C") or r["t"] >= T1:
                continue
            for trial in placements(r):
                row = trial[0]
                key = row["x"], row["y"], row["rotation"]
                if key in seen:
                    continue
                seen.add(key)
                tasks.append(pool.submit(run, trial))
        results = [f.result() for f in tasks]
    print(
        "Trials",
        len(results),
        "starting digits",
        Counter(q["initial"] for q in results),
    )
    for k in [
        "hit",
        "switch",
        "after_open",
        "split",
        "turns_differ",
        "left_right",
        "exact_eight",
    ]:
        print(k, sum(bool(r[k]) for r in results))
    print(
        "Split by side", Counter((r["up_a"], r["up_b"]) for r in results if r["split"])
    )
    print(
        "Gaps",
        Counter(
            min(6, r["split_rank"] - r["opening_rank"]) for r in results if r["split"]
        ),
    )
    if not live:
        if recheck:
            need(
                read(P / "translated.csv")
                == [{k: str(v) for k, v in r.items()} for r in results]
            )
        else:
            save("translated.csv", results)
    return results


if __name__ == "__main__":
    main("--live" in sys.argv, "--check" in sys.argv)
