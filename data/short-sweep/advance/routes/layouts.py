"""Explicit exponentially many turn orders at every multiple of four from 872."""

from link import *
from generate import output
import argparse, csv


class Families(Full):
    def __init__(self):
        super().__init__()
        self.fronts = forward(self)

    @lru_cache(None)
    def finish(self, u, z, p):
        if u == 0:
            assert p == z == 0
            return []
        for i, v, w, dx, r, d in self.options(u, z):
            if self.count(v, w, p - len(r)):
                return [(i, u, z)] + self.finish(v, w, p - len(r))
        raise AssertionError("No suffix")

    @lru_cache(None)
    def at(self, r):
        assert 872 <= r <= 996 and r % 4 == 0
        k, t, z = max(
            (sum(u in (4, 16) for _, u, _, _ in path(self.fronts, t, z)) - 1, t, z)
            for _, t, z in leads(self, self.fronts, r)
            if self.count(76, z, r - t)
        )
        trace = path(self.fronts, t, z)
        i = next(j for j, (_, u, q, b) in enumerate(trace) if u == 4)
        j = max(j for j, (_, u, q, b) in enumerate(trace) if u == 16)
        assert trace[i][2] == 1 and j - i == 2 * k and trace[j][2] == 3 * k
        pre = [x[:3] for x in trace[:i]]
        mid = [x[:3] for x in trace[j:]]
        p = sum(len(self.edges[x][-1]) for x, _, _ in pre)
        c = sum(len(self.edges[x][-1]) for x, _, _ in mid)
        assert k >= 7 and z >= 2 and p + 3 + k * 32 + c == t
        a, b = self.finish(60, z, r - t), self.finish(76, z, r - t)
        return p, k, z, c, r - t, pre, mid, a, b

    def choices(self, period):
        q, s = divmod(period - 872, 128)
        if q < 0 or s % 4:
            raise ValueError("Choose a multiple of four from 872")
        k = self.at(872 + s)[1]
        return 2 ** (k - 1 + 4 * q)

    def explicit(self, t, index):
        assert 0 <= index < self.choices(t)
        q, r = divmod(t - 872, 128)
        p, k, z, c, m, pre, mid, a, b = self.at(872 + r)
        ids = [i for i, _, _ in pre]
        u = 4
        for j in range(k + q):
            if j + 1 == k + q:
                v = 16
            else:
                index, d = divmod(index, 2)
                v = 4 if d == 0 else 16
            ids.extend(
                {
                    (4, 4): (7, 56),
                    (4, 16): (5, 37),
                    (16, 4): (41, 56),
                    (16, 16): (39, 37),
                }[u, v]
            )
            u = v
        ids.extend(i for i, _, _ in mid)
        u = 60
        for j in range(3 * q):
            index, d = divmod(index, 2)
            v = 60 if d == 0 else 76
            ids.extend(
                {
                    (60, 60): (106, 108),
                    (60, 76): (106, 109),
                    (76, 60): (119, 121),
                    (76, 76): (119, 122),
                }[u, v]
            )
            u = v
        ids.extend(i for i, _, _ in (a if u == 60 else b))
        assert index == 0
        u, z, x = 1, 0, 0
        rows = [[(0, 2, 1), (0, 2, 1), (1, 2, 1)]]
        for target in ids:
            (match,) = [opt for opt in self.options(u, z) if opt[0] == target]
            _, u, z, shift, row, d = match
            rows.append([(a + x + tag * d, h, g) for a, h, g, tag in row])
            x += shift
        assert (u, z) == (0, 0) and sum(map(len, rows)) == t
        return rows


def emit(g, write=False):
    def series(items, kind):
        text = {"pref": "stopFixed", "mid": "stopMoving", "end": "done"}[kind]
        for i, u, z in reversed(items):
            edge = g.edges[i]
            d = z - edge[2]
            assert d >= 0 and (edge[5] or d == 0)
            if kind == "pref":
                text = f"(fixedStep r{i} {d} (by decide) {text})"
            elif kind == "mid":
                assert edge[5]
                text = f"(movingStep r{i} {d} {text})"
            else:
                text = f"(onePath (lift r{i} {d} (by decide) {text}))"
        return text

    out = [
        """import Power
/-! Thirty-two finite layouts, one for each multiple of four modulo 128. -/
namespace Diagonal.Choice.Detour.Network.Joined
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
"""
    ]
    data = []
    for r in range(872, 1000, 4):
        p, k, z, c, t, pre, mid, a, b = g.at(r)
        line = [r, p, k, z, c, t]
        line.extend(" ".join(str(i) for i, _, _ in trace) for trace in (pre, mid, a, b))
        data.append(line)
        out.append(f"""theorem layout{r} : Layout {r} :=
  ⟨{p},{k - 1},{z - 2},{c},{t},by decide,by decide,
    {series(pre, "pref")},
    {series(mid, "mid")},
    {series(a, "end")},
    {series(b, "end")}⟩
""")
    out.append(
        "theorem base_cases (i : Nat) (h : i<32) : Layout (872+4*i) := by\n  match i with"
    )
    for j in range(32):
        out.append(f"  | {j} => exact layout{872 + 4 * j}")
    out.append("""  | _+32 => omega
end Diagonal.Choice.Detour.Network.Joined
""")
    output("Layouts", "\n".join(out))
    if write:
        with (ROOT / "data/layouts.csv").open("w", newline="") as f:
            w = csv.writer(f, lineterminator="\n")
            w.writerow(
                "period prefix_cost outward_pairs gap bridge_cost tail_cost prefix_ids bridge_ids end60_ids end76_ids".split()
            )
            w.writerows(data)
    else:
        with (ROOT / "data/layouts.csv").open() as f:
            rows = list(csv.reader(f))
            assert [list(map(str, a)) for a in data] == rows[1:]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    args = parser.add_mutually_exclusive_group()
    args.add_argument("--emit", action="store_true")
    args.add_argument("--check", action="store_true")
    parser.add_argument("--period", type=int, default=872)
    parser.add_argument("--rank", type=int, default=0)
    parser.add_argument("--word", default=H[:12])
    parser.add_argument("--save", type=Path)
    a = parser.parse_args()
    g = Families()
    if a.emit or a.check:
        emit(g, a.emit)
    else:
        assert (a.word * 14).startswith(H)
        rows = g.explicit(a.period, a.rank)
        se = seed(a.word, rows)
        replay(se, 10)
        print(
            a.word,
            a.period,
            "rank",
            a.rank,
            "of",
            g.choices(a.period),
            "painted sites",
            len(se["cells"]),
        )
        if a.save:
            a.save.write_text(json.dumps(se, separators=(",", ":")) + "\n")
