"""Optional look-ahead for the independent terminal audits of measure.py.
Run after all Golly checks finish. Each result is staged privately, then moved
into the cache as an entire directory, far ahead of the serial reader."""

import subprocess
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from tempfile import TemporaryDirectory
from measure import run, read

out = Path("analysis/checks/8T")
names = [
    r["rule"]
    for r in read("freeze/inputs.csv")
    if Path("work/bridge8", r["rule"], "matches.csv").is_file()
]
assert len(names) == 67 and __debug__


def ahead(w):
    earlier = names[: names.index(w)]
    return sum(not (out / j).exists() for j in earlier) >= 6


def worker(word):
    if not ahead(word) or (out / word).exists():
        return
    if (
        subprocess.check_output(
            ["sysctl", "-n", "kern.memorystatus_vm_pressure_level"]
        ).strip()
        != b"1"
    ):
        return
    with TemporaryDirectory(dir="work") as folder:
        path = Path(folder)
        run(8, Path("work/live"), Path("work/bridge8"), target=path, only=word)
        assert (path / word / "shape.txt").is_file()
        if ahead(word) and not (out / word).exists():
            (path / word).rename(out / word)
            print("Cached", word, flush=True)


with ThreadPoolExecutor(3) as team:
    list(team.map(worker, reversed(names)))
