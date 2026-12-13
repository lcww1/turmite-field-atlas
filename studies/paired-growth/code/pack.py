"""Package just the raw observations consumed by verify.py."""

import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(sys.argv[1])
with ZipFile("data/observations.zip", "w") as z:
    for group, globs in [
        ("raw", ["*.checks", "*.events", "*.transfers", "metal-result"]),
        ("long", ["*.checks", "*.events", "*.ledger", "selection.csv", "metal-result"]),
    ]:
        for pat in globs:
            for p in sorted((root / group).glob(pat)):
                z.writestr(
                    p.relative_to(root).as_posix(),
                    p.read_bytes(),
                    compress_type=ZIP_DEFLATED,
                    compresslevel=9,
                )
