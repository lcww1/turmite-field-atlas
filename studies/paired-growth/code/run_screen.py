"""From the study directory, run the compiled screen for each literal."""

import concurrent.futures
import csv
import subprocess
import sys
from pathlib import Path

data = Path("data")


def run(word):
    subprocess.run(["nice", "-n", "15", sys.argv[1], word, sys.argv[2]], check=True)
    lines = (Path(sys.argv[2]) / (word + ".checks")).read_text().splitlines()
    assert len(lines) == 5
    return word, lines[-1]


if __name__ == "__main__":
    with (data / "roster.csv").open() as src:
        words = [r["atlas"] for r in csv.DictReader(src)]
    with concurrent.futures.ThreadPoolExecutor(max_workers=int(sys.argv[3])) as pool:
        for i, (word, line) in enumerate(pool.map(run, words), 1):
            print(i, word, line, flush=True)
