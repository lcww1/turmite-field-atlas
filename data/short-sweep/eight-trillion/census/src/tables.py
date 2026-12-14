"""Regenerate or compare the registered primary and secondary tables."""

import sys
from crossing import ROOT, DATA, DERIVED, save
from observe import compute
from replication import EXTRA, table
from coverage import summarize


def main(check):
    for file, rows in zip(
        ("census", "anchor-agreement", "census-families"), summarize(), strict=True
    ):
        save(DERIVED / (file + ".csv"), rows, check)
    compute(DATA / "early", DATA / "late", check)
    table(EXTRA / "early", EXTRA / "late", check)


if __name__ == "__main__":
    main("--check" in sys.argv)
