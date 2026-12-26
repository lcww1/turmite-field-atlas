"""Obtain the two end boards for a separate vector replay of each eight-pose call."""

from race29 import *


def main():
    dst = Path("work/preview") if "--live" in sys.argv else P
    out = []
    payload = bytearray()
    for ctrl in (False, True):
        prefix = "control-" if ctrl else ""
        selected = {
            ident(r): numeric(r)
            for r in read(dst / (prefix + "race.csv"))
            if r["used_eight"] == "1"
        }
        history = defaultdict(list)
        for q in read(dst / (prefix + "changes.csv")):
            if ident(q) in selected:
                history[ident(q)].append(numeric(q))
        for r, w, boards, old in tasks(dst, control=ctrl):
            k = ident(r)
            if k not in selected:
                continue
            info = selected[k]
            s, f = boards["S"]
            need(info["forecast"] == s["call"] and info["reset"] == s["clock"])
            out.append(
                dict(
                    source="control" if ctrl else "new",
                    group=k[0],
                    trial=k[1],
                    at="forecast",
                    home=s["clock"],
                    end=s["clock"] + len(home(bytearray(f))),
                    length=0,
                )
            )
            payload.extend(f)
            if not w["split"]:
                continue
            u = w["split"]
            buf = fetch((s["clock"], f, [u]))[u]
            t, d = unpack(buf)
            paths = rings(d, *poses(r))
            z = info["change_mask"] - 1
            last = len(paths[z])
            need(
                t == w["split_home"] and mask(paths) == (1 if info["solo"] == 1 else 2)
            )
            if not any(
                a["changed"] & (1 << z) and info["first_clock"] < a["end"] < u
                for a in history[k]
            ):
                need(last == 8)
            need(t + len(home(d)) == u)
            out.append(
                dict(
                    source="control" if ctrl else "new",
                    group=k[0],
                    trial=k[1],
                    at="solo",
                    home=t,
                    end=u,
                    length=last,
                )
            )
            payload.extend(buf[8:])
    if out:
        dump(dst, "triggers", out)
        path = dst / "triggers.bin"
        if "--check" in sys.argv:
            need(path.read_bytes() == payload)
        else:
            path.write_bytes(payload)
    print(len(out), "trigger boards")


if __name__ == "__main__":
    main()
