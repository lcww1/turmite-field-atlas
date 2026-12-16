"""Compile then replay each theorem. Run inside a fresh build directory."""

from pathlib import Path
import time, subprocess, os, sys
from concurrent.futures import ThreadPoolExecutor


def verify(m):
    f = Path(m + ".log")
    with f.open("w") as log:

        def run(args):
            t = time.monotonic()
            code = subprocess.run(args, stdout=log, stderr=subprocess.STDOUT).returncode
            if code:
                raise RuntimeError(
                    f"{m}: {args[0]} exited with status {code}. Consult {f}."
                )
            return time.monotonic() - t

        build = run(
            [
                "lean",
                "-j1",
                "-s40000",
                "-M1900",
                "-DElab.async=false",
                "-DmaxErrors=2",
                "-o",
                m + ".olean",
                m + ".lean",
            ]
        )
        replay = run(["leanchecker", "--verbose", m])
    txt = f.read_text()
    if "sorryAx" in txt or "error:" in txt:
        raise RuntimeError(f"Audit failure in {m}")
    for line in txt.splitlines():
        if "depends on axioms: [" in line:
            ax = line.split("depends on axioms: [")[1].split("]")[0]
            if not set(ax.split(", ")) <= {"Classical.choice", "Quot.sound", "propext"}:
                raise RuntimeError(f"Unexpected axiom: {line}")
    if m == "Results":
        for item in "evidence blockJoins growth cardinality escapes noTranslation movingBounds sizesAtJoins triangle measured filled aspect dimensions".split():
            if f"'StripMotion.Triangle.{item}' depends on axioms" not in txt:
                raise RuntimeError(f"Missing axiom audit for {item}")
    print(f"{m},{build:.3f},{replay:.3f}", flush=True)


if __name__ == "__main__":
    os.environ["LEAN_PATH"] = str(Path.cwd())
    os.environ["LEAN_NUM_THREADS"] = "1"
    modules = sys.argv[1:]
    for m in modules:
        if m in ("prefix", "closure"):
            items = Path(m + ".list").read_text().splitlines()
            with ThreadPoolExecutor(
                max_workers=int(os.environ.get("TRI_WORKERS", "1"))
            ) as pool:
                list(pool.map(verify, items))
        else:
            verify(m)
