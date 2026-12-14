"""Write Golly/CPU comparison evidence to a new output directory."""

import csv
import os
import sys
from pathlib import Path

from example import construct, seed, states, word

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br


def check(k, root):
    folder = root / f"k{k}"
    folder.mkdir()
    s = br.normalise(seed(k))
    p = len(construct(k))
    picks = sorted([0, 1, 2, 29, 30, 35, p - 1, p, p + 1, 2 * p, 3 * p, 5 * p])
    status, raw = br.run_cpu(s, picks, folder)
    assert status["status"] == "PASS", status
    cpu = {r["state"]["step"]: r["state"] for r in raw}
    assert sorted(cpu) == picks
    for state, area in states(k, picks):
        i = state["step"]
        expected = br.normalise(state)
        assert br.compare(expected, cpu[i])["status"] == "PASS"
        r, g = br.run_golly(s, i, folder, label="t" + str(i))
        assert r["status"] == "PASS", r
        a = br.compare(expected, g)
        assert a["status"] == "PASS", a
        yield [word, k, p, len(s["cells"]), i, *state["head"][:3], a["golly_sha256"]]


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("assertions required")
    out = Path(sys.argv[1]).resolve()
    out.mkdir()
    with (out / "states.csv").open("w") as f:
        tab = csv.writer(f, lineterminator="\n")
        tab.writerow(
            ["word", "k", "period", "marks", "step", "east", "north", "heading", "state_sha256"]
        )
        for k in [0, 1, 2, 3, 4, 8, 16, 64]:
            tab.writerows(check(k, out))
            print("Checked k", k, flush=True)
