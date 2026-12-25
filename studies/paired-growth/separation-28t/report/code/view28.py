"""Self-contained, keyboard-accessible comparison of the frozen forecasts."""

from review28 import *
from math import log10
from html import escape

STYLE = """
*{box-sizing:border-box} body{background:#f7f6f0;color:#172830;margin:0;font:17px/1.52 system-ui,sans-serif;font-variant-numeric:tabular-nums}main{max-width:980px;margin:auto;padding:3rem 5vw 6rem}header{border-top:6px solid #196563;padding-top:1rem}h1,h2{font:normal 2.2rem/1.1 Georgia,serif;letter-spacing:-.025em}h1{font-size:clamp(2.2rem,5vw,3.7rem);margin:.9rem 0}h2{margin-top:2.4rem}p{max-width:72ch}a{color:#155f64;text-underline-offset:3px}small,header b{font:600 .77rem/1.5 system-ui,sans-serif;letter-spacing:.06em;color:#315452;text-transform:uppercase}
section{margin:1rem 0;background:white;padding:1rem 1.3rem;border:1px solid #d9dfdc;border-radius:7px}
.row{display:grid;grid-template-columns:minmax(134px,1fr) 2fr auto;align-items:center;gap:10px;width:100%}
details{border-top:1px solid #cdd6d1;padding:.7rem 0}summary{cursor:pointer}summary:hover,summary:focus-visible{background:#e6f2ed}
summary::marker{color:#427071}svg{display:block;width:100%}summary span{font-size:.93rem}em{font-style:normal;color:#08605d;font-weight:650}
.prev{color:#984119}table{border-collapse:collapse;width:100%;text-align:right;font-size:.93em}td,th{padding:.48em .1em;border-bottom:1px solid #e3e6e3}td:first-child,th:first-child{text-align:left}
.tag{padding:.6rem .7rem;background:#e7f1ef;border-left:4px solid #246964}
@media(max-width:630px){main{padding:1.5rem 4vw}.row{grid-template-columns:1fr auto}.row svg{grid-row:2;grid-column:1/3}section{padding:.7rem;font-size:.93rem}}
"""


def num(v):
    return f"{v:,.0f}" if v != "" and v is not None else "—"


def factor(v):
    return f"{v:,.2f}×" if v != "" else "—"


def side(v):
    return {0: "undecided", 1: "A", -1: "B"}[v]


def chart(r):
    if not r["complete"]:
        return "<span>Window ended</span>"
    parts = ['<svg viewBox="0 0 360 30" aria-hidden="true">']
    for x in range(20, 341, 40):
        parts.append(
            f'<path d="M{x} 2v26" stroke="{("#37504c" if x == 180 else "#d0ddd9")}"/>'
        )
    for key, y, c in [("old", 9, "#b85724"), ("new", 21, "#0a736a")]:
        if not r[key]:
            continue
        x = 180 + max(-160, min(160, 40 * log10(r[key] / r["remaining"])))
        parts.append(
            f'<path stroke="{c}" stroke-width="3" d="M180 {y}H{x:.2f}"/><circle fill="{c}" cx="{x:.2f}" cy="{y}" r="4"/>'
        )
    return "".join(parts) + "</svg>"


def card(r, f, a):
    x, y, k = key(r)
    title = f"({x}, {y}) · {'NESW'[k]} · #{r['trial']}"
    result = (
        f"{factor(r['old_factor'])} → {factor(r['new_factor'])}"
        if r["complete"]
        else "Unfinished"
    )
    action = "Both passages used" if f["matched"] else "Neither passage used"
    outcome = (
        "A alone"
        if f["side"] == 1
        else "B alone"
        if f["side"] == -1
        else "No split observed"
    )
    text = f"""<details><summary><div class="row"><strong>{title}</strong>{chart(r)}<span>{result}</span></div></summary>
    <p>{action} on the separating trip. At move {f["reset_at"]:,} the shared circuit of {a["old"]:,} poses was replaced by circuits of {a["after_p"]:,} and {a["after_q"]:,} poses through P and Q.</p>
    <table><tr><th>Trips</th><th class="prev">Fixed</th><th>Revised</th><th>Observed</th></tr>
    <tr><td>Remaining</td><td>{num(r["old"])}</td><td>{num(r["new"])}</td><td>{"≥ " if not r["complete"] else ""}{num(f["remaining"])}</td></tr>
    <tr><td>First solo</td><td>—</td><td>{side(f["new_call"])}</td><td>{outcome}</td></tr></table>
    <p>Elapsed before separation, {num(r["spent"])} trips. After separation the first change to the P circuit was on trip {num(f["P_first_change"])}, and for Q on trip {num(f["Q_first_change"])}. A dash means no change observed. There were {f["reconnections"]} returns to one circuit before the outcome, covering {f["trips_together"]:,} subsequent trips.</p></details>"""
    return text


