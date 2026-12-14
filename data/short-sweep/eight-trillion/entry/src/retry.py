"""Standard response to a memory stop or a trajectory too wide for the second engine.

Archive the first attempt intact, use the same worker with a larger
period ceiling and retry from blank before any prediction is released.
"""

import os
from pathlib import Path
import shutil
import subprocess
from run import now, hashed
from design import read


def rebuild(folder):
    text = Path("src/walk.cpp").read_text()
    before = "constexpr int P=65536,N=3*P;"
    assert text.count(before) == 1
    source = folder / "wide.cpp"
    source.write_text(text.replace(before, "constexpr int P=262144,N=3*P;"))
    binary = folder / "wide"
    subprocess.run(
        [
            os.environ.get("CXX", "c++"),
            "-O3",
            "-std=c++20",
            "-Isrc",
            source,
            "-lz",
            "-o",
            binary,
        ],
        check=True,
    )
    return binary


def screen(root, stage, panel, target):
    raw = root / stage
    old = root / ("original-" + stage)
    alternate = None
    for row in panel:
        i = row["id"]
        end = list(read(raw / (i + ".csv")))[-1]
        if (
            end["stop"] != "resource"
            and (int(end["right"]) + 65 - int(end["left"]))
            * (int(end["top"]) + 3 - int(end["bottom"]))
            <= 3600 * 2**20
        ):
            continue
        old.mkdir(exist_ok=True)
        if alternate is None:
            alternate = rebuild(old)
        for ext in (".csv", ".log.gz", ".trace", ".done"):
            a, b = raw / (i + ext), old / (i + ext)
            if a.exists() and not b.exists():
                shutil.copyfile(a, b)
        print(now(), i, "restart", end["stop"], end["clock"], flush=True)
        prefix = old / (i + ".wide")
        subprocess.run(
            [
                alternate,
                row["word"],
                target,
                str(10 ** (9 if stage == "landmark" else 10)),
                prefix,
                "12000",
            ],
            check=True,
        )
        out = Path(str(prefix) + ".csv")
        last = list(read(out))[-1]
        if last["stop"] == "resource":
            raise RuntimeError("unresolved guard " + i)
        if stage == "follow":
            from follow import same_start

            same_start(
                root / "landmark" / (i + ".log.gz"), Path(str(prefix) + ".log.gz")
            )
        for ext in (".csv", ".log.gz", ".trace"):
            path = Path(str(prefix) + ext)
            if path.exists():
                os.replace(path, raw / (i + ext))
        (raw / (i + ".done")).write_text(
            " ".join(
                (
                    hashed(alternate),
                    hashed(raw / (i + ".csv")),
                    hashed(raw / (i + ".log.gz")),
                    now(),
                )
            )
            + "\n"
        )
        print(
            now(),
            i,
            last["clock"],
            last["stop"],
            last["period"],
            last["dx"],
            last["dy"],
            flush=True,
        )
