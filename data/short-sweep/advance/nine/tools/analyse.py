"""Reconcile durations, lengths and CPU measurements without a Lean build."""

import csv
import hashlib
import itertools
import json
import zipfile
from pathlib import Path
from statistics import median

if not __debug__:
    raise SystemExit("Enable Python assertions")
base = Path(__file__).resolve().parents[1]
proof = "TurmiteLean.Highways.SingleRight."


def sha(data):
    return hashlib.sha256(data).hexdigest()


def read(path):
    with (base / path).open() as stream:
        return list(csv.DictReader(stream))


rows = read("evidence/build.csv")
mods = {r["module"][len(proof) :]: r for r in rows}
assert len(rows) == len(mods) == 115
assert len(list((base / "lean").rglob("*.lean"))) == len(rows)
with zipfile.ZipFile(base / "evidence/logs.zip") as archive:
    assert archive.testzip() is None
    for key, r in mods.items():
        m = r["module"]
        assert m.startswith(proof)
        assert (
            sha((base / "lean" / (m.replace(".", "/") + ".lean")).read_bytes())
            == r["source_sha256"]
        )
        for k in ["build", "replay"]:
            data = archive.read(key + "." + k + ".log")
            assert sha(data) == r[k + "_log_sha256"]
            if k == "replay":
                assert "replaying " + m in data.decode().splitlines()

inherited = read("evidence/inherited.csv")
assert len({r["module"] for r in inherited}) == len(inherited) == 1767
with zipfile.ZipFile(base / "prior.zip") as archive:
    assert archive.testzip() is None
    checks = {r["module"]: r["source_sha256"] for r in inherited}
    for name in archive.namelist():
        key = name[:-5].replace("/", ".")
        assert name.endswith(".lean") and checks[key] == sha(archive.read(name))
proposals = read("evidence/proposals.csv")
assert [int(z["rights"]) for z in proposals] == [983040 * i for i in range(1, 86)]
assert all(int(y["clock"]) > int(x["clock"]) for x, y in itertools.pairwise(proposals))
remaining = read("data/remaining.csv")
low = read("data/remaining-low.csv")
assert len(remaining) == 571 and len(low) == 31
ns = [int(r["n"]) for r in remaining]
assert sorted(set(ns)) == ns and not {9, 41, 45, 65, 143, 283} & set(ns)
assert (
    sorted(
        [r for r in remaining if int(r["n"]) < 65],
        key=lambda r: int(r["completed_rights"]),
    )
    == low
)
assert all(56 * int(r["n"]) - 52 == int(r["period"]) for r in remaining)
check = [x.split() for x in (base / "evidence/literal.proof").read_text().splitlines()]
assert check[0] == [
    "LLLLLLLRL",
    "756315030",
    "452",
    "-2",
    "2",
    "1340758",
    "-425",
    "681",
    "2",
    "-658",
    "691",
    "-709",
    "685",
]
assert check[1] == ["756289068", "756289069", "756289256", "756289256", "1086"]
assert all(len(a[0]) == 452 for a in check[2:])
assert "".join(check[0][0][int(k)] for k in check[3][0]) == check[2][0]
assert check[2][0].count("R") == 42 and check[4][0].count("1") == 22


def stats(items):
    d = {"modules": len(items), "bytes": sum(int(r["bytes"]) for r in items)}
    for k in ("build", "replay"):
        for v in ("cpu", "wall"):
            d[k + "_" + v] = round(sum(float(r[k + "_" + v]) for r in items), 4)
        d[k + "_peak_bytes"] = max(int(r[k + "_peak_bytes"]) for r in items)
    d["cpu_s"] = round(d["build_cpu"] + d["replay_cpu"], 4)
    return d


segments = [mods[f"Finite9.Part{i:03}"] for i in range(86)]
groups = [mods[f"Finite9.Group{i:02}"] for i in range(11)]
primary = (
    segments + groups + [mods["Checked9"], mods["Grouping"], mods["Finite9.Entrance"]]
)
onsets = [
    r
    for k, r in mods.items()
    if k
    in [
        "NineOnsets",
        "LiteralTick",
        "FirstEvents",
        "OnsetCriteria",
        "Finite9.Comparison",
        "Finite9.Cut",
    ]
    or k.startswith("Finite9.Clip")
]
assert len(primary) == 100 and len(onsets) == 13
counts = {
    "components": stats(segments),
    "groups": stats(groups),
    "final_join": stats([mods["Checked9"]]),
    "highway": stats(primary),
    "onset_extra": stats(onsets),
    "worklists": stats([mods["NineIndex"], mods["NineProgress"]]),
    "new_total": stats(rows),
}
trials = read("evidence/benchmark/trials.csv")
for r in trials:
    src = base / "evidence/benchmark" / (r["module"] + ".lean")
    assert sha(src.read_bytes()) == r["source_sha256"]
metrics = {}
for mode in ["load", "flat", "named", "two"]:
    values = [
        stats([r for r in trials if r["mode"] == mode and int(r["trial"]) == i])
        for i in [1, 2, 3]
    ]
    assert all(v["modules"] == (5 if mode == "two" else 1) for v in values)
    metrics[mode] = {
        "cpu_s": round(median(v["cpu_s"] for v in values), 4),
        "elapsed_s": round(
            median(v["build_wall"] + v["replay_wall"] for v in values), 4
        ),
        "peak_bytes": max(
            max(v["build_peak_bytes"], v["replay_peak_bytes"]) for v in values
        ),
        "bytes": int(median(v["bytes"] for v in values)),
    }
assert len(trials) == 25 and trials[-1]["module"] == "Agree"
for title in ["MissingPart", "WrongOffset"]:
    assert "(kernel)" in (base / "evidence/benchmark" / f"{title}.log").read_text()
right_count = sum(int(row["completed_rights"]) for row in low)
rate = counts["components"]["cpu_s"] * 1e6 / 83587328
report = {
    "modules": counts,
    "benchmark": metrics,
    "proposal_bytes": sum(int(r["bytes"]) for r in proposals),
    "parent_bytes": sum(int(r["bytes"]) for r in inherited),
    "low_rights": right_count,
    "segment_cpu_s_per_million": round(rate, 4),
    "scaled_core_hours": round(rate * right_count / 3.6e9, 3),
}
print(json.dumps(report, indent=2, sort_keys=True))