def build(folder):
    def rows(name):
        return [numeric(r) for r in read(folder / (name + ".csv"))]

    f = {ident(r): r for r in rows("follow-up")}
    a = {ident(r): r for r in rows("arcs")}
    d = rows("separations")
    need(len(f) == len(a) == len(d))
    out = [
        f"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>When do the digits split? · RLLLLRRRRR</title><style>{STYLE}</style>
    <main><header><b>RLLLLRRRRR · 27 to 28 trillion moves · Liam Welsh</b><h1>When do the digits split?</h1></header>
    <p>Two adjacent cells can stay equal for millions of trips. While the passages through them share a circuit, each complete trip uses both or neither. Once the circuits separate, how long until the first trip uses just one?</p>
    <p class="tag">Each estimate covers the same remaining wait. The <strong class="prev">fixed estimate</strong> uses the board at opening. The <em>revised estimate</em> uses the first separate board. Both use traffic measured before 27 trillion.</p>
    <h2>One pair, two warnings</h2>
    <p>Follow A = (15, 6), pointing south. The route from Q to P took <strong>4 → 12 → 4 moves</strong> before it finally disappeared. Then 12,889 more trips passed before A went ahead. The circuits even rejoined for 4,500 trips along the way.</p>
    <h2>Compare the forecasts</h2>
    <p>Select a row to inspect it. Each grid interval is a factor of ten. The centre line means exact. Left is too early, right too late. Errors are shown as factors, so 1× is best. Coordinates identify A, followed by the local direction and trial number.</p>"""
    ]
    for g, label in [
        ("primary", "Primary · new placements"),
        ("all", "Other placements in the same search"),
        ("extra", "Supplementary · denser sampling"),
    ]:
        items = [
            r
            for r in d
            if (
                "extra"
                if r["group"] == "extra"
                else "primary"
                if r["strict"]
                else "all"
            )
            == g
        ]
        if not items:
            continue
        used = [r for r in items if r["improved"] != ""]
        sub = f"{sum(r['improved'] == 1 for r in used)} improved out of {len(used)} scored. {len(items) - len(used)} unscored."
        if used:
            sub += (
                f" Median error fell from {factor(median(r['old_factor'] for r in used))} to {factor(median(r['new_factor'] for r in used))}."
                if median(r["new_factor"] for r in used)
                < median(r["old_factor"] for r in used)
                else f" Median errors were {factor(median(r['old_factor'] for r in used))} and {factor(median(r['new_factor'] for r in used))}."
            )
        out.append(f"<section><small>{label}</small><p>{sub}</p>")
        for r in items:
            out.append(card(r, f[ident(r)], a[ident(r)]))
        out.append("</section>")
    out.append(
        """<p>All observations come from one deterministic walk. Some placements share a home or overlap in physical time. Estimates were saved during paused replay. A missed deadline is never counted as an accurate forecast.</p><p><a href="examples/README.md">Reproduction</a> · <a href="data/separations.csv">Numbers</a> · <a href="lean/Separation28.lean">Proof</a> · <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/waits-27t/">Previous study</a></p></main></html>"""
    )
    return "\n".join(out)


if __name__ == "__main__":
    live = "--live" in sys.argv
    p = Path("work/preview") if live else P
    page = build(p)
    target = (p if live else ROOT) / "separation.html"
    if "--check" in sys.argv:
        need(target.read_text() == page)
    else:
        target.write_text(page)
    print(target, page.count("<details>"), "cases")
