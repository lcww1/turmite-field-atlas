"""Sensitivity checks on copies of one known record. Physical logs remain unaltered."""

from crossing import DATA, END, events, inspect, chart, follow, strip
from observe import projected
from copy import deepcopy


def run(folder):
    w = "LRRRRLLLLLL"
    s = 69
    d = 7
    raw, _, _ = events(folder, w, END)
    r = inspect(w, raw, s)
    good = projected(w, raw, r, d)
    assert good["hit"] == good["duration"] == good["writes"] == good["field"] == 1
    # Insert a whole colour cycle in a single ledger count. Every first read is unchanged.
    # This logical corruption checks the test predicate, without claiming a possible walk.
    modified = deepcopy(raw)
    v = modified[s]
    support = list(follow(w, modified, s)[1])
    i = v.deltas.index(1)
    z = list(v.deltas)
    z[i] += len(w)
    v.deltas = tuple(z)
    j = list(strip(s, d)).index(chart(v, d, support[i]))
    y = list(v.changes)
    y[j] += len(w)
    v.changes = tuple(y)
    a = inspect(w, modified, s)
    q = projected(w, modified, a, d)
    assert a["changed"] == a["touched"] == 2 and a["writes"] == 2 + len(w)
    assert q["field"] == q["duration"] == q["ordered"] == q["raw"] == 1
    assert q["hit"] == q["writes"] == a["joint"] == a["two_write"] == 0
    # Perturb the recorded penultimate site without changing counts.
    modified = deepcopy(raw)
    modified[s].pre2 = (999, 999)
    a = inspect(w, modified, s)
    q = projected(w, modified, a, d)
    assert (
        q["wrong_departure_counts"] == 0
        and q["penultimate"] == q["writes"] == q["hit"] == 0
    )
    # Restore the field and change only the recorded previous heading.
    modified = deepcopy(raw)
    modified[s - 1].h = (modified[s - 1].h + 2) % 4
    a = inspect(w, modified, s)
    q = projected(w, modified, a, d)
    assert q["writes"] == q["field"] == 1 and q["pose"] == q["hit"] == 0
    print("Rejected counter, timing and heading corruptions on copied records.")


if __name__ == "__main__":
    run(DATA / "late")
