"""Build a self-contained, offline reader from the recorded forecasts."""
from race29 import *
from html import escape
from ast import literal_eval

live = "--live" in sys.argv
src = Path("work/preview") if live else P
dst = src / "index.html" if live else Path("report/index.html")
load_csv = lambda name: read(src / (name + ".csv"))
outcomes = [r for r in load_csv("outcomes") if r["stage"] == "C"]
forecasts = load_csv("site-summary")
cases = load_csv("site-cases")
prefix = load_csv("prefix-summary")
order = load_csv("order-summary")
doc = ["""<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Which cell changes first? · RLLLLRRRRR</title>
<style>
*{box-sizing:border-box}body{margin:auto;max-width:1050px;background:#faf9f4;color:#153634;padding:36px 5%;font:17px/1.5 system-ui,sans-serif}
header{border-top:5px solid #126a63;padding-top:14px}small,.label{font:600 13px/1.5 system-ui,sans-serif;letter-spacing:.08em;text-transform:uppercase;color:#126a63}
h1,h2{font:600 clamp(34px,5vw,56px)/1.08 Georgia,serif;margin:.5em 0 .3em}h2{font-size:32px;margin-top:1.3em}
p{max-width:78ch}header p{font-size:20px}a{color:#08655a;text-underline-offset:3px}section{padding:16px 0;border-top:1px solid #b8c6be}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(190px,100%),1fr));gap:8px;margin:10px 0}
.step{background:white;border-left:4px solid #1a7168;padding:12px}.loss{border-color:#aa451c}
b{display:block;font-size:21px}.time{font-size:13px;font-variant-numeric:tabular-nums}
table{width:100%;font-size:15px;border-collapse:collapse;white-space:nowrap;font-variant-numeric:tabular-nums}
td,th{text-align:right;border-bottom:1px solid #c7d5cc;padding:9px}td:first-child,th:first-child{text-align:left}
th{background:#e2eee7}tr:first-child td{font-weight:650}.scroll{overflow-x:auto}footer{border-top:1px solid #adbdb4;padding:18px 0;margin-top:32px}
@media print{section,.scroll{break-inside:avoid}body{padding:0}table{font-size:11px}}
</style>
<header><small>Liam Welsh · RLLLLRRRRR · 29–30 trillion moves</small>
<h1>Which cell changes first?</h1>
<p>A visit, a change of turn and a lasting connection to home can occur at three different times. The first two can even happen on opposite circuits.</p></header>
<p>Follow two passages, P and Q. A trip leaves the origin facing north and ends on the next return in that pose. At a home called C, one or both of the circuits have changed while the two tracked digits still match. Freeze the board there. Which exposed site will the ant visit first? Which will it leave on digit 0 or 4, changing the turn for the next reader? And will that connection last until home?</p>
<h2>Five continuations from C</h2><p>Times below are moves since C. The switch uses the old digit. The final card records the first home after a trip using just one passage.</p>"""]


def side(n):
    return {"1": "P", "-1": "Q"}[n]


def coord(s):
    return str(literal_eval(s)).replace("-", "−")


def card(label, what, when, warn=False):
    return f'<div class="step{" loss" if warn else ""}"><span class="label">{label}</span><b>{what}</b><span class="time">{when}</span></div>'


for i, title, note in [
    (49, "New primary case", "The route forecast found the first visit on Q. Traffic per visit required found the first switch on P. The two events were 371 moves apart."),
    (94, "New primary case", "The traffic rule called the switch correctly. The first visit was one cell west and 107 moves earlier."),
    (45, "Previously sampled pair", "Both methods found both cells. The initial link failed on the way home. P still won later."),
    (72, "Previously sampled pair", "The first visit immediately changed a turn. The route forecast found the switch on Q. Traffic per visit required favoured P."),
    (44, "Already separate at opening", "The historical counts differed by one departure. Both methods missed the starting cell. The four-move home circuit certifies the first two reads there.")
]:
    r, = [r for r in cases if r["group"] == "main" and r["trial"] == str(i)
          and r["stage"] == "C" and r["cohort"] != "earlier"]
    t = int(r["clock"])
    gap = r["cut_after"]
    doc.append(f'<section><strong>{i} · {title}</strong><br><span class="time">C at {t:,} · {r["candidates"]} candidates</span><div class="grid">')
    for a in ["visit", "switch"]:
        doc.append(card("First " + a, side(r[a+"_side"]) + " " + coord(r[a+"_site"]),
                        f'+{int(r[a+"_clock"])-t:,} · read {r[a+"_read"]}'))
    doc.append(card("Connection", "Cut" if gap else "Held", f'{gap} moves after switch' if gap else "through the next home", bool(gap)))
    doc.append(card("Solo passage", side(r["winner"]), f'+{int(r["through"])-t:,}'))
    doc.append('</div>' + note + '</section>')


