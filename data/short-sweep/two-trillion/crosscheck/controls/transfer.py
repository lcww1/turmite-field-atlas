"""Optional external Golly and pinned CPU bridge rechecks on the eight example seeds."""

import os, sys, hashlib, csv, json
from pathlib import Path

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br
from series import root, rows, Template, delta, prefix


def run(seedpath, statistics, table):
    src = seedpath.stem.split("-")[0]
    word = seedpath.stem.split("-")[-1]
    state = json.loads(seedpath.read_text())
    line = next(
        q for q in (root / "cuts.txt").read_text().splitlines() if q.split()[0] == src
    )
    model = Template(src, *map(int, line.split()[1:]), {})
    assert model.check_transplant(word) == state
    path = Path(sys.argv[1]) / seedpath.stem
    path.mkdir(parents=True)
    d = int(statistics["duration"])
    clocks = [0, 1, 2, d - 1, d, d + 1, 2 * d + 128, 3 * d + 384, 4 * d + 768]
    status, states = br.run_cpu(state, clocks, path)
    assert status["status"] == "PASS"
    reference = {q["state"]["step"]: q["state"] for q in states}
    x, y, h, _ = state["head"]
    g = {(i, j): k for i, j, k in state["cells"]}
    for t in range(clocks[-1] + 1):
        (a, b, d, c), _ = model.locate(model.T + t)
        v = g.get((x, y), 0)
        assert (a, b, d, c % len(word)) == (x, y, h, v) and word[v] == prefix[c]
        if t in clocks:
            exp = br.normalise(
                dict(
                    format=state["format"],
                    step=t,
                    rule=word,
                    head=[x, y, h, 1],
                    cells=[[i, j, k] for (i, j), k in g.items() if k],
                )
            )
            assert br.compare(exp, reference[t])["status"] == "PASS"
            proc, actual = br.run_golly(
                state, t, path, label="g" + str(t), golly_version="5.0"
            )
            assert proc["status"] == "PASS"
            assert br.compare(exp, actual)["status"] == "PASS"
            table.writerow([src, word, t, x, y, h, v, br.digest(actual)])
        g[x, y] = (v + 1) % len(word)
        h = (h + (1 if word[v] == "R" else -1)) % 4
        x += delta[h][0]
        y += delta[h][1]
    print(src, "to", word, len(clocks), "verified state hashes")


if __name__ == "__main__":
    assert (
        hashlib.sha256(Path(br.BGOLLY).read_bytes()).hexdigest()
        == "c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9"
    )
    dest = Path(sys.argv[1])
    dest.mkdir(parents=True)
    D = {q["word"]: q for q in rows("output/series.csv")}
    with (dest / "matches.csv").open("w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["template", "word", "time", "x", "y", "d", "read", "sha256"])
        for path in sorted((root / "output").glob("*-to-*.json")):
            run(path, D[path.stem.split("-")[0]], out)
