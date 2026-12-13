import csv, os
from pathlib import Path


def save(key, word, times):
    for row in csv.DictReader((Path(os.environ["D"]) / "samples.csv").open()):
        if row["rule"] == word:
            times.add(int(row["moves"]))
    Path(key + ".txt").write_text("".join(str(t) + "\n" for t in sorted(times)))


save(
    "six",
    "LRRRLR",
    set(range(0, 137220849665, 2**30))
    | set(range(100_000_000_000, 125_000_000_001, 1_000_000))
    | {100008984576, 137220849664}
    | set(range(0, 137_000_000_001, 1_000_000_000)),
)
save("eight", "LRRRRLLR", {0, 14997281622, 15003505252, 21664540532})
