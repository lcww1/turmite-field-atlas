"""Compare the 59 admissible eight-letter seeds with the Golly and pinned CPU bridge."""

from pathlib import Path
import os, sys, json, csv, gzip

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br

base = Path(__file__).resolve().parent
word = "LLRLRRLR"


def run(root):
    csv.field_size_limit(1000000)
    root.mkdir()
    with gzip.open(base / "orders.csv.gz", "rt") as f:
        turns = [q["turns"] for q in csv.DictReader(f)]
    seeds = json.loads(gzip.decompress((base / "seeds.json.gz").read_bytes()))[word]
    assert len(seeds) == 59
    with (root / "results.csv").open("w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["route", "word", "phase", "period", "marks", "clock", "hash"])
        for idx, (phase, d, listseed) in seeds.items():
            folder = root / idx
            folder.mkdir()
            t = turns[int(idx) - 1]
            t = t[phase:] + t[:phase]
            p = len(t)
            s = br.normalise(
                dict(
                    format=br.FORMAT,
                    rule=word,
                    head=[0, 0, d, 1],
                    step=0,
                    cells=listseed,
                )
            )
            picks = [1, p - 1, p, p + 1, p * 2, p * 4]
            status, rs = br.run_cpu(s, picks, folder)
            assert status["status"] == "PASS", status
            states = {v["state"]["step"]: v["state"] for v in rs}
            grid = {(x, y): k for x, y, k in listseed}
            x = y = 0
            for i in range(1, max(picks) + 1):
                z = x, y
                c = grid.get(z, 0)
                assert word[c] == t[(i - 1) % p]
                d = (d + (1 if word[c] == "R" else -1)) % 4
                grid[z] = (c + 1) % len(word)
                x += (0, 1, 0, -1)[d]
                y += (1, 0, -1, 0)[d]
                if i not in picks:
                    continue
                exp = br.normalise(
                    dict(
                        format=br.FORMAT,
                        rule=word,
                        head=[x, y, d, 1],
                        step=i,
                        cells=[[a, b, v] for (a, b), v in grid.items() if v],
                    )
                )
                assert br.compare(exp, states[i])["status"] == "PASS"
                result, w = br.run_golly(s, i, folder, label="t" + str(i))
                assert result["status"] == "PASS", result
                check = br.compare(exp, w)
                assert check["status"] == "PASS"
                out.writerow(
                    [idx, word, phase, p, len(listseed), i, check["golly_sha256"]]
                )
            print(idx, p, flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise ValueError("assertions required")
    run(Path(sys.argv[1]).resolve())
