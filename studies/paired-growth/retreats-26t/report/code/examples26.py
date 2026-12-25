"""Freeze checkable trips ending in the first switch, split and exact eight-pose circuit."""

from translated import *
import struct
from collections import defaultdict
import analogues


def extract(job):
    (t, r), ends = job
    base = next(
        q for q in (scans() if LIVE else records("report/raw/walk")) if q["t"] == r
    )
    start, f = cuts(R, base)
    need(start == t)
    arg = f"{t}\n".encode() + digitfield(f) + "".join(f"{u}\n" for u in ends).encode()
    sig = sha256(Path("report/code/before.cpp").read_bytes() + arg).hexdigest()
    p = FOLDER / ("pre-" + sig)
    if not p.exists():
        p.write_bytes(
            subprocess.check_output(["nice", "-n", "15", "work/before"], input=arg)
        )
    data = p.read_bytes()
    need(len(data) == 20072 * len(ends))
    return {u: data[j * 20072 : (j + 1) * 20072] for j, u in enumerate(ends)}


def main(rows, verify=False):
    jobs = defaultdict(set)
    for a in rows:
        for field in analogues.KEYS:
            if a[field]:
                jobs[a["home"], a["checkpoint"]].add(a[field])
    bag = {}
    with ThreadPoolExecutor(max_workers=3) as pool:
        for block in pool.map(extract, [(q, sorted(ends)) for q, ends in jobs.items()]):
            need(not set(bag).intersection(block))
            bag.update(block)
    frames = b"".join(bag[u] for u in sorted(bag))
    out = analogues.verify(rows, frames)
    if not LIVE:
        if verify:
            need(analogues.P.joinpath("analogues.bin").read_bytes() == frames)
        else:
            analogues.P.joinpath("analogues.bin").write_bytes(frames)
            save("analogues.csv", out)


if __name__ == "__main__":
    LIVE = "--live" in sys.argv
    if LIVE:
        rows = []
        seen = set()
        for r in scans():
            if r["t"] >= T1:
                break
            for trial in placements(r):
                start = trial[0]
                key = start["x"], start["y"], start["rotation"]
                if key in seen:
                    continue
                seen.add(key)
                p = (
                    FOLDER
                    / sha256(
                        Path("report/code/translated.cpp").read_bytes() + trial[1]
                    ).hexdigest()
                )
                if p.is_file():
                    rows.append(run(trial))
    else:
        rows = [{k: int(v) for k, v in r.items()} for r in read(P / "translated.csv")]
    main(rows, "--check" in sys.argv)
