"""Seed generation and optional comparisons to unmodified independent engines."""

import csv, hashlib, json, os, sys
from pathlib import Path
from certify import cyclic, load
from stretch import Stretch, digest, dump

if not __debug__:
    raise RuntimeError("assertions required")


def examples(n16, east):
    for w in ["LRLL", "LRLLL"]:
        for a, b in ((0, 0), (1, 0), (7, 0), (2, 3)):
            yield Stretch(n16, w, a, b)
    for a, b in ((0, 0), (1, 0), (7, 0), (2, 3)):
        yield Stretch(east, "LLRLLL", a, b)


def checks(s):
    peak = next(i for i, row in enumerate(s.lift(0)) if row[3] == s.m.f)
    targets = sorted(
        {
            0,
            1,
            2,
            3,
            peak - 1,
            peak,
            peak + 1,
            s.D - 1,
            s.D,
            s.D + 1,
            s.start(2),
            s.start(3),
            s.start(4),
        }
    )
    pts, states = s.stepwise(4, targets)
    assert sorted(states) == targets
    return targets, pts, states


def read(path):
    with path.open() as f:
        return list(csv.reader(f))[1:]


def verify(n16, east, root):
    history = []
    records = []
    for s in examples(n16, east):
        targets, pts, states = checks(s)
        assert s.seed == json.loads((root / (s.label + ".json")).read_text())
        history.extend([list(map(str, row)) for row in pts])
        for t in targets:
            records.append([s.label, str(t), digest(states[t])])
    assert history == read(root / "history.csv")
    assert records == read(root / "states.csv")
    print(
        "Reconstructed",
        len(history),
        "seed boundaries and",
        len(records),
        "stored external state checks.",
    )


def generate(n16, east, root, case):
    sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
    import bridge as br

    assert (
        hashlib.sha256(Path(br.BGOLLY).read_bytes()).hexdigest()
        == "c63c713f83ad3a605ac09d1ae826f448fb6460ae584f568c05b89438db3551b9"
    )
    root.mkdir(parents=True, exist_ok=True)
    with (root / "states.csv").open("w") as f, (root / "history.csv").open("w") as g:
        observed = csv.writer(f, lineterminator="\n")
        obs = csv.writer(g, lineterminator="\n")
        observed.writerow(["seed", "elapsed", "sha256"])
        obs.writerow(
            "target horizontal vertical blocks elapsed visited width height marks N2 N3 N5 N7".split()
        )
        for s in examples(n16, east):
            times, pts, states = checks(s)
            directory = case / s.label
            directory.mkdir(parents=True)
            (root / (s.label + ".json")).write_text(dump(s.seed))
            info, cpu = br.run_cpu(s.seed, times, directory)
            assert info["status"] == "PASS", info
            for record, t in zip(cpu, times, strict=True):
                pro, actual = br.run_golly(
                    s.seed, t, directory, label="state" + str(t), golly_version="5.0"
                )
                assert pro["status"] == "PASS", pro
                assert br.compare(states[t], actual)["status"] == "PASS"
                assert br.compare(states[t], record["state"])["status"] == "PASS"
                assert digest(states[t]) == br.digest(actual)
                observed.writerow((s.label, t, br.digest(actual)))
            obs.writerows(pts)
            print(s.label, len(times), "three-way checks up to", times[-1], flush=True)
    verify(n16, east, root)


if __name__ == "__main__":
    m = load(cyclic(16, 2), sys.argv[1], 4)
    assert m.verify((-1, -6, -1, 19))
    v = load(cyclic(16, 3), sys.argv[2], 8)
    assert v.verify((-1, 1, -2, 0))
    generate(m, v, Path(sys.argv[3]), Path(sys.argv[4]))
