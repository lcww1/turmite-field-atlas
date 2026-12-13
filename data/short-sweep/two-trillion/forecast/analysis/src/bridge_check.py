from pathlib import Path
import csv, sys, os, subprocess

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br


def test(w, source, target):
    result = Path(subprocess.check_output(["pwd"], text=True).strip())
    run = result / target / w
    run.mkdir(parents=True)
    txt = subprocess.check_output(
        ["build/trace", w, source / (w + ".zstblocks"), "4096"], text=True
    )
    path = [tuple(map(int, x.split())) for x in txt.splitlines()]
    cells = {}
    for t, x, y, d, c in path:
        cells.setdefault((x, y), c)

    def state(k):
        t, x, y, d, c = path[k]
        assert cells[x, y] == c
        return br.normalise(
            dict(
                format=br.FORMAT,
                rule=w,
                step=t,
                head=[x, y, d, 1],
                cells=[[i, j, a] for (i, j), a in cells.items() if a],
            )
        )

    seed = state(0)
    base = seed["step"]
    br.dump(run / "seed.json", seed)
    picks = [0, 1, 2, 3, 4, 7, 64, 255, 256, 257, 511, 512, 513, 1024, 2048, 4096]
    result, records = br.run_cpu(seed, [base + k for k in picks], run)
    assert result["status"] == "PASS", result
    states = {v["state"]["step"]: v["state"] for v in records}
    out = []
    for k, (t, x, y, d, c) in enumerate(path):
        assert cells[x, y] == c and t == base + k
        if k in picks:
            expected = state(k)
            assert br.compare(expected, states[t])["status"] == "PASS"
            r, s = br.run_golly(seed, t, run, label="h" + str(k))
            assert r["status"] == "PASS", r
            verdict = br.compare(expected, s)
            assert verdict["status"] == "PASS", verdict
            out.append((w, base, k, t, x, y, d, verdict["golly_sha256"]))
        cells[x, y] = (c + 1) % len(w)
    with (run / "matches.csv").open("w") as f:
        wr = csv.writer(f, lineterminator="\n")
        wr.writerow("rule,start,offset,clock,east,north,heading,sha256".split(","))
        wr.writerows(out)
    print(w, base, len(out), "compared", len(cells), "sites", flush=True)


for w in sys.argv[3:]:
    test(w, Path(sys.argv[1]), Path(sys.argv[2]))
