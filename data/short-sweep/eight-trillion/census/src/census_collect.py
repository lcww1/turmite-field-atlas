"""Cross-check all stops and build the new, strictly separate 69-row data section."""

from crossing import DATA, read, save
from pathlib import Path
import subprocess, shutil, sys

live = Path(sys.argv[1]).resolve()
exe = Path(sys.argv[2]).resolve()
out = Path(sys.argv[3]).resolve()
out.mkdir(exist_ok=True, parents=True)
pdir = DATA / "period"
pdir.mkdir(exist_ok=True)
samples = []
stops = []
checks = []
fields = "t area width height x y heading xmin xmax ymin ymax"
for q in read(DATA / "two-minority-turns.csv"):
    if q["in_138"] == "1":
        continue
    w = q["rule"]
    base = live / w
    actual = base.with_suffix(".samples").read_text().splitlines()
    done = base.with_suffix(".done").read_text().splitlines()
    status = done[0].split(" ", 1)[0]
    assert actual[-1] == done[0].split(" ", 1)[1]
    for line in actual:
        samples.append(
            dict(
                word=w,
                **dict(
                    zip(
                        (fields + " tiles cold_bytes reloaded").split(),
                        line.split(),
                        strict=True,
                    )
                ),
            )
        )
    control = (
        actual[-1]
        if status == "highway"
        else next(row for row in actual if row.startswith("1000000 "))
    ).split()
    audit = out / (w + ".check")
    args = [exe, w, control[0], audit]
    if status == "highway":
        trace = live / (w + ".period.csv")
        seed = out / (w + ".seed.csv")
        args += done[1].split()[:3] + [trace, seed]
    if not audit.exists():
        subprocess.run(args, check=True)
    back = audit.read_text().splitlines()
    assert back[0].split() == control[:11], w
    checks.append(
        dict(word=w, **dict(zip(fields.split(), back[0].split(), strict=True)))
    )
    if status == "highway":
        shutil.copyfile(trace, pdir / (w + ".csv"))
        shutil.copyfile(seed, pdir / seed.name)
        rest = done[1].split() + back[1].split()
        print("certified", w, *rest, flush=True)
    else:
        rest = [""] * 9
    stops.append(
        dict(
            word=w,
            status=status,
            t=actual[-1].split()[0],
            **dict(
                zip(
                    "period east north ray_checks path pose full additive_checks seed_sites".split(),
                    rest,
                    strict=True,
                )
            ),
        )
    )
assert len(stops) == 69
save(DATA / "new_samples.csv", samples)
save(DATA / "new_stops.csv", stops)
save(DATA / "new_checks.csv", checks)
