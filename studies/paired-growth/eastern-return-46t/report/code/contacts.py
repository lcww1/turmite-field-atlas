"""Replay each additional first-contact ledger from the preceding stored ledger."""

from pathlib import Path
import home_index as idx

idx.DIR = Path("work/arrivals")
raw = list(idx.scans())
for r, u in zip(raw, raw[1:]):
    if u["kind"] == "A":
        idx.launch((r, u), [])
print("Additional ledger checks", sum(r["kind"] == "A" for r in raw))
