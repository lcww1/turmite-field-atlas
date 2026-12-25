"""Extract just those digits used by the sparse Python verifier."""

from waits import *

sys.path.insert(0, "report/examples")
import check, json
from circuit27 import selected


class Field(dict):
    def __init__(self, d):
        super().__init__()
        self.start = {}
        self.full = d

    def __missing__(self, key):
        self[key] = self.start[key] = self.full[ix(*key)]
        return self[key]


live = "--live" in sys.argv
folder = Path("work/preview") if live else P
boards = {t: d for t, u, k, d in (selected() if live else chain.frames())}
for _, r, f, *_ in catalog(folder):
    boards[r["after_open"]] = f
boards[26738158958220] = bytearray(Path("report/witness/preparation.bin").read_bytes())
out = []
for fn, t in check.CASES:
    f = Field(boards[t])
    result = fn(f, t)
    out.append(
        dict(
            start=t,
            digits=[[x, y, c] for (x, y), c in sorted(f.start.items())],
            expected=result,
        )
    )
dest = Path("report/examples/cases.json")
payload = json.dumps(out, separators=(",", ":")) + "\n"
if dest.exists():
    need(dest.read_text() == payload)
else:
    dest.write_text(payload)
