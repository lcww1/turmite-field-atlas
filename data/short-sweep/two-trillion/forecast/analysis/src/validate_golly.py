"""Check a 8-period finite restriction at exactly the recorded phase and coordinates."""

from pathlib import Path
import sys, csv, os

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br


def run(w, folder, red):
    target = red / w
    target.mkdir(parents=True)
    row = (folder / (w + ".row")).read_text().split(",")
    p, a, b, path, pose, t0, t = map(int, row[1:])
    with (folder / (w + ".csv")).open() as f:
        r = [list(map(int, v)) for v in list(csv.reader(f))[1:]]

    def point(i):
        q, k = divmod(i, p)
        _, x, y, d, c = r[k]
        return (x + q * a, y + q * b), d, c

    m = 8 * p
    cells = {}
    for i in range(m + 1):
        z, d, c = point(i)
        cells.setdefault(z, c)

    def state(i):
        (x, y), d, c = point(i)
        assert cells[(x, y)] == c
        return br.normalise(
            dict(
                format=br.FORMAT,
                rule=w,
                step=t0 + i,
                head=[x, y, d, 1],
                cells=[[x, y, k] for (x, y), k in cells.items() if k],
            )
        )

    seed = state(0)
    br.dump(target / "seed.json", seed)
    phases = sorted(set([0,1,2,3,4,p-2,p-1,p,2*p,4*p,8*p] + [j*p//32 for j in range(33)]))
    pr, records = br.run_cpu(seed, [t0 + i for i in phases], target)
    assert pr["status"] == "PASS", pr
    byclock = {s["state"]["step"]: s["state"] for s in records}
    output = []
    for i in range(m + 1):
        z, d, c = point(i)
        if i in phases:
            expected = state(i)
            val = br.compare(expected, byclock[t0 + i])
            assert val["status"] == "PASS", val
            pr, g = br.run_golly(seed, t0 + i, target, label="golly" + str(i))
            assert pr["status"] == "PASS", pr
            result = br.compare(expected, g)
            assert result["status"] == "PASS", result
            output.append([t0 + i, i, result["golly_sha256"]])
        assert cells[z] == c
        cells[z] = (c + 1) % len(w)
    with (target / "matched.csv").open("w") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(["moves", "offset", "state_sha256"])
        writer.writerows(output)
    print(
        w,
        len(output),
        "matched states at fixed coordinates through",
        m,
        "moves after full onset",
        flush=True,
    )


if __name__ == "__main__":
    for w in sys.argv[3:]:
        run(w, Path(sys.argv[1]), Path(sys.argv[2]))
