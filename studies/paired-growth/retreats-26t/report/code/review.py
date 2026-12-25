"""Independent checks on exported evidence. Uses only the Python standard library."""

from pathlib import Path
import csv, struct, sys
import pairgate
from itertools import pairwise

sys.path.insert(0, "report/witness")
import chain, columns, bypass, seven, outward, pairs, radius, detour
from feeding import ix, require
from right import build
from certificates import check
from positive import test

BASE = Path("report")


def table(p):
    with (BASE / p).open() as f:
        return list(csv.DictReader(f))


def sources():
    text = (BASE / "lean/PairBounds.lean").read_text()
    for name in ["age", "budget"]:
        arr = text.split("def " + name + " ", 1)[1].split("([", 1)[1].split("]", 1)[0]
        values = list(map(int, arr.replace("\n", "").split(",")))
        require(values == [getattr(pairs, name)(n) for n in range(100)], name)
    pairs.test()
    text = (BASE / "lean/Edited26.lean").read_text()
    d = dict(outward.sources())["both"]
    for x in (28, 50):
        arr = text.split(f"def digits{x} : List Nat := [")[1].split("]")[0]
        require(list(map(int, arr.split(","))) == [d[ix(x, y)] for y in range(76)], x)
    print(
        "Lean columns and both 100-entry digit tables match the executable witnesses."
    )


def summaries(live):
    sources()
    for n in (15, 17):
        check(n)
    test(True)
    columns.verify()
    groups, states = seven.verify()
    bypass.test()
    routes = detour.test()
    import separate
    separate.verify()
    gates = table("data/pair-gates.csv")
    t = int(gates[0]["home"])
    d = bytearray((BASE / "witness/gate-home.bin").read_bytes())
    current = pairgate.bound(t, d)
    require(gates == [{k: str(v) for k, v in q.items()} for q in current])
    import analogues, check_retreats, json, subprocess

    for case in json.loads((BASE / "witness/retreats.json").read_text()):
        check_retreats.replay(case)
    subprocess.run(
        [sys.executable, "-B", "report/code/retreats.py", "--check"], check=True
    )

    def agree(path, records):
        actual = table("data/" + path + ".csv")
        require(actual == [{k: str(v) for k, v in q.items()} for q in records], path)

    agree("analogues", analogues.verify())
    agree("detours", routes)
    agree("paired-sites", groups)
    agree("seven-states", states)
    frames = list(chain.frames())
    a, b = chain.analyse(frames)
    agree("openings", a)
    agree("links", b)
    agree("radius-tests", radius.explain(frames, a, b))
    boards = {r[0]: r[-1] for r in frames}
    sample = (BASE / "witness/approach.bin").read_bytes()
    require(
        boards[bypass.C0] == sample[:20064] and boards[bypass.C2] == sample[-20064:]
    )
    if live:
        return
    links = table("raw/walk.links")
    for x, y, i, j in [
        (41, 1, 25166847100078, 25571919124650),
        (41, 0, 25166847100081, 25571919124653),
    ]:
        hit = [
            r
            for r in links
            if r["t"] == str(j) and (int(r["x"]), int(r["y"])) == (x, y)
        ]
        require(
            len(hit) == 1 and int(hit[0]["previous"]) == i and hit[0]["read"] == "0"
        )
    print("The two switches refer directly back to the two earlier reads of 9.")


def raw():
    ledgers = [r for r in table("raw/walk.csv") if r["kind"] in ("I", "C")]
    require(len(ledgers) == 101)
    history = {int(r["end"]): r for r in table("data/local-blocks.csv")}
    checks = table("data/checks.csv")
    require(len(checks) == 101)
    start = (BASE / "input/twenty-five-trillion.bin").read_bytes()
    stop = (BASE / "resume/twenty-six-trillion.bin").read_bytes()
    require(len(start) == len(stop) == 321024)
    last = None
    with (BASE / "raw/walk.bin").open("rb") as f:
        for j, (r, a) in enumerate(zip(ledgers, checks, strict=True)):
            t = 25 * 10**12 + j * 10**10
            require(int(r["t"]) == int(a["clock"]) == t and int(r["side"]) == 152)
            f.seek(int(r["off"]))
            buf = f.read(int(r["len"]))
            require(len(buf) == 321024)
            if j == 0:
                require(buf == start)
            if j == 100:
                require(buf == stop)
            pairs1 = list(struct.iter_unpack("<QQ", buf))
            require(sum(n for n, s in pairs1) == t)
            require(all(s <= t and ((s == 0) == (n == 0)) for n, s in pairs1))
            if last is not None:
                require(
                    all(
                        (n == m and s == v) or (n > m and t - 10**10 < s <= t)
                        for (n, s), (m, v) in zip(pairs1, last, strict=True)
                    )
                )
            last = pairs1
            for x, y in seven.SITES:
                require(pairs1[ix(x, y)][0] == int(history[t][f"n{x}_{y}"]))
    from observe import records, board as field
    from conditional import test as conditional_test

    for entry in records("report/raw/walk"):
        if entry["kind"] in ("I", "C"):
            require(all(conditional_test(field(entry))[0].values()))

    clock, board = pairgate.cuts(
        pairgate.R, [q for q in records("report/raw/walk") if q["kind"] == "C"][-1]
    )
    require(
        pairgate.digitfield(board) == (BASE / "witness/gate-home.bin").read_bytes()
        and clock == int(table("data/pair-gates.csv")[0]["home"])
    )
    for name in ["target-blocks", "blocks", "cadence-blocks", "reflection"]:
        require(len(table(f"data/{name}.csv")) == 100, name)
    require(len(table("data/conditional.csv")) == 101)
    require(
        all(
            int(q[k]) == 1
            for q in table("data/conditional.csv")
            for k in ("entry", "finish", "approach", "reads", "turns")
        )
    )
    require(sum(int(q["first"]) for q in table("data/guard-score.csv")) == 1)
    print("Full restart, 101 physical ledgers and 101 controlled checks passed.")


if __name__ == "__main__":
    live = "--partial" in sys.argv
    summaries(live)
    if not live:
        raw()
