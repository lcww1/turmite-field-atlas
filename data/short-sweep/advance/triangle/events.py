"""Find the 18 edge records, then name any requested physical samples."""

from pathlib import Path
import csv, sys
from itertools import groupby
from propose import first, span, trace, point, preamble, section, join

repeats = ("vert", "down", "back")
stages = ("low", "high", "low")
kind = ("north", "south", "east")


def transform(part, n, i):
    if part == "vert":
        return 6 * n, -6 * n + 12 * i
    if part == "down":
        return 6 * n - 2 * i, 6 * n - 6 * i
    if part == "back":
        return 4 * n + 2 * i, -6 * i
    if part == "inner":
        return 4 * n, 0
    if part == "low":
        return 6 * n, -6 * n
    if part == "high":
        return 6 * n, 6 * n
    raise ValueError(part)


def clock(n):
    return first + 19104 * n + 240 * n * n


def block(t):
    n = 0
    r = 1
    while clock(r) <= t:
        r *= 2
    while r > n + 1:
        m = (n + r) // 2
        if clock(m) <= t:
            n = m
        else:
            r = m
    assert n >= 4 and clock(n) <= t < clock(n + 1)
    return n


def generate(root, clocks):
    log = [(x, y, d, seen, u) for t, x, y, d, seen, u, _ in trace() if t >= first]
    starts = [next(i for i, z in enumerate(log) if z[0] == x) for x in range(238, 245)]
    ends = {span}
    records = []
    for row, (a, b) in enumerate(zip(starts, starts[1:])):
        for _, g in groupby(range(a, b), lambda j: section(log[j], row)):
            # Midpoints.lean already names every 650th departure in a
            # section. A user can ask for exactly one of these clocks.
            ends.update(list(g)[::650])
        h = next(i for i in range(a, b) if log[i][1] == 212 + row)
        l = next(i for i in range(a, b) if log[i][1] == -240 - row)
        for st, begin, end in [(0, a, h), (1, h, l), (2, l, b)]:
            pieces = []
            for part, grp in groupby(range(begin, end), lambda j: section(log[j], row)):
                g = list(grp)
                for offset in range(g[0], g[-1] + 1, 600):
                    stop = min(g[-1] + 1, offset + 600)
                    pieces.append((part, offset, stop))
            assert pieces[0][0] == stages[st] and pieces[-1][0] == stages[(st + 1) % 3]
            records.append((row, st, pieces))

    def walls(mark):
        row, st = divmod(mark, 3)
        return 238 + row, -239 - row - (st == 2), 211 + row + (st > 0)

    jc = kc = 0
    shifts = {}
    for mark, (row, st, pieces) in enumerate(records):
        for part, a, b in pieces:
            shifts[a] = (jc, kc)
            if part in repeats:
                jc += b - a
                kc += log[b][3] - log[a][3]
    shifts[span] = (jc, kc)
    assert (jc, kc) == (480, 72)
    allpoints = set(shifts)
    queries = []
    for t in clocks:
        n = block(t)
        for mark, (row, st, pieces) in enumerate(records):
            if t >= clock(n) + pieces[-1][-1] + shifts[pieces[-1][-1]][0] * n:
                continue
            for part, a, b in pieces:
                j, k = shifts[a]
                time = clock(n) + a + j * n
                if t >= time + (b - a) * (n + 1 if part in repeats else 1):
                    continue
                i, q = divmod(t - time, b - a)
                assert 0 <= i <= (n if part in repeats else 0)
                x, y, d, seen, count = log[a + q]
                allpoints.add(a + q)
                dx, dy = transform(part, n, i)
                x += dx
                y += dy
                r, l, u = walls(mark)
                r += 6 * n
                l -= 6 * n
                u += 6 * n
                assert -43 <= x <= r and l <= y <= u
                v = log[b][3] - log[a][3]
                area = seen + 2991 * n + 36 * n * n + k * n + i * v + (count == 0)
                queries.append(
                    (
                        t,
                        area,
                        x,
                        y,
                        d,
                        -43,
                        r,
                        l,
                        u,
                        n,
                        mark,
                        a,
                        i,
                        q,
                        seen - log[a][3] + (count == 0),
                    )
                )
                break
            break
    assert len(queries) == len(clocks)
    if root is None:
        return queries
    with (root / "events.csv").open("w", newline="") as out:
        w = csv.writer(out, lineterminator="\n")
        w.writerow(
            "marker column starts_at extra_start ends_at extra_end next_record start_departed extra_departed base_right base_bottom base_top".split()
        )
        for m, (row, st, pieces) in enumerate(records):
            a, b = pieces[0][1], pieces[-1][2]
            w.writerow(
                [
                    m,
                    row,
                    a,
                    shifts[a][0],
                    b,
                    shifts[b][0],
                    kind[st],
                    log[a][3],
                    shifts[a][1],
                    *walls(m),
                ]
            )
    with (root / "queries.csv").open("w", newline="") as out:
        w = csv.writer(out, lineterminator="\n")
        w.writerow(
            "move area x y heading west east south north block marker piece copy offset partial_area".split()
        )
        w.writerows(queries)
    with (root / "Samples.lean").open("w") as out:
        out.write(preamble(["Markers", "Results"]))
        for t, x, y, d, v, z, field in trace():
            if t - first in allpoints - ends:
                out.write(f"def b{t - first} : Point := {point(x, y, d, v, field)}\n")
        for m in range(19):
            r, l, u = walls(m)
            out.write(f"def wall{m} : Walls := ⟨{r},{l},{u}⟩\n")
        out.write("""theorem initialMark : Marker wall0 seam0 .low b0 0 0 0 0 where
  sight := by
    intro n
    have g:=entrance evidence.toCertificate n
    simp only [tick,total,Nat.zero_mul,Nat.add_zero]
    exact ⟨⟨g.1.1,recut seamCheck0 g.1.2⟩,g.2⟩
  box := by
    intro n large
    simp only [tick,Nat.zero_mul,Nat.add_zero]
    exact sizesAtJoins n large
end StripMotion.Triangle
""")
    for row in range(6):
        file = f"Edges{row}"
        with (root / (file + ".lean")).open("w") as out:
            out.write(preamble(["Samples" if row == 0 else f"Edges{row - 1}"]))
            for m, (r, st, pieces) in enumerate(records):
                if r != row:
                    continue
                start, end = pieces[0][1], pieces[-1][2]
                f, j = shifts[start]
                g, k = shifts[end]
                prev = "initialMark" if m == 0 else f"next{m - 1}"
                if m > 0 and not st:
                    prev = f"({prev}.change seamCheck{row})"
                out.write(f"""theorem mark{m} : Marker wall{m} seam{row} .{stages[st]} b{start} {start} {f} {log[start][3] - 66721} {j} := {prev}
""")
                paths = []
                for part, a, b in pieces:
                    length = b - a
                    gain = log[b][3] - log[a][3]
                    out.write(f"""theorem crossing{a} : Crossing wall{m} seam{row} .{part} b{a} b{b} {length} {gain} :=
  Crossing.check wall{m} seam{row} .{part} b{a} b{b} {length} {gain}
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
""")
                    if a == start:
                        entry = f"mark{m}.sight"
                    else:
                        entry = f"(mark{m}.sight.next {join(paths, 'Sweep.join')})"
                    jj, kk = shifts[a]
                    out.write(f"""theorem enter{a} : Station seam{row} Part.{part}.fromCorner b{a} {a} {jj} {log[a][3] - 66721} {kk} := {entry}
""")
                    paths.append(f"crossing{a}.sweep")
                q = stages[(st + 1) % 3]
                x, y = log[end][:2]
                out.write(f"""theorem sweep{m} : Sweep wall{m} seam{row} .{stages[st]} b{start} b{end}
    {end - start} {g - f} {log[end][3] - log[start][3]} {k - j} .{q} := {join(paths, "Sweep.join")}
theorem next{m} : Marker wall{m + 1} seam{row} .{q} b{end} {end} {g} {log[end][3] - 66721} {k} :=
  mark{m}.after sweep{m} (by decide) ({x}) ({y}) (by decide +kernel) (by
    intro n
    simp only [wall{m},wall{m + 1},add,Part.delta]
    omega)
theorem range{m} (n i : Nat) (big : 4≤n)
    (lo : tick n {start} {f}≤i) (hi : i<tick n {end} {g}) :
    wall{m}.exactAt n i := mark{m}.boxInterval sweep{m} big lo hi
""")
            out.write("end StripMotion.Triangle\n")
    with (root / "Snapshots.lean").open("w") as out:
        out.write(preamble(["Edges5"]))
        for index, (t, area, x, y, d, l, r, b, u, n, m, a, i, q, partial) in enumerate(
            queries
        ):
            out.write(f"""theorem sample{index} : Query {t} {area} ({x}) ({y}) {d} ({l}) ({r}) ({b}) ({u}) where
  read := (enter{a} {n}).find (i:={i}) (j:={q}) (e:={partial}) crossing{a}
    (by decide) (by decide) b{a + q} (by decide +kernel) (by decide +kernel)
  box := range{m} {n} {t} (by decide) (by decide) (by decide)
""")
        out.write("end StripMotion.Triangle\n")
        for i in range(len(queries)):
            out.write(f"#print axioms StripMotion.Triangle.sample{i}\n")

    with (root / "RecordLaw.lean").open("w") as f:
        f.write(preamble(["Edges5"]))
        f.write("/-- The 18 intervals of constant inclusive bounding box. -/\n")
        f.write("def rectangle (n time : Nat) : Walls :=\n")
        for m, (row, st, pieces) in enumerate(records[:-1]):
            b = pieces[-1][2]
            f.write(f"  if time < tick n {b} {shifts[b][0]} then wall{m} else\n")
        f.write("""  wall17

theorem rectangleLaw (n time : Nat) (large : 4≤n)
    (lo : clock n ≤ time) (hi : time < clock (n+1)) :
    (rectangle n time).exactAt n time := by
  have a0 : tick n 0 0 ≤ time := by simpa [tick] using lo
  have stop : time < tick n 19344 480 := by rw [nextTime] at hi;exact hi
  unfold rectangle
""")
        for i in range(17):
            b = records[i][2][-1][2]
            f.write(f"  by_cases b{i} : time<tick n {b} {shifts[b][0]}\n")
            f.write(
                f"  · rw [ite_eq_left b{i}]\n    exact range{i} n time large a{i} b{i}\n"
            )
            f.write(f"  rw [ite_eq_right b{i}]\n  have a{i + 1}:=Nat.le_of_not_gt b{i}\n")
        f.write("""  exact range17 n time large a17 stop
end StripMotion.Triangle
#print axioms StripMotion.Triangle.rectangleLaw
""")


if __name__ == "__main__":
    root = Path(sys.argv[1])
    clocks = sorted(
        set(
            [
                2171909376,
                *range(2200000000, 4000000001, 100000000),
                10**9,
                10**10,
                10**11,
                10**12,
                10**13,
                10**18,
                10**50,
                10**100,
            ]
        )
    )
    clocks = sorted(set(clocks) | set(map(int, sys.argv[2:])))
    generate(root, clocks)
