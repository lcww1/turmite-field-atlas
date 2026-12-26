"""Recheck full block continuity and the ordered outer log from the second implementation."""

from home_index import *
from walk21 import ORIGIN


def check_all():
    segments, _ = dataset()
    seen = 0
    rows = []
    watched = []
    ranks = []
    time_rows = []
    bytime = {
        int(r["t"]): r for r in read("work/run/walk.focus") if int(r["departure"])
    }
    with open("work/run/walk.outer") as f:
        need(next(f).strip() == "t,x,y,h,colour,previous,home", "header")
        for r, u in segments:
            folder = DIR / str(u["t"])
            need((folder / "check").exists(), "no matching replay", u["t"])
            need(r["t"] + 10**10 == u["t"] and u["homes"] > r["homes"], "interval")
            time_rows.extend(read(folder / "returns"))
            count = 0
            with open(folder / "events") as src:
                for line in src:
                    record, rank = line.strip().rsplit(",", 1)
                    need(
                        record == next(f).strip(),
                        "different outer record",
                        u["t"],
                        count,
                    )
                    t = int(record.split(",", 1)[0])
                    count += 1
                    home = int(record.rsplit(",", 1)[1])
                    if not ranks or ranks[-1]["home"] != home:
                        ranks.append(dict(home=home, rank=int(rank)))
                    need(int(rank) == ranks[-1]["rank"], "within-trip index", t)
                    if t in bytime:
                        v = bytime[t]
                        watched.append(dict(**v, number_of_home_departures=int(rank)))
            seen += count
            rows.append(
                dict(
                    start=r["t"],
                    end=u["t"],
                    home_departures=u["homes"] - r["homes"],
                    outer_departures=count,
                    checked_sites=u["visited"],
                    ledger_match=1,
                    pose_match=1,
                    home_match=1,
                )
            )
        if segments[-1][1]["t"] == 45000000000000:
            need(f.readline() == "", "extra rows")
            need(len(watched) == len(bytime), "watch total")
    save("blocks.csv", rows)
    save("returns.csv", time_rows)
    # The initial trip began at 44000000000000. Departure index 1 has residue 0.
    for r in ranks:
        need((r["home"] - ORIGIN) % 8 == 4 * ((r["rank"] - 1) % 2), "home bit", r)
    print(len(ranks), "distinct outer home clocks")
    save("outer-ranks.csv", ranks)
    if watched:
        save("numbered-focus.csv", watched)
    print(
        "Matched",
        len(rows),
        "blocks and",
        seen,
        "outer events and",
        sum(v["home_departures"] for v in rows),
        "home departures",
    )


if __name__ == "__main__":
    check_all()
