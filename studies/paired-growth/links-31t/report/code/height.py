"""Actual seventh trips and separate counterfactual tests of y=3 landings."""

from guards import *

WIT = Path("report/witness")


def probe(d):
    f = d.copy()
    z = (1, 3, 0)
    trace = []
    while z[1] >= 3:
        i = ix(z)
        c = f[i]
        trace.append((z, c))
        f[i] = (c + 1) % 10
        z = advance(z, c)
        need(len(trace) <= SIZE * 2, "no exit")
    need(z[1:] == (2, 2), "landing")
    return trace, z[0]


def entries(q):
    return [p[0] for p, c in q if p[1:] == (3, 0)]


def check(live=False):
    records = []
    expected = T0
    for path in sorted(Path("work/localdigits").glob("*/ok")):
        v = list(map(int, path.read_text().split()))
        if v[0] != expected:
            break
        expected = v[5]
        data = path.with_name("post-six.bin").read_bytes()
        cursor = 0
        for r in csv.reader(path.with_name("three").open()):
            sixth, rank, after, offset = map(int, r)
            need(offset == cursor, "offset")
            cursor += SIZE
            d = bytearray(data[offset:cursor])
            need(len(d) == SIZE and max(d) < 10, "post-six")
            t = after
            f = d.copy()
            for i in range(6):
                t, f = preceding(t, f)
                if not i:
                    need(t == sixth, "sixth")
            source = f.copy()
            lengths = []
            for j in range(6):
                q = tape(H, f)
                lengths.append(len(q))
                need(
                    entries(q) == [-1]
                    and [p[0] for p, c in q if p[1:] == (2, 2)] == [-2],
                    "first six",
                )
            need(f == d and sum(lengths) + t == after, "replay")
            trace, out = probe(d)
            seventh = tape(H, f)
            inlet = entries(seventh)
            need(after + len(seventh) <= T1, "partial")
            path = seventh
            t_next = after
            silent = []
            while not entries(path):
                silent.append(len(path))
                t_next += len(path)
                need(t_next < T1 and len(silent) < 1000000, "no further entry")
                path = tape(H, f)
            need(t_next + len(path) <= T1, "censored")
            gates = entries(path)
            exits = [p[0] for p, c in path if p[1:] == (2, 2)]
            if gates[0] == 1:
                offset = path.index(trace[0])
                need(
                    path[offset : offset + len(trace)] == trace and exits[0] == out,
                    "same strip",
                )
            records.append(
                dict(
                    first=t,
                    sixth=sixth,
                    rank=rank,
                    after=after,
                    lengths=" ".join(map(str, lengths)),
                    actual_seventh=len(seventh),
                    inlets=" ".join(map(str, inlet)),
                    next_home=t_next,
                    silent=" ".join(map(str, silent)),
                    next_inlets=" ".join(map(str, gates)),
                    next_landings=" ".join(map(str, exits)),
                    exit_if_shifted=out,
                    wanted=int(out == -4),
                    probe_digits="".join(str(c) for p, c in trace),
                )
            )
            if not live:
                (WIT / f"{t}.bin").write_bytes(source)
        need(cursor == len(data), "all fields")
    if not live:
        need(expected == T1, "end")
        refs = {
            int(r["sixth"]): r
            for r in read(P / "after-six.csv")
            if r["consecutive"] == "1"
            and r["side"] == "top"
            and r["line"] == "3"
            and r["inlet"] == "-1"
        }
        need(len(refs) == len(records), "completeness")
        for z in records:
            a = refs[z["sixth"]]
            need(
                z["rank"] == int(a["sixth_rank"]) and z["first"] == int(a["first"]),
                "rank",
            )
            need(
                z["next_home"] == int(a["next_contact"])
                and len(z["silent"].split()) == int(a["silent"])
                and z["next_inlets"].split()[0] == a["next_inlet"]
                and z["next_landings"].split()[-1] == a["exit"]
                and len(z["next_inlets"].split()) == int(a["entries"]),
                "following contact",
            )
            contact = z["inlets"].split()
            need(bool(contact) == (a["silent"] == "0"), "next")
            if contact:
                need(
                    (contact[0], len(contact)) == (a["next_inlet"], int(a["entries"])),
                    "inlets",
                )
        csvout(
            "height-three.csv",
            records,
            "first,sixth,rank,after,lengths,actual_seventh,inlets,next_home,silent,next_inlets,next_landings,exit_if_shifted,wanted,probe_digits",
        )
        (WIT / "height-three.csv").write_bytes((P / "height-three.csv").read_bytes())
    print(
        "Height three through",
        expected,
        "cases",
        len(records),
        "exits",
        Counter(q["exit_if_shifted"] for q in records),
    )


if __name__ == "__main__":
    check("--live" in sys.argv)
