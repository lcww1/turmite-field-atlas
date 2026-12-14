"""Losslessly compress completed logger files into the portable study directories."""

import gzip, hashlib, sys
from pathlib import Path
from crossing import ROOT, DATA, read, roster


def pack(work, dest):
    rules = read(dest / "predictions.csv")
    if dest == DATA:
        assert list(roster()) == [q["rule"] for q in rules]
    uncompressed = 0
    packed = 0
    for w in [q["rule"] for q in rules]:
        for src, target, names in [
            ("training", "early", ["events", "checks", "ledger"]),
            ("testing", "late", ["csv", "samples"]),
        ]:
            assert (work / src / (w + ".done")).is_file()
            out = dest / target
            out.mkdir(exist_ok=True)
            for ext in names:
                n = w + "." + ext
                b = (work / src / n).read_bytes()
                z = gzip.compress(b, compresslevel=9, mtime=0)
                assert gzip.decompress(z) == b
                (out / (n + ".gz")).write_bytes(z)
                uncompressed += len(b)
                packed += len(z)
    print(
        "Logs",
        dest.name,
        len(rules),
        "rules",
        uncompressed,
        "bytes to",
        packed,
        "bytes",
    )


if __name__ == "__main__":
    if len(sys.argv) < 2 or len(sys.argv) > 3:
        raise SystemExit("pack.py PRIMARY_WORK [SECONDARY_WORK]")
    pack(Path(sys.argv[1]), DATA)
    if len(sys.argv) == 3:
        pack(Path(sys.argv[2]), ROOT / "replication")
