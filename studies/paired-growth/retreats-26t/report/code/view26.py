"""Render a standalone inspector using verified trip fragments and recorded intervals."""

from pathlib import Path
import json, sys

sys.path.insert(0, "report/witness")
import bypass, seven


def make():
    rows = bypass.test(False)
    groups, intervals = seven.verify()
    assert all(0 <= r["through"] < 2**53 for r in intervals)
    raw = json.dumps(
        dict(cases=rows, intervals=intervals, sites=seven.SITES, groups=groups),
        separators=(",", ":"),
    )
    template = Path(__file__).with_name("viewer.html").read_text()
    assert template.count("__PAYLOAD__") == 1
    Path("report/inspect.html").write_text(template.replace("__PAYLOAD__", raw))


if __name__ == "__main__":
    make()
