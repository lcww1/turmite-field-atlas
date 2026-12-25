"""Save compact, directly checkable cell predictions and continuations."""

from race29 import *
from ast import literal_eval


def make():
    folder = Path("work/preview") if "--live" in sys.argv else P
    frames = {
        ident(r): (r, d)
        for r, d in frozen(folder / "changed.bin")
        if r["group"] == "main"
    }
    for idx in [49, 45, 44, 72, 94]:
        z, d = frames["main", idx]
        (r,) = [
            q
            for q in read(folder / "site-cases.csv")
            if ident(q) == ("main", idx)
            and q["stage"] == "C"
            and q["cohort"] != "earlier"
        ]
        access = z["access"]
        need(r["reason"] == "open" and int(r["winner"]) in (1, -1))
        yield dict(
            case=idx,
            A=list(key(r)),
            home=z["clock"],
            first_visit=list(literal_eval(r["visit_guess"])),
            first_switch=list(literal_eval(r["switch_guess"])),
            route={
                action: [j % 132 - 55, j // 132 - 76]
                for action in ["visit", "switch"]
                for j in access["route_" + action][:1]
            },
            ports=[
                [j % 132 - 55, j // 132 - 76, h, t]
                for j, h, s, v, n, t, g in access["sites"]
            ],
            observed={
                a: [
                    *literal_eval(r[a + "_site"]),
                    int(r[a + "_clock"]),
                    int(r[a + "_read"]),
                ]
                for a in ["visit", "switch"]
            },
            close=int(r["close"]),
            mask=int(r["after_mask"]),
            cut=int(r["cut_after"] or 0),
            end=int(r["through"]),
            winner=int(r["winner"]),
            board=[
                "".join(str(v) for v in d[i : i + 132]) for i in range(0, len(d), 132)
            ],
        )


if __name__ == "__main__":
    folder = Path("work/preview") if "--live" in sys.argv else P
    rows = [r for r in read(folder / "site-cases.csv") if r["switch_clock"]]
    i, = [i for i,r in enumerate(rows)
          if ident(r) == ("main",87) and r["stage"] == "S" and r["cohort"] == "separated"]
    row = rows[i]
    d = (folder / "site-before.bin").read_bytes()[i*20064:(i+1)*20064]
    reunion = dict(case=87,A=list(key(row)),home=int(row["switch_home"]),
                   close=int(row["close"]),
                   board=["".join(str(v) for v in d[j:j+132]) for j in range(0,len(d),132)])
    special = Path("report/examples/reunion.json")
    payload = json.dumps(reunion,indent=2)+"\n"
    if "--check" in sys.argv:
        need(special.read_text() == payload)
    else:
        special.write_text(payload)
    path = Path("report/examples/cases.json")
    out = json.dumps(list(make()), indent=2) + "\n"
    if "--check" in sys.argv:
        need(path.read_text() == out)
    else:
        path.write_text(out)
