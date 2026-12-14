"""Check that each cross-study claim uses the actual trial and the same chronology."""

import collections, csv, gzip, hashlib, io, sys
from pathlib import Path

here = Path(__file__).resolve().parent
sys.path.insert(0, str(here / "competitor"))
from transfer import identity

csv.field_size_limit(1000000)


def rows(p):
    with gzip.open(p, "rt") if p.suffix == ".gz" else p.open() as f:
        return list(csv.DictReader(f))


def join(panel):
    long = here / "competitor"
    proof = here / "highway"
    assert (panel / "traces/41-1.csv").read_bytes() == (
        proof / "trial.csv"
    ).read_bytes()
    assert gzip.decompress(
        (panel / "long-period/period.csv.gz").read_bytes()
    ) == gzip.decompress((long / "period-197076.csv.gz").read_bytes())
    ref = "".join(
        "LLRLRRLRLRR"[int(r["read"])] for r in rows(panel / "data/period.csv")
    )
    assert ref == (proof / "target.txt").read_text().strip()
    sets = []
    for name in ("landmark", "follow"):
        rec = {r["id"]: r for r in rows(panel / (name + ".csv"))}
        traces = collections.defaultdict(list)
        with gzip.open(panel / (name + "-traces.csv.gz"), "rt") as stream:
            for r in csv.DictReader(stream):
                w = rec[r["id"]]["word"]
                t = traces[r["id"]]
                assert len(t) == int(r["phase"])
                t.append(w[int(r["read"])])
        orders = {q: "".join(a) for q, a in traces.items()}
        assert orders.keys() == {q for q, v in rec.items() if int(v["period"]) > 0}
        assert all(
            len(t) == int(rec[q]["period"])
            and (identity(t) == identity(ref)) == (rec[q]["status"] == "target")
            for q, t in orders.items()
        )
        assert len(rec) == (384 if name == "landmark" else 187)
        sets.append((rec, orders))
    (base, A), (follow, B) = sets
    assert len(A) == 197 and len(B) == 72 and A.keys().isdisjoint(B)
    assert follow.keys() == base.keys() - A.keys()
    assert sum(identity(t) == identity(ref) for t in A.values()) == 2
    assert sum(identity(t) == identity(ref) for t in B.values()) == 0
    assert sum(len(t) == 272 for t in B.values()) == 21
    assert (
        len(set(identity(t) for t in [*A.values(), *B.values()] if len(t) == 272)) == 15
    )
    assert len(set(identity(t) for t in B.values() if len(t) == 272)) >= 1
    assert sum(follow[q]["status"] == "drawing" for q in B) == 12
    for q in follow:
        assert (
            base[q]["word"] == follow[q]["word"] and base[q]["score_status"] == "finite"
        )
    assert int(base["41-1"]["path"]) == 786325939 and int(base["41-1"]["period"]) == 336
    assert (
        int(base["21-3"]["path"]) == 23377535 and int(base["21-3"]["period"]) == 197076
    )
    library = rows(long / "orders.csv.gz")
    origins = {identity(s) for s in A.values()}
    included = {identity(r["turns"]) for r in library if r["source"] != "earlier"}
    assert origins <= included and len(included) == 158 and len(library) == 166
    for r in library:
        if r["source"] == "landmark":
            assert A[r["id"]] == r["turns"] and base[r["id"]]["word"] == r["word"]
    assert (
        sum(
            int(r["period"]) == 272 and r["seed_8"] != ""
            for r in rows(long / "transfer.csv")
        )
        == 16
    )
    print(
        "Both key trials, all 269 observed exits and the 166-order transfer library agree."
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    join(here / "entry" if len(sys.argv) == 1 else Path(sys.argv[1]))