def table(cols, rows):
    doc.append('<div class="scroll"><table><thead><tr>' +
               "".join(f'<th scope="col">{s}</th>' for s in cols) + '</tr></thead><tbody>')
    for row in rows:
        doc.append('<tr>' + ''.join('<td>' + escape(str(s)) + '</td>' for s in row) + '</tr>')
    doc.append('</tbody></table></div>')


def select(r, rows):
    return [s for s in rows if all(r[k] == s[k] for k in ("cohort", "sample", "stage"))]


def label(r):
    return ("Split observed" if r["cohort"] == "separated" else "Separate at opening") + " · " + {
        "primary": "new", "all": "inclusive", "extra": "supplementary"}[r["sample"]]


def fraction(row, x, n):
    return row[x] + "/" + row[n] if int(row[n]) else "–"


outcomes.sort(key=lambda r: (r["cohort"] != "separated", ["primary","all","extra"].index(r["sample"])))
doc.append("""<h2>What repeated across cases?</h2>
<p>The first row is the main test. Each inclusive row contains its new cases. Supplementary windows can overlap. All rows come from one walk. At C we require separate circuits detached from home.</p>""")
table(["At C", "Eligible", "Switches", "Same site", "Same circuit", "Retained", "Circuit won"],
      [[label(r), fraction(r,"eligible","boards"), r["switches"], fraction(r,"same_site","switches"),
        fraction(r,"same_side","switches"), fraction(r,"retained","switches"), fraction(r,"switch_won","winners")] for r in outcomes])
doc.append("""<p>Same site and same circuit compare the first visit with the first switch. Retained means the circuit that switched was still linked at home. The last column compares that circuit with the eventual solo winner where observed.</p>
<h2>How often did we name the cell?</h2>
<p>Traffic uses departures during 26–27 trillion moves, divided for a switch by visits needed to change turn. Route adds the cost of reaching the exposed heading on the frozen board. Entries count correct first choices. Each comparison ends at the original deadline.</p>""")
for action in ["visit", "switch"]:
    rows = []
    for r in outcomes:
        models = {s["model"]:s for s in select(r, forecasts) if s["action"] == action}
        if not models:
            continue
        basic, route = models[action], models["route_" + action]
        rows.append([label(r), basic["n"], basic["hits"], route["hits"], r[action+"_gains"], r[action+"_losses"], route["top3"]])
    table(["First " + action, "Observed", "Traffic", "Route", "Gained", "Lost", "Route top 3"], rows)
    doc.append("<br>")
doc.append("""<h2>Resolving a tie</h2><p>For the second half only, a supplementary rule preferred fewer moves among paths with equal cost. This was fixed after case 44. A gain means an error was corrected. A loss means a correct call was spoiled.</p>""")
table(["At C · second half", "Event", "Trials", "Route", "Fewer steps", "Gained", "Lost"],
      [[label(r), s["action"], s["n"], s["original"], s["order"], s["improved"], s["spoiled"]] for r in outcomes for s in select(r, order)])
doc.append("""<h2>When the answer is exact</h2>
<p>Trace one circuit from home without writing. Every cell can be used a known number of times before its stored turn changes. The first later read of any such changed cell still has the right arrival pose. The following position differs. This gives a short exact forecast and otherwise abstains. We developed this check after inspecting cases.</p>""")
table(["At C", "Eligible", "Visit certified", "Switch certified"],
      [[label(r), s["boards"], s["visit"], s["switch"]] for r in outcomes for s in select(r, prefix)])
doc.append("""<h2>Which cells can we rule out?</h2><p>On the western side of the square two exposed cells have a forced order. Here are four consecutive departures on a 732-move trip. Each time the ant arrives eastbound at (46,11) on a right turn, the next departure is southbound from (46,10).</p>""")
west = bytearray(Path("report/witness/west30.bin").read_bytes())
travel = home(west)
need(len(travel) == 732)
table(["Move", "Site", "Heading", "Read", "New digit"],
      [[f"{29783697461628+i:,}", str(tuple(travel[i][:2])), "NESW"[travel[i][2]],
        travel[i][3], (travel[i][3]+1)%10] for i in range(254,258)])
doc.append("""<p>Both middle cells now need four further visits to switch. While the exposed headings hold, the second must always wait for the first. This eliminates four of the original 18 local candidates and 88 of the 191 registered outer approaches for the first switch, applying the same argument to each set separately. These exclusions were derived after observation. <a href="notes/predecessors.md">Read the argument</a> or <a href="lean/Forced30.lean">inspect the Lean proof</a>.</p>""")
doc.append("""<footer><a href="README.md">Research note</a> · <a href="examples/README.md">Replay the examples</a> · <a href="input/protocol.md">Protocol</a> · <a href="data/site-cases.csv">Full table</a> · <a href="lean/Frozen30.lean">Lean proof</a>
<p>Based on the slow-grower census by Tim McNamara. The local cases concern reconnection inside side 152. The natural passage to the next side is a separate question.</p></footer></html>""")
output = "\n".join(doc) + "\n"
if "--check" in sys.argv:
    need(dst.read_text() == output)
else:
    dst.write_text(output)
print("Reader checked", len(outcomes), "cohort rows")
