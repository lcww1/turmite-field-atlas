"""Recover every measured one-gap two-row comparison from the nearest ledger."""

from extract import *
from concurrent.futures import ThreadPoolExecutor


def trial(row):
    t = int(row["first"])
    src = get(t)
    f = bytearray(src)
    schedule = []
    clocks = []
    lengths = []
    routes = []
    for j in range(8):
        clocks.append(t)
        tr = tape(H, f)
        t += len(tr)
        lengths.append(len(tr))
        ins = [p[0] for p, c in tr if p[1:] == (2, 0)]
        outs = [p[0] for p, c in tr if p[1:] == (1, 2)]
        routes.append((ins, outs))
        if j < 7:
            need((ins, outs) in [([0], [-1]), ([], [])], "prefix")
            schedule.append("x" if ins else "-")
    need(schedule.count("-") == 1 and clocks[7] == int(row["next_contact"]), "one gap")
    slot = schedule.index("-")
    ins, outs = routes[-1]
    need(
        slot > 0
        and len(ins) == int(row["entries"])
        and ins[0] == int(row["next_inlet"])
        and outs[-1] == int(row["exit"]),
        "last contact",
    )
    need(ins[0] != 2 or slot in (3, 6), "theorem")
    z = dict(
        first=clocks[0],
        gap_after=slot,
        gap_moves=lengths[slot],
        next_home=clocks[-1],
        inlets=" ".join(map(str, ins)),
        landings=" ".join(map(str, outs)),
        outcome=row["outcome"],
        lengths=" ".join(map(str, lengths)),
    )
    return z, src


def check():
    rows = [
        r
        for r in read(P / "after-six.csv")
        if r["side"] == "top"
        and r["line"] == "2"
        and r["inlet"] == "0"
        and r["next_rank"]
        and int(r["next_rank"]) - int(r["rank"]) == 7
    ]
    with ThreadPoolExecutor(max_workers=6) as pool:
        results = list(pool.map(trial, rows))
    save("gaps.csv", [r for r, _ in results])
    dest = Path("report/witness")
    (dest / "gaps.csv").write_bytes((P / "gaps.csv").read_bytes())
    (dest / "gaps.bin").write_bytes(b"".join(d for _, d in results))
    print(
        "Single gaps",
        len(results),
        Counter(r["gap_after"] for r, _ in results),
        Counter(r["gap_after"] for r, _ in results if r["inlets"].split()[0] == "2"),
    )


if __name__ == "__main__":
    check()
