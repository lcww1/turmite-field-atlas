"""Tie every y=2 prediction to a separately replayed physical departure."""

from walk21 import *


def check(live=False):
    rows = []
    expected = T0
    for path in sorted(Path("work/localdigits").glob("*/ok")):
        v = list(map(int, path.read_text().split()))
        if v[0] != expected:
            break
        expected = v[5]
        for row in csv.reader(path.with_name("hits").open()):
            t, i, start, d, length, maxx, first, count = map(int, row)
            need(
                d in (1, 3, 4) and maxx < 2 and (not count or first <= -2),
                "two rows",
                row,
            )
            rows.append(
                dict(
                    sixth=t,
                    rank=i,
                    seventh=start,
                    digit=d,
                    length=length,
                    peak_x_before_entry=maxx,
                    first_x=first if count else "",
                    entries=count,
                    complete=int(start + length <= T1),
                )
            )
    if not live:
        need(expected == T1, "end")
        windows = {
            int(r["sixth"]): r
            for r in read(P / "after-six.csv")
            if r["consecutive"] == "1"
            and r["side"] == "top"
            and r["line"] == "2"
            and r["inlet"] == "0"
        }
        need(len(windows) == len(rows), "all windows")
        for r in rows:
            s = windows[r["sixth"]]
            need(r["rank"] == int(s["sixth_rank"]), "ranking")
            if r["complete"]:
                need((s["silent"] == "0") == bool(r["entries"]), "contact", s, r)
                if r["entries"]:
                    need(
                        (r["seventh"], r["first_x"], r["entries"])
                        == tuple(
                            int(s[z]) for z in ("next_contact", "next_inlet", "entries")
                        ),
                        "comparison",
                    )
        save("seventh.csv", rows)
    print(
        "Through",
        expected,
        "cases",
        len(rows),
        "digits",
        Counter(r["digit"] for r in rows),
        "entries",
        Counter(r["first_x"] for r in rows),
        "incomplete",
        sum(1 - r["complete"] for r in rows),
    )


if __name__ == "__main__":
    check("--live" in sys.argv)
