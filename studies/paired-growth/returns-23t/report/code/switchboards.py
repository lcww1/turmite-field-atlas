"""Reproduce switch, counterfactual and candidate evidence from the physical frames."""

from guards import *
import sys

W = Path("report/witness")
sys.path.insert(0, str(W))
import splice, centre_controls, local_replay


def check():
    candidates = dict(splice.boards("candidate"))
    current = dict(splice.boards("guard-clocks"))
    release = dict(splice.boards("release"))
    saved = {**current, **release, **candidates}
    actual = {h: bytes(f) for h, j, f in frames() if h in saved}
    # The successful opening itself occurred on a 12-step trip inside the
    # band. windows.py checked its field by physical replay across that gap.
    for h, d in splice.boards("inner"):
        if h in actual:
            need(actual[h] == d, "inner board")
        actual[h] = d
    for m in (candidates, current, release):
        need(all(actual[h] == d for h, d in m.items()), "snapshot provenance")
    local_replay.check()
    import return_marker

    t, f = return_marker.prior()
    for _ in range(7):
        t += len(tape(H, f))
    need(t == return_marker.T and f == saved[t], "lead-in")
    return_marker.run()
    import relay, centre_hit

    save("centre-comparison.csv", centre_hit.run())

    save("relay.csv", relay.run())
    save("second-control.csv", centre_controls.second_case())
    records = list(splice.rows())
    save("switch-graphs.csv", [q for q, e in records])
    edges = sorted(
        [r for _, events in records for r in events], key=lambda r: r["clock"]
    )
    cols = list(dict.fromkeys(k for r in edges for k in r))
    csvout("route-edits.csv", edges, ",".join(cols))
    rows = [q for q in edges if q["action"] == "join"]
    save("route-openings.csv", rows)
    expected = sorted(
        (int(r["clock"]), ast.literal_eval(r["target"]), int(r["opened"]))
        for r in read(P / "all-windows.csv")
    )
    observed = sorted(
        (r["clock"], r["target"], int(r["action"] == "join"))
        for r in edges
        if r["target"] in (CENTRE, KEY) and r["clock"] >= T0
    )
    need(expected == observed, "target windows", sorted(set(expected) ^ set(observed)))
    save("centre-controls.csv", centre_controls.run())
    need(
        [r["best"] for r in rows if r["target"] == KEY and r["clock"] < T0]
        == [20, 19, 17, 18],
        "old",
    )
    only = [r for r in rows if r["home"] == centre_controls.T and r["target"] == CENTRE]
    need(
        len(only) == 1
        and (only[0]["minimum"], only[0]["best"], only[0]["ways"]) == (2, 7, 1),
        "centre",
    )
    need(
        all(r["best"] == 0 if r["survives"] else r["best"] >= 1 for r in rows),
        "retention",
    )
    for r in read(P / "switches.csv"):
        t = int(r["home"])
        d = current[t].copy()
        p = ast.literal_eval(r["pose"])
        target = opposite(p)
        path = tape(H, d)
        need(
            t + len(path) == int(r["next_home"])
            and path[int(r["clock"]) - t] == (p, int(r["read"])),
            "switch",
        )
        need((target in orbit(H, d)) == bool(int(r["at_next_home"])), "retention")
        if t + len(path) <= T1:
            expected = orbit(H, d)
            nxt = tape(H, d)
            need([p for p, c in nxt] == expected, "next trip")
    print("Verified", len(saved), "physical frames,", len(rows), "opening comparisons")


if __name__ == "__main__":
    check()
