"""Combine successful longer probes with the initial comparison while keeping each pass visible."""

from pathlib import Path
import csv, gzip, sys

root = Path(__file__).resolve().parent.parent


def read(p):
    if p.exists():
        with p.open() as f:
            return list(csv.DictReader(f))
    with gzip.open(p.with_suffix(".csv.gz"), "rt") as f:
        return list(csv.DictReader(f))


def generate():
    results = []
    for d in sorted(root.glob("**/data/overview.csv")):
        for r in read(d):
            w = r["rule"]

            def sub(n):
                p = d.parent / (n + ".csv")
                return (
                    [a for a in read(p) if a["target"] == w]
                    if p.exists() or p.with_suffix(".csv.gz").exists()
                    else []
                )

            direct = sub("comparisons")
            more = sub("extension")
            candidates = {q["number"]: q for q in direct}
            if more:
                assert {q["number"] for q in more} == {
                    q["number"] for q in direct if not q["probe"]
                }
                candidates.update({q["number"]: q for q in more})
            assert len(candidates) == int(r["eligible"])
            assert all(q["probe"] for q in candidates.values())
            chron = [q for q in candidates.values() if q["same_order"] == "True"]
            drawing = [
                q
                for q in candidates.values()
                if q["same_drawing"] == "True" and q["same_order"] == "False"
            ]
            best = min([int(x["path"]) for x in chron], default="")
            cases = [x["number"] for x in chron if int(x["path"]) == best]
            assert len({q["number"] for q in direct}) == len(direct)
            results.append(
                dict(
                    word=w,
                    period=r["period"],
                    number=r["number"],
                    prefix=r["prefix"],
                    edges=r["edges"],
                    descriptors=r["descriptor_count"],
                    assigned=r["assigned"],
                    compatible=len(candidates),
                    retried=len(more),
                    matched_order=len(chron),
                    same_edges_other_order=len(drawing),
                    different_edges=len(candidates) - len(chron) - len(drawing),
                    earliest_replayed_path=best,
                    earliest_examples=" ".join(cases),
                    other_replays=len(sub("related")),
                )
            )
    return results


if __name__ == "__main__":
    a = generate()
    if "--save" in sys.argv:
        with (root / "summary.csv").open("w") as f:
            z = csv.DictWriter(f, fieldnames=list(a[0]), lineterminator="\n")
            z.writeheader()
            z.writerows(a)
    else:
        assert read(root / "summary.csv") == [
            {k: str(v) for k, v in r.items()} for r in a
        ]
    print("Combined replay totals checked")
