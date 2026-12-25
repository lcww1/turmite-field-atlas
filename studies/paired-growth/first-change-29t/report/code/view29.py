"""Self-contained reader for the physical and edited examples."""

from pathlib import Path
import csv, sys
from html import escape

live = "--live" in sys.argv
base = Path("work/preview" if live else "report/data")


def rows(file):
    with (base / (file + ".csv")).open() as f:
        return list(csv.DictReader(f))


def side(v):
    return {"1": "P", "-1": "Q", "0": "—", "": "—"}[v]


def num(x):
    return f"{int(x):,}" if x else "—"


def error(v):
    return f"{float(v):.2f}×" if v else "—"


def tr(values):
    return "<tr>" + "".join(f"<td>{escape(str(v))}</td>" for v in values) + "</tr>"


def table(head, data):
    return (
        '<div class="scroll"><table><thead><tr>'
        + "".join("<th>" + v + "</th>" for v in head.split("|"))
        + "</tr></thead><tbody>"
        + "".join(tr(r) for r in data)
        + "</tbody></table></div>"
    )


def visit(n, t, a, b, div):
    alt = "north" if div else "south"
    path = "M34 80H134V24" if div else "M34 80H134V136"
    return f"""<section class="visit"><small>VISIT {n} &nbsp; · &nbsp; +{t:,} moves</small>
    <svg viewBox="0 0 272 162" role="img" aria-label="From west to (3,12). Natural turn south, copy turns {alt}.">
    <g stroke="#cedad9" stroke-width="1"><path d="M34 80H234 M134 24V136"/></g>
    <path d="M34 80H134V136" fill="none" stroke="#087369" stroke-width="8"/>
    <path d="{path}" fill="none" stroke="#a54617" stroke-width="3" stroke-dasharray="6 4"/>
    <path d="M124 128L134 143L144 128" fill="#087369"/>
    {'<path d="M124 31L134 16L144 31" fill="#a54617"/>' if div else ""}
    <circle cx="134" cy="80" r="6" fill="#112e40"/><g font-size="13" fill="#112e40"><text x="145" y="75">(3,12)</text>
    <text x="38" y="70">east →</text><text x="147" y="141">(3,11)</text>{'<text x="147" y="26">(3,13)</text>' if div else ""}</g></svg>
    <b class="teal">Natural · {a} → right</b><br><b class="rust">Copy · {b} → {"left" if div else "right"}</b></section>"""


