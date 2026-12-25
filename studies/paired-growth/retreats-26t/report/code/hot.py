"""Reproduce the seven-cell access history from thirteen pairs of full ledgers."""

from localclock import *
from concurrent.futures import ThreadPoolExecutor
import subprocess

ROOT = Path("report/reference")
counters = ROOT / "hot.bin"
meta = ROOT / "hot.csv"


def archive():
    out = []
    with counters.open("wb") as dest:
        for a, b in histories(SITES):
            if a["fields"] == b["fields"]:
                continue
            for r in (a, b):
                with open(r["src"], "rb") as f:
                    f.seek(r["off"])
                    payload = f.read(SIZE * 16)
                need(len(payload) == SIZE * 16)
                out.append([dest.tell(), r["t"], r["x"], r["y"], r["h"]])
                dest.write(payload)
    with meta.open("w") as dest:
        w = csv.writer(dest, lineterminator="\n")
        w.writerow("off t x y h".split())
        w.writerows(out)


def run(q):
    inp = " ".join(str(r[k]) for r in q for k in ("off", "t", "x", "y", "h")) + "\n"
    inp += "".join(f"{x} {y}\n" for x, y in SITES)
    return subprocess.check_output(["work/cellclock", counters], input=inp, text=True)


def replay():
    rows = read(meta)
    need(len(rows) % 2 == 0 and counters.stat().st_size == len(rows) * SIZE * 16)
    jobs = list(zip(rows[::2], rows[1::2], strict=True))
    need(
        [(a["t"], b["t"]) for a, b in jobs]
        == [
            (r["start"], r["end"])
            for r in read(P / "local-blocks.csv")
            if r["replay"] == "1"
        ]
    )
    with ThreadPoolExecutor(max_workers=3) as pool:
        data = "".join(pool.map(run, jobs))
    need((P / "local-events.csv").read_text().partition("\n")[2] == data)
    print(
        "Matched both ledger fields at all sites in",
        len(jobs),
        "active blocks. Total moves",
        sum(int(b["t"]) - int(a["t"]) for a, b in jobs),
    )


if __name__ == "__main__":
    if "--archive" in sys.argv:
        archive()
    if "--replay" in sys.argv:
        replay()
