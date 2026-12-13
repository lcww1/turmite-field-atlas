"""Build compact tables after the final writer and independent replays exit."""

from pathlib import Path
from compare import rows, save, summaries, parents, pair_table
from run import roster, panel, sha
import sys

root = Path(sys.argv[1])
audit = Path(sys.argv[2])
Path("traces").mkdir(exist_ok=True)
samples = {}
traces = {}
attempts = []
witnesses = []
verified = []
audit_keys = [
    "word",
    "replayed",
    "samples",
    "failures_checked",
    "extended_windows",
    "candidate_period",
    "verified_period",
    "future_checks",
    "target",
    "last_before_move",
    "result",
]
for r in roster:
    w, n = r["word"], r["number"]
    assert (root / (w + ".done")).read_text().split()[1] == sha(root / (w + ".csv"))
    samples[n] = rows(root / (w + ".csv"))
    if samples[n][-1]["stop"] == "highway":
        traces[n] = rows(root / (w + ".trace"))
        save("traces/" + n + ".csv", traces[n])
    lines = (audit / (w + ".pass")).read_text().splitlines()
    assert len(lines) == 2
    check = dict(zip(audit_keys, lines[1].split(","), strict=True))
    assert check["word"] == w and check["result"] == "pass"
    verified.append(dict(number=n, **check))
    for q in rows(audit / (w + ".approaches")):
        cells = q.pop("colours")
        attempts.append(dict(number=n, **q))
        if cells:
            witnesses.append(
                dict(number=n, kind=q["kind"], clock=q["clock"], colours=cells)
            )
save("samples.csv.gz", [dict(number=n, **q) for n, v in samples.items() for q in v])
save("independent.csv", verified)
save("approaches.csv", attempts)
save("witnesses.csv.gz", witnesses)
table = summaries(roster, panel.values(), samples, traces)
save("walks.csv", table)
save("parents.csv", parents(table))
save("pairs.csv", pair_table(table))
print(
    "saved",
    len(table),
    "words",
    len(traces),
    "highways",
    len(attempts),
    "approaches",
    len(witnesses),
    "retained strips",
)
