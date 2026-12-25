"""Recompute every waiting trace and every first change. Read only saved data."""

from review import *
from concurrent.futures import ThreadPoolExecutor
import ports

Path("work/ports-cache").mkdir(exist_ok=True, parents=True)
for n in ["21", "22", "23", "24", "old", "new"]:
    if n == "old":
        folder, counts = Path("report/reference"), predict.exposure(25)
    elif n == "new":
        folder, counts = P, predict.exposure(26)
    else:
        folder, counts = history27.folder(int(n)), history27.traffic(int(n))
    meta = {q["trial"]: q for q in holdout.load(n)}
    with contextlib.redirect_stdout(io.StringIO()):
        waits.run(folder, n + "-", True)
    with ThreadPoolExecutor(max_workers=2) as pool:
        records = list(
            pool.map(
                ports.measure,
                [
                    (r, meta[r[0]], counts)
                    for r in waits.catalog(folder)
                    if not meta[r[0]]["start_mask"]
                ],
            )
        )
    check(records, read(P / (n + "-ports.csv")))
    print(n, "verified", len(meta), "post-switch histories")
