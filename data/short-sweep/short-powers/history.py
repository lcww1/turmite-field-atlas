"""Reconcile retained hunt logs with the 166 immutable area samples and recent checkpoints."""
import csv
from hashlib import sha256
from pathlib import Path
import re
import sys

here = Path(__file__).resolve().parent
roots = ("LRL", "LRR", "LRLL", "LRRR")


def history(hunts):
    with (here.parent / "sources.csv").open() as f:
        sources = {row["record"]:row["sha256"] for row in csv.DictReader(f)}
    with (here.parent / "long-hunts.csv").open() as f:
        sample = list(csv.DictReader(f))
    data, events = [], []
    for w in roots:
        pairs = {}
        for file in ("frontier-replay.log", "hunt.log"):
            raw = (hunts / w / file).read_bytes()
            assert sha256(raw).hexdigest() == sources[w + "/" + file]
            log = raw.decode()
            for i, line in enumerate(log.splitlines(), 1):
                m = re.search(r"frontier step (\d+)\s+track (\d+)\s+bbox (\d+)x(\d+)", line)
                if not m:
                    continue
                clock, area, width, height = m.groups()
                value = (area, width, height)
                if clock in pairs:
                    assert pairs[clock][:3] == value
                pairs[clock] = (*value, file, i)
        for row in sample:
            if row["rule"] == w:
                t = row["moves"]
                assert pairs[t][0] == row["visited"]
                data.append((w, t, *pairs[t]))
        opened = re.findall(r"EVENT highway detected at (\d+) \(period (\d+)", log)
        closed = re.findall(r"EVENT highway broken at (\d+) \(period (\d+)", log)
        assert len(opened) == len(closed) > 0
        assert all(p == q and int(a)<int(b) for (a,p),(b,q) in zip(opened,closed))
        events.append((w, len(opened), len(closed), max(int(p) for _,p in opened),
                       max(int(b)-int(a) for (a,_),(b,_) in zip(opened,closed))))
        if w == "LRR":
            last = re.findall(r"heartbeat step ([\d.]+)e9.*census \[(\d+), (\d+), (\d+)\]  head \((-?\d+),(-?\d+)\)", log)[-8:]
            with (here / "reverse.csv").open() as f:
                lines = list(csv.reader(f))
            assert len(last) == len(lines) == 8
            for (reported,c0,c1,c2,x,y),(t,i,j,_,_,a,b,c) in zip(reversed(last),lines):
                assert f"{int(t)/10**9:.3f}" == reported
                assert (x,y,c0,c1,c2) == (i,j,a,b,c)
    assert len(data)==len(sample)==166
    return data,events


if __name__=="__main__":
    if not __debug__:
        raise RuntimeError("keep assertions enabled")
    for name, rows in zip(("samples","detector"),history(Path(sys.argv[1]))):
        with (here / (name+".csv")).open() as f:
            assert list(csv.reader(f))[1:]==[list(map(str,row)) for row in rows]
        print(name, len(rows), "rows matched")
