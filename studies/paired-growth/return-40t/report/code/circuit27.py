"""Verify the registered radius predictions on newly observed home trips."""

from guards import *

sys.path.insert(0, "report/witness")
import chain, prospective

W = Path("report/witness")


def selected():
    prior = ORIGIN
    for a in sorted(Path("work/scan").glob("*.ok")):
        counts = list(map(int, a.read_text().strip().split(",")))
        need(counts[0] == prior)
        prior = counts[1]
        raw = a.with_suffix(".bin").read_bytes()
        rows = list(csv.reader(a.with_suffix(".csv").open()))
        need(len(raw) == SIZE * len(rows))
        for j, row in enumerate(rows):
            t, u, k = map(int, row)
            need(counts[0] <= t < u <= counts[1])
            yield t, u, k, bytearray(raw[j * SIZE : (j + 1) * SIZE])


def check(batch, live):
    # The ordered prospective pass runs first.
    predictions = prospective.replay(batch)
    e, s = chain.analyse(batch)
    for row, q in zip(e, predictions, strict=True):
        need(
            row["home"] == q["home"]
            and row["target"] == q["target"]
            and row["radius_before"] == q["original"]
            and row["radius_after"] == q["observed"]
            and row["joins"] == q["joins"]
            and (q["claim"] in ("hit", "next", "untouched")) == (not row["failed"])
        )
    chain.describe(e, s)
    for z in ("centre", "marker", "western"):
        r = [q for q in predictions if q["target"] == z]
        if r:
            print(
                z,
                Counter(q["claim"] for q in r),
                len(r),
                "minimum",
                min((q["observed"], q["home"]) for q in r),
                "last",
                r[-1]["observed"],
            )
    if not live:
        for name, rows, header in [
            ("prospective", predictions, "home,end,target,original,claim,cut,nearest,extra,observed,change,joins,offsets"),
            ("openings", e, "target,home,end,phase,moves,switches,before,after,radius_before,radius_after,change,joins,cuts,entry,read,physical,next_home,failed,last_cut,last_cut_radius,last_opening,outcome"),
            ("links", s, "target,home,clock,offset,site,read,event,site_radius,before,after,radius_before,radius_after,home_offset,duration"),
        ]:
            if rows:
                save(name + ".csv", rows)
            else:
                (P / (name + ".csv")).write_text(header + "\n")
        (W / "moments.bin").write_bytes(b"".join(d for t, u, k, d in batch))
        with (W / "moments.csv").open("w") as f:
            csv.writer(f, lineterminator="\n").writerows(
                (t, u, k) for t, u, k, d in batch
            )
    return predictions, e, s


if __name__ == "__main__":
    check(list(selected()), "--live" in sys.argv)
