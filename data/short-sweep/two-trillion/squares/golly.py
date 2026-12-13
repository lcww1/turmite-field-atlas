"""Cross-check a short sequence via a disposable copy of the Golly 5.0 bridge."""

import os, sys, hashlib, csv
from pathlib import Path

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as b

assert (
    hashlib.sha256(Path(b.BGOLLY).read_bytes()).hexdigest()
    == "c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9"
)
phases = sorted(set(range(0, 2049, 256)) | set(range(1016, 1033)) | {1, 2, 3, 4})


def run(key):
    out = Path(sys.argv[1]) / key
    out.mkdir(parents=True)
    with open(key + ".csv") as f:
        trace = [list(map(int, r)) for r in list(csv.reader(f))[1:]]
    assert len(trace) == 2049
    g = {}
    for t, x, y, d, c in trace:
        g.setdefault((x, y), c)

    def snapshot(i):
        t, x, y, d, c = trace[i]
        assert g[x, y] == c
        return b.normalise(
            dict(
                format=b.FORMAT,
                rule="LRRRLR",
                step=t,
                head=[x, y, d, 1],
                cells=[[u, v, s] for (u, v), s in g.items() if s],
            )
        )

    start = snapshot(0)
    b.dump(out / "seed.json", start)
    proc, rows = b.run_cpu(start, [trace[i][0] for i in phases], out)
    assert proc["status"] == "PASS"
    states = {r["state"]["step"]: r["state"] for r in rows}
    with (out / "matched.csv").open("w") as f:
        table = csv.writer(f, lineterminator="\n")
        table.writerow(["step", "offset", "state_sha256"])
        for i, (t, x, y, d, c) in enumerate(trace):
            assert g[x, y] == c
            if i in phases:
                expected = snapshot(i)
                assert b.compare(expected, states[t])["status"] == "PASS"
                status, state = b.run_golly(
                    start, t, out, label="g" + str(i), golly_version="5.0"
                )
                assert status["status"] == "PASS", status
                assert b.compare(expected, state)["status"] == "PASS"
                table.writerow([t, i, b.digest(state)])
            g[x, y] = (c + 1) % 6
    print(
        key,
        trace[0][0],
        len(phases),
        "three-way state matches. Golly visit history not measured.",
        flush=True,
    )


for name in sys.argv[2:]:
    run(name)
