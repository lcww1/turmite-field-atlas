"""Check extended continuation from the saved opening and comparisons at identical homes."""

from race29 import *


def test():
    src = Path("work/preview") if "--live" in sys.argv else P
    dst = src / "longer"
    earlier = {ident(w): numeric(w) for w in read(src / "windows.csv")}
    expected = {ident(r) for r in read(src / "race.csv") if r["complete"] == "0"}
    prior = {}
    for filename in ["frozen.bin", "changed.bin"]:
        for meta, d in frozen(src / filename):
            ix = ident(meta)
            if ix in expected:
                prior[ix, meta["stage"]] = (meta, d)
    seen = set()
    solo = []
    for job in tasks(dst):
        r, w, frames, _ = job
        k = ident(r)
        need(k in expected and k not in seen)
        seen.add(k)
        orig = earlier[k]
        need(
            all(
                w[s] == orig[s]
                for s in ["home", "after_open", "x", "y", "rotation", "opening_rank"]
            )
        )
        for stage in "OSC":
            if (k, stage) in prior:
                need(prior[k, stage] == frames[stage])
        need(
            w["through"] >= orig["through"]
            and w["through"] <= min(w["home"] + 10**10, sim.T1)
        )
        if w["split"]:
            need(orig["through"] < w["split"] <= w["through"])
            s, d = frames["S"]
            buf = fetch((s["clock"], d, [w["split"]]))[w["split"]]
            t, f = unpack(buf)
            need(t == w["split_home"] and t + len(home(f)) == w["split"])
            solo.append(buf[8:])
    if "--live" not in sys.argv:
        need(seen == {k for k in expected if earlier[k]["home"] + 10**9 < sim.T1})
    need((dst / "solo.bin").read_bytes() == b"".join(solo))
    report(dst)


if __name__ == "__main__":
    test()
