"""Optional second solver. The RUP checker requires only standard Python."""

from right import build
from pysat.solvers import Solver

for n in (15, 17, 19):
    variables, clauses = build(n, 2, 1, 0, -3)
    with Solver(name="glucose42", bootstrap_with=clauses) as s:
        ok = s.solve()
        if ok != (n == 19):
            raise ValueError((n, ok))
        print(
            "Glucose 4.2",
            n,
            variables,
            len(clauses),
            "feasible" if ok else "impossible",
            flush=True,
        )
