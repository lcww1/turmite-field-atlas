"""Write or check four small separation-to-solo examples."""

from race29 import frozen, ident, Path, read, json, need, sys, P, LOCK


def examples():
    for old, group, i in [
        (True, "extra", 174),
        (True, "extra", 177),
        (False, "main", 31),
        (False, "extra", 150),
    ]:
        src = (
            LOCK / "last"
            if old
            else Path("work/preview")
            if "--live" in sys.argv
            else P
        )

        def rows(name):
            return [r for r in read(src / (name + ".csv")) if ident(r) == (group, i)]

        (r,) = rows("race")
        (w,) = rows("windows")
        (t,) = [
            d
            for z, d in frozen(src / "frozen.bin")
            if z["stage"] == "S" and ident(z) == (group, i)
        ]
        trace = [
            [
                int(c[k])
                for k in (
                    "t",
                    "x",
                    "y",
                    "h",
                    "read",
                    "before",
                    "after",
                    "oldP",
                    "oldQ",
                    "P",
                    "Q",
                )
            ]
            for c in rows("first-trace")
        ]
        yield dict(
            label=("27" if old else "28") + "T " + group + " " + str(i),
            start=int(r["reset"]),
            A=[int(r[k]) for k in ("x", "y", "rotation")],
            forecast=int(r["forecast"]),
            first_trip=int(r["first"]),
            first_home=int(r["first_clock"]),
            changes=int(r["change_mask"]),
            cuts=trace,
            reunions=int(r["reunions"]),
            paired=int(r["paired"]),
            finish=int(w["split"]),
            trip=int(r["wait"]),
            solo=int(r["solo"]),
            grid=["".join(map(str, t[j : j + 132])) for j in range(0, len(t), 132)],
        )


if __name__ == "__main__":
    data = json.dumps(list(examples()), indent=2) + "\n"
    path = Path("report/examples/cases.json")
    if "--check" in sys.argv:
        need(path.read_text() == data)
    else:
        path.write_text(data)
