"""Verify a refutation from local clauses by reverse unit propagation. No SAT solver needed.
The optional trim mode reads text LRAT, keeps just the dependencies of the contradiction,
and drops deletion hints. Deletions are never needed to validate a RUP inference.
"""

import gzip, sys, hashlib
from pathlib import Path
from right import build, emit

HERE = Path(__file__).resolve().parents[1] / "proofs"


def need(v, *info):
    if not v:
        raise ValueError(info)


def trim(n):
    cnf = Path(f"work/sat2/t{n}_2_1_0_-3.cnf")
    emit(cnf.with_suffix(".again"), n, 2, 1, 0, -3)
    need(cnf.read_bytes() == cnf.with_suffix(".again").read_bytes())
    lines = cnf.with_suffix(".lrat").read_bytes().splitlines()
    target = {int(lines[-1].split()[0])}
    used = []
    for s in reversed(lines):
        num, sep, rest = s.partition(b" ")
        i = int(num)
        if rest.startswith(b"d ") or i not in target:
            continue
        data = list(map(int, rest.split()))
        refs = data[data.index(0) + 1 : -1]
        need(refs and min(refs) > 0 and max(refs) < i)
        target.remove(i)
        target.update(refs)
        used.append(s)
    need(max(target) <= int(cnf.open().readline().split()[-1]))
    with (HERE / f"{n}.rup.gz").open("wb") as f:
        with gzip.GzipFile(fileobj=f, mode="wb", mtime=0) as g:
            g.write(b"\n".join(reversed(used)) + b"\n")
    print("trim", n, len(target), len(used))


def check(n):
    size, clauses = build(n, 2, 1, 0, -3)
    table = {i: q for i, q in enumerate(clauses, 1)}
    need(all(q and all(1 <= abs(v) <= size for v in q) for q in clauses))
    count = 0
    last = len(clauses)
    # values contains signed literals already forced true.
    final = None
    with gzip.open(HERE / f"{n}.rup.gz", "rt") as f:
        for line in f:
            parts = list(map(int, line.split()))
            k = parts[0]
            sep = parts.index(0)
            added = parts[1:sep]
            refs = parts[sep + 1 : -1]
            need(
                k > last
                and refs
                and parts[-1] == 0
                and all(0 < abs(v) <= size for v in added),
                k,
            )
            values = {-v for v in added}
            need(all(v not in values for v in added), k, "tautology")
            for j, i in enumerate(refs):
                clause = table[i]
                free = 0
                for v in clause:
                    if -v in values:
                        continue
                    need(v not in values and free in (0, v), k, i, "not unit")
                    free = v
                if free:
                    values.add(free)
                else:
                    need(j == len(refs) - 1, k, i, "unused hints")
                    break
            else:
                raise ValueError((k, "no contradiction"))
            table[k] = added
            last = k
            count += 1
            final = added
    need(final == [], "no empty clause")
    print(
        "Checked",
        n,
        "variables",
        size,
        "initial clauses",
        len(clauses),
        "verified inferences",
        count,
        "last clause empty",
        flush=True,
    )


if __name__ == "__main__":
    for n in [15, 17]:
        if "--trim" in sys.argv:
            trim(n)
        check(n)
