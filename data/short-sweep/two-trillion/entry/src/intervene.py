"""Third replay on a fixed, exploratory selection. See EDIT-PLAN.md."""

from concurrent.futures import ThreadPoolExecutor
import subprocess
from pathlib import Path
import sys
from compare import rows, save
from verify import verify_projection


def cases():
    target = {q["number"]: q["turns"] for q in rows("data/roster.csv")}
    byid = {q["number"]: q for q in rows("walks.csv")}
    records = {
        (a["number"], int(a["clock"])): a
        for a in rows("approaches.csv")
        if a["kind"] == "longest"
    }
    for s in rows("samples.csv.gz"):
        n = s["number"]
        info = byid[n]
        if s["stop"] != "budget" or not int(s["match"]):
            continue
        a = records[n, int(s["failed_move"]) - 1]
        if a["edits"] != "1" and int(a["run"]) < 180:
            continue
        assert a["mirror"] == "0"
        radius = max(abs(int(s[k])) for k in ("left", "right", "bottom", "top"))
        yield n, info["word"], target[n], a, radius


def check(exe, item):
    n, w, target, a, radius = item
    args = (
        [exe, w, target]
        + [
            a[k]
            for k in (
                "clock",
                "x",
                "y",
                "heading",
                "read",
                "first_edit",
                "run",
                "phase",
            )
        ]
        + [str(radius), a["next_failure"]]
    )
    out = subprocess.run(args, text=True, capture_output=True)
    if out.returncode:
        raise ValueError((n, out.stderr))
    keys = (
        "verdict",
        "first_failure",
        "failure_x",
        "failure_y",
        "failure_read",
        "copies_before_closure",
        "closure_tests",
        "colours",
    )
    z = dict(zip(keys, out.stdout.strip().split(","), strict=True))
    assert (z["verdict"] == "permanent") == (a["edits"] == "1")
    assert z["first_failure"] == a["next_failure"]
    witness = dict(number=n, kind=a["kind"], clock=a["clock"], colours=z.pop("colours"))
    verify_projection(w, target, a, witness["colours"])
    print(n, w, a["clock"], a["run"], a["edits"], z, flush=True)
    return dict(word=w, **a, **z), witness


def main():
    exe = Path(sys.argv[1]).resolve()
    trials = list(cases())
    print(
        "Interventions",
        len(trials),
        "cost",
        sum(int(a["clock"]) for _, _, _, a, _ in trials),
        flush=True,
    )
    with ThreadPoolExecutor(3) as pool:
        findings = list(pool.map(lambda case: check(exe, case), trials))
    save("edits.csv", [z for z, _ in findings])
    save("edit-strips.csv.gz", [v for _, v in findings])


if __name__ == "__main__":
    main()
