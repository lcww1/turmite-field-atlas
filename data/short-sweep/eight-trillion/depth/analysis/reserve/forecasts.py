"""Generate the locked replication predictions from 2T inputs only. No dynamics."""

import csv, io, math, sys
from pathlib import Path
from statistics import mean
from collections import Counter

here = Path(__file__).resolve().parent


def table(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def run():
    starts = table(here.parent.parent / "freeze/selection.csv")
    src = here.parent / "input/forecast/analysis/tables"
    data = {
        r["rule"]: r for r in table(src / "endpoint.csv") if r["regime"] == "compact"
    }
    hashes = {r["rule"]: r["terminal_sha256"] for r in table(src / "stops.csv")}
    files = {r["rule"]: r["sha256"] for r in table(here / "inputs.csv")}
    reserve = [r for r in starts if r["selected"] == "0"]
    C = Counter(r["orbit"] for r in reserve)
    assert set(files) == {r["rule"] for r in reserve}
    assert len(reserve) == 69 and len(data) == 91 and len(C) == 21
    rows = []
    for r in reserve:
        w, c = r["rule"], r["orbit"]
        assert hashes[w] == files[w] and data[w]["orbit"] == c
        ex = [v for v in data.values() if v["orbit"] != c]

        def slope(v):
            return math.log2(int(v["area"]) / int(v["old_area"]))

        forecast = dict(
            pooled=mean(slope(v) for v in ex),
            fixed=2 / 3,
            own=slope(data[w]),
            decade=mean(float(v["prior_decade"]) for v in ex),
        )
        n = int(data[w]["area"])
        row = dict(rule=w, cycle=c, other_phases=C[c] - 1, cycle_size=C[c], area_2T=n)
        for h in 4, 8:
            for key, z in forecast.items():
                row[f"{key}_{h}T"] = format(n * (h / 2) ** z, ".14g")
        rows.append(row)
    dest = here / "predictions.csv"
    buf = io.StringIO()
    wr = csv.DictWriter(buf, fieldnames=rows[0].keys(), lineterminator="\n")
    wr.writeheader()
    wr.writerows(rows)
    if sys.argv[1:] == ["--create"]:
        with dest.open("x") as f:
            f.write(buf.getvalue())
    else:
        for r, a in zip(rows, table(dest), strict=True):
            for k, v in r.items():
                assert (
                    str(v) == a[k]
                    or k.endswith("T")
                    and math.isclose(float(v), float(a[k]), rel_tol=2e-13)
                )
    print("Verified 69 unrun forecasts in 21 cycles at both horizons.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    run()
