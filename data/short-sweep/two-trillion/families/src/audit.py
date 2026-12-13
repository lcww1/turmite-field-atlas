"""Check early states from blank and all detected highways independently."""

from pathlib import Path
import subprocess, sys

live = Path(sys.argv[1])
exe = Path(sys.argv[2]).resolve()
out = Path(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
for source in sorted(live.glob("*.done")):
    w = source.stem
    rows = (source.with_suffix(".samples")).read_text().splitlines()
    lines = source.read_text().splitlines()
    is_hit = lines[0].startswith("highway ")
    target = rows[-1] if is_hit else next(a for a in rows if a.split()[0] == "1000000")
    goal = target.split()[0]
    path = out / (w + ".check")
    args = [exe, w, goal, path]
    if is_hit:
        args += lines[1].split()[:3] + [
            live / (w + ".period.csv"),
            out / (w + ".seed.csv"),
        ]
    if not path.exists():
        subprocess.run(args, check=True)
    result = path.read_text().splitlines()
    assert len(result) == 1 + is_hit and result[0].split() == target.split()[:11], w
    if is_hit:
        print(w, "position pose full symbol_calls nonzero", result[1], flush=True)
