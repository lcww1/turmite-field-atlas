"""Publish verified period CSVs and a chronological table of follow-up exits."""

import csv
import gzip
import hashlib
from pathlib import Path
from collections import defaultdict
from compare import formatted, rows, save

credit = {
    "target": "Target",
    "drawing": "Same edges",
    "other": "Other drawing",
}
reference = {"41-1", "03-5", "32-6"}


def table():
    out = rows("outcomes.csv")
    chosen = sorted(
        (q for q in out if q["outcome"].startswith("later_")),
        key=lambda q: int(q["path"]),
    )
    earlier = sorted(
        (q for q in out if q["id"] in reference), key=lambda q: int(q["path"])
    )
    assert len(earlier) == 3
    return earlier, chosen


def tracefiles(needed):
    hit = defaultdict(list)
    for name in ("landmark", "follow"):
        f = Path(name + "-traces.csv.gz")
        if not f.exists():
            continue
        with gzip.open(f, "rt") as source:
            for q in csv.DictReader(source):
                i = q.pop("id")
                if i in needed:
                    hit[i].append(q)
    assert set(hit) == needed
    return {i: formatted(v).encode() for i, v in hit.items()}


def material():
    earlier, chosen = table()
    payload = tracefiles({q["id"] for q in earlier + chosen})
    records = []
    traces = {}
    content = [
        "# Certified translating paths after one billion moves",
        "",
        "All times count completed moves on the unchanged blank-start walk. Path means the first permanently translating position. Pose adds the incoming heading. Full adds the colour read there. The linked periods begin at Full, with zero-based phase, absolute east and north coordinates, incoming heading and old colour.",
        "",
        "Target preserves the 272 turns up to phase and reflection. Same edges uses the same undirected infinite drawing in another order. Other drawing differs from the target footprint. [Literal words and trace hashes](exits.csv) · [All outcomes](outcomes.csv)",
        "",
    ]
    headings = [
        "| Trial and trace | Order | Period | East | North | Path | Pose | Full |",
        "|---|---|---:|---:|---:|---:|---:|---:|",
    ]
    for title, group in [
        ("Entries after the landmark", chosen),
        ("Earlier references for comparison", earlier),
    ]:
        content.extend(["## " + title, ""])
        if group is earlier:
            content.extend(
                [
                    "These three earlier entries were classified by the landmark. They do not enter the later comparison. Two have the target order. Trial 41-1 supplies the 336-turn period used in the companion construction. The separate 197,076-step example has its own [trace and verifier](long-period/README.md).",
                    "",
                ]
            )
        content.extend(headings)
        for q in group:
            i = q["id"]
            path = f"traces/{i}.csv"
            body = payload[i]
            assert int(q["period"]) == body.count(b"\n") - 1
            traces[path] = body
            classification = credit[q["outcome"].split("_")[1]]
            data = {
                k: q[k]
                for k in (
                    "id",
                    "word",
                    "number",
                    "outcome",
                    "period",
                    "dx",
                    "dy",
                    "path",
                    "pose",
                    "full",
                )
            }
            records.append(
                dict(**data, trace=path, sha256=hashlib.sha256(body).hexdigest())
            )
            cells = (
                [f"[{i}]({path})", classification, f"{int(q['period']):,}"]
                + [f"{int(q[k]):+}" for k in ("dx", "dy")]
                + [f"{int(q[k]):,}" for k in ("path", "pose", "full")]
            )
            content.append("| " + " | ".join(cells) + " |")
        content.append("")
    return records, traces, "\n".join(content)


def verify():
    records, traces, content = material()
    assert Path("exits.md").read_text() == content
    assert Path("exits.csv").read_text() == formatted(records)
    for file, payload in traces.items():
        assert Path(file).read_bytes() == payload
    assert (
        hashlib.sha256(traces["traces/41-1.csv"]).hexdigest()
        == "b9d811c709065d1da6227a0f0044f35f7fd74fd76bf8c5c94a1d157c95661238"
    )
    print("Linked period traces checked", len(traces))


if __name__ == "__main__":
    entries, data, text = material()
    Path("traces").mkdir(exist_ok=True)
    for name, body in data.items():
        Path(name).write_bytes(body)
    save("exits.csv", entries)
    Path("exits.md").write_text(text)
    verify()