def make():
    data = rows("race")
    variants = rows("copies")
    show = []
    for i in ["174", "177", "150", "31"]:
        edits = [e for e in variants if e["trial"] == i and e["x"]]
        one = [e for e in edits if e["heads"] == "1"]
        other = [e for e in edits if e["heads"] == "2"]
        t = edits[0]
        show.append(
            [
                t["period"] + "T · " + t["group"] + " " + i,
                t["length"],
                side(t["side"]),
                side(t["base"]),
                len(one),
                len(other),
                sum(int(e["diverge"]) != 0 for e in edits),
                sum(e["flip"] == "1" for e in edits),
            ]
        )
    natural = table(
        "Cohort|Separated|Finished|First change|First solo|First side won|Wait improved|Tied|Worse|Old median|New median",
        [
            [
                g,
                r["n"],
                r["solo"],
                r["change_correct"] + "/" + r["change_calls"],
                r["solo_correct"] + "/" + r["solo_calls"],
                r["first_won"] + "/" + r["decisive"],
                r["better"],
                int(r["scored"]) - int(r["better"]) - int(r["worse"]),
                r["worse"],
                error(r["fixed"]),
                error(r["updated"]),
            ]
            for g, r in zip(
                ["Primary", "Inclusive", "Supplement"], rows("stats"), strict=True
            )
        ],
    )
    individual = []
    for name, src in [
        ("Primary", [r for r in data if r["group"] == "main" and r["strict"] == "1"]),
        (
            "Other main",
            [r for r in data if r["group"] == "main" and r["strict"] == "0"],
        ),
        ("Supplement", [r for r in data if r["group"] == "extra"]),
        ("Longer follow-up", rows("longer/race")),
    ]:
        if not src:
            continue
        individual.append(
            f"<details {'open' if name == 'Primary' else ''}><summary>{name} · {len(src)}</summary>"
        )
        individual.append(
            table(
                "Trial|A|Axis|Call|First|Trip|Length|Winner|Trip or limit|Old error|New error",
                [
                    [
                        r["trial"],
                        f"({r['x']}, {r['y']})",
                        "NESW"[int(r["rotation"])],
                        side(r["forecast"]),
                        "both" if r["change_mask"] == "3" else side(r["first_side"]),
                        num(r["first"]),
                        r["changed_length"] if int(r["changed_length"]) else "—",
                        side(r["solo"]),
                        num(r["wait"]),
                        error(r["old_error"]),
                        error(r["new_error"]),
                    ]
                    for r in src
                ],
            )
        )
        individual.append("</details>")
    return (
        """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>One digit and two paths · RLLLLRRRRR</title>
<style>
*{box-sizing:border-box}body{max-width:1060px;margin:auto;padding:clamp(18px,5vw,60px);font:17px/1.56 system-ui,sans-serif;background:#fbfaf6;color:#162f40}
header,section{border-top:2px solid #163042;padding-top:16px}h1,h2{font-family:Georgia,serif;line-height:1.08;margin:.52em 0 .4em}h1{font-size:clamp(36px,6vw,61px);letter-spacing:-1.5px}h2{font-size:clamp(25px,4vw,34px);margin-top:1.5em}p{max-width:78ch}small,summary{font-size:14px;font-weight:660;letter-spacing:.015em}small{color:#3a5a6a}.teal,a{color:#087369}.rust{color:#a54617}
.visits{display:grid;grid-template-columns:repeat(auto-fit,minmax(215px,1fr));gap:12px;margin:24px auto}.visit{padding:18px;background:#edf2ef;border-top:3px solid #087369}.visit:last-child{border-color:#a54617}svg{display:block;width:100%;margin:5px auto 15px}summary{cursor:pointer;padding:.8em 0}details{border-top:1px solid #bbc6c8}
.scroll{overflow:auto}table{font-size:14px;font-variant-numeric:tabular-nums;white-space:nowrap;border-collapse:collapse;width:100%;margin-bottom:1em}td,th{padding:10px 9px;text-align:right;border-bottom:1px solid #dce2e2}th{background:#1e3b4a;color:white;font-weight:600}td:first-child,th:first-child{text-align:left}footer{margin-top:35px;border-top:2px solid #163042;padding-top:12px;font-size:.9em}
</style><header><small>LIAM WELSH &nbsp; / &nbsp; RLLLLRRRRR &nbsp; / &nbsp; 28–29 TRILLION MOVES</small>
<h1>One digit changes which path wins</h1>
<p>Two paths can share a circuit, separate and then wait millions of trips before one is used alone. The first circuit to change can connect to home and lose that connection before the trip ends.</p></header>
<h2>Three visits to the same cell</h2>
<p>In the earlier case 177, the Q circuit changed from four poses to eight. At home after 27,542,000,683,472 moves, make a copy and change the digit at (3,12) from 5 to 9. Both digits are odd and turn right. The starting paths are identical everywhere.</p>
<div class="visits">"""
        + "".join(
            visit(*z)
            for z in [
                (1, 1325, 5, 9, False),
                (2, 65129, 6, 0, False),
                (3, 84845, 7, 1, True),
            ]
        )
        + """</div>
<p><b>Natural board</b> · P wins after 38,828 more trips. <b>Edited copy</b> · Q wins after 6,213. Offsets count completed moves from the changed home, before each read. The first different position is at offset 84,846.</p>
<h2>What stays fixed</h2>
<p>Every closed eight-pose circuit with distinct poses visits seven cells. Six make the same turn. The seventh makes the opposite turn on two headings. Both of those headings are unavailable to a complete home trip while the circuit starts detached. A different cell can still bring the circuit back into play.</p>
<p>On four selected boards we varied one digit at a time, keeping its turn and parity, avoiding the pair itself. Single and double count edits on sites used by one or two headings of the changed circuit. Each column counts edits, not independent trials.</p>"""
        + table(
            "Study and trial|Poses|First|Winner|Single|Double|Turn diverged|Winner reversed",
            show,
        )
        + """
<p>Edited boards need not be reachable from a blank start. No copy enters the natural results below.</p>
<h2>Natural separations</h2><p>A trip runs from the origin facing north to the next such return. P and Q are the two watched passages. The same call at separation predicts the first circuit to change and the first passage used alone. Ratios show hits per scored case. In the fifth column the denominator requires both a unique first change and a winner.</p>"""
        + natural
        + """
<p>The primary cases are included in the inclusive row. The supplement has overlapping windows of observation. Error compares predicted and actual waits from the first changed home, using the larger ratio. A perfect result is 1×. The old estimate is held fixed at its separation value. Only common completed comparisons count.</p>
<h2>Check the individual races</h2>
<p>Trip numbers count from separation. A missing winner means the observation ended first. Longer follow-up starts from the same histories and is scored separately.</p>"""
        + "".join(individual)
        + """
<footer><a href="README.md">Study notes</a> · <a href="examples/README.md">Run the examples</a> · <a href="data/reset-sites.csv">Reset sites</a> · <a href="data/copies.csv">Edits</a> · <a href="data/first-trace.csv">Switches</a> · <a href="data/race.csv">Natural results</a></footer></html>"""
    )


if __name__ == "__main__":
    out = base / "index.html" if live else Path("report/index.html")
    body = make()
    if "--check" in sys.argv:
        if out.read_text() != body:
            raise RuntimeError(out)
    else:
        out.write_text(body)
