"""Optional independent checks on the four- and five-letter transplants only."""

from pathlib import Path
import os, sys, csv, hashlib, json

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
import bridge as br
from proof import Square, T, W, delta
from seedproof import START, SPAN, supports, seed

assert (
    hashlib.sha256(Path(br.BGOLLY).read_bytes()).hexdigest()
    == "c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9"
)


def run(sq, word, chip):
    id = word + "-" + str(len(chip))
    state = seed(word, chip)
    assert state == json.loads(
        (Path(__file__).parent / "seeds" / (id + ".json")).read_text()
    )
    folder = Path(sys.argv[1]) / id
    folder.mkdir(parents=True)
    peak = next(i for i, r in enumerate(sq.path) if r[3] == 4)
    phases = sorted(
        {
            0,
            1,
            2,
            3,
            4,
            8,
            16,
            32,
            64,
            128,
            256,
            512,
            1024,
            1398,
            1399,
            1400,
            2827,
            2828,
            2829,
            4096,
            SPAN - 1,
            SPAN,
            peak - 1,
            peak,
            peak + 1,
        }
    )
    status, series = br.run_cpu(state, phases, folder)
    assert status["status"] == "PASS", status
    cpu = {v["state"]["step"]: v["state"] for v in series}
    tape = chip.copy()
    x, y, d = START
    with (folder / "matched.csv").open("w") as f:
        out = csv.writer(f, lineterminator="\n")
        out.writerow(["seed", "t", "x", "y", "heading", "read", "state_sha256"])
        for t in range(SPAN + 1):
            path = sq.query(T + t)
            v = tape.get((x, y), 0)
            assert (x, y, d) == (path["x"], path["y"], path["d"])
            assert word[v] == W[path["read"]]
            if t in phases:
                expected = br.normalise(
                    dict(
                        format=br.FORMAT,
                        rule=word,
                        step=t,
                        head=[x, y, d, 1],
                        cells=[[i, j, c] for (i, j), c in tape.items() if c],
                    )
                )
                assert br.compare(expected, cpu[t])["status"] == "PASS"
                p, obs = br.run_golly(
                    state, t, folder, label="g" + str(t), golly_version="5.0"
                )
                assert p["status"] == "PASS", p
                assert br.compare(expected, obs)["status"] == "PASS"
                out.writerow([id, t, x, y, d, v, br.digest(obs)])
            tape[x, y] = (v + 1) % len(word)
            d = (d + (-1 if word[v] == "L" else 1)) % 4
            x += delta[d][0]
            y += delta[d][1]
    print(
        id,
        len(phases),
        "three-way full state matches on physical finite seed",
        flush=True,
    )


s = Square()
minimal, _ = supports(s)
for k in ["LRLL", "LRLLL"]:
    for chip in [s.seed, minimal]:
        run(s, k, chip)
