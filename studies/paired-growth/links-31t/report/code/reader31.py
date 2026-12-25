"""Build a static reader and aggregate the case tables without counting primary twice."""
from ast import literal_eval
from collections import Counter
from pathlib import Path
from observe import read,need
import sys
from html import escape

live="--live" in sys.argv
folder=Path("work/preview" if live else "report/data")
def get(k):
    return read(folder/(k+".csv"))
def mass(records,cols):
    return Counter({k:sum(int(r[k]) for r in records) for k in cols.split()})
def key(r):
    return tuple(r[k] for k in ["cohort","group","trial","stage","clock"])
def hits(m,a,b):
    return f"{m[a]:,}/{m[b]:,}" if m[b] else "—"
def table(title,cols,rows):
    hs="".join(f'<th scope="col">{escape(c)}</th>' for c in cols)
    body=[]
    for row in rows:
        name,*values=row
        need(len(row)==len(cols))
        ds="".join(f"<td>{escape(str(v))}</td>" for v in values)
        body.append(f'<tr><th scope="row">{escape(name)}</th>{ds}</tr>')
    return f'<div class="scroll"><table><caption>{title}</caption><thead><tr>{hs}</tr></thead><tbody>{"".join(body)}</tbody></table></div>'

def main():
    chosen=[r for r in get("chain-summary") if r["sample"]!="primary"]
    cols="boards sites prior_left left long cycles stricter visits visit_hit order_visit_hit visit31_hit switches switch_hit prior31_hit switch31_hit route31_hit held hold_correct always_lost lost_then_back delayed delayed_correct delayed_baseline winner_long winner_multiple winner_downstream"
    a=mass(chosen,cols)
    print("All stages",dict(a))
    b=mass(get("graph-cases"),"original roots first chain remain")
    c=mass(get("capacity-cases"),"ports graph cut entry exit")
    need(a["sites"]==b["original"]==c["ports"] and a["left"]==b["chain"] and b["remain"]==c["graph"])
    print("Graph",dict(b),dict(c))
    sites={key(r):r for r in get("site-cases") if r["cohort"]!="earlier" and r["reason"]=="open"}
    sp=get("splice-cases")
    need(len(sp)==len(sites)==a["boards"])
    hold=[r for r in sp if r["period"]=="held" and r["observed"]]
    multi=[r for r in hold if len(literal_eval(r["observed"]))>1]
    z=Counter(cases=len(hold),clocks=len(set(sites[key(r)]["switch_clock"] for r in hold)),
              correct=sum(r["expected"]==r["observed"] for r in hold),
              multi=len(multi),right=sum(r["expected"]==r["observed"] for r in multi),
              multi_clocks=len(set(sites[key(r)]["switch_clock"] for r in multi)),
              changed=sum(r["end_mask"]!=r["closing_mask"] for r in hold),
              baseline=sum(all(mask==int(r["first_side"]) for _,mask in literal_eval(r["observed"])) for r in hold),
              earlier_changed=sum(any(mask!=int(r["first_side"]) for _,mask in literal_eval(r["observed"])) for r in sp if r["period"]=="earlier" and r["observed"]),
              losses=sum(r["loss"]=="1" for r in hold),both=sum(r["both"]=="1" for r in hold),
              events=sum(len(literal_eval(r["observed"])) for r in hold))
    print("Later",dict(z))
    for tag in ("primary","all","extra"):
        for k in ("separated","apart"):
            rows=[r for r in get("chain-summary") if (r["sample"],r["cohort"],r["stage"])==(tag,k,"C")]
            if rows:
                print("C",tag,k,*[rows[0][j] for j in "boards sites prior_left left visits visit31_hit switches switch_hit prior31_hit switch31_hit held hold_correct always_lost".split()])
    refined=[r for r in get("refined") if r["later"]=="1"]
    lines=[]
    for k,title in (("roots","First visit"),("graph","First switch"),("mean","Switch by mean traffic")):
        cases=[r for r in refined if r[k+"_gain"]!=""]
        gain=Counter(int(r[k+"_gain"]) for r in cases)
        total=sum(int(r[k+"_correct"]) for r in cases)
        row=[title,len(cases),total-gain[1]+gain[-1],total,sum(int(r[k+"_changed"]) for r in cases),gain[1],gain[-1]]
        print(row)
        lines.append(row)
    if live:
        return
    checkpoints=get("checks")
    g=[r for r in read("report/raw/walk.focus") if r["tag"]=="gate" and r["departure"]=="1"]
    exits=[r for r in g if r["exit"]=="1"]
    last=checkpoints[-1]
    need(len(checkpoints)==101 and int(last["clock"])==31000000000000)
    need(len(g)==int(last["gates_departures"]))
    need(all(r["arc_same"]=="1" and r["arc_steps"]=="570" for r in checkpoints))
    need(all(r["reads"]=="1" and r["finish"]=="1" and r["turns"]=="1" for r in get("conditional")))
    need(any(r["t"]=="30409573240026" and r["x"]=="45" and r["y"]=="1" for r in exits))
    scores=[]
    for label,m in [("Separated · primary","primary"),("Separated · inclusive","all"),("Separated · additional","extra"),
                    ("Apart · primary","primary"),("Apart · inclusive","all"),("Apart · additional","extra")]:
        cohort="separated" if label.startswith("Separated") else "apart"
        entries=[r for r in get("chain-summary") if (r["sample"],r["cohort"],r["stage"])==(m,cohort,"C")]
        s=mass(entries,cols)
        scores.append([label,s["boards"],hits(s,"visit31_hit","visits"),hits(s,"switch_hit","switches"),
                 hits(s,"prior31_hit","switches"),hits(s,"switch31_hit","switches"),hits(s,"hold_correct","switches"),hits(s,"always_lost","switches")])
    main_table=table("Exact hits at the first circuit change (C)",["Cohort","Eligible","Visit","Switch · original","Upstream","Whole path","Survival","Always lost"],scores)
    ranking=table("Additional ranking tests from 30.50 trillion",["Target","Observed","Path hits","New hits","Changed","Gained","Lost"],lines)
    bars=""
    for label,n in [("Eligible site records",a["sites"]),("Upstream only",a["prior_left"]),("Whole path",a["left"]),("Relaxed routes",b["remain"]),("Capacity test",c["cut"])]:
        bars+=f'<div class="bar"><div>{label}</div><span><i style="width:{100*n/a["sites"]:.3f}%"></i></span><strong>{n:,}</strong></div>'
    text=f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>When a link to home lasts · RLLLLRRRRR</title>
<style>
*{{box-sizing:border-box}} body{{font:17px/1.57 system-ui,sans-serif;color:#1d343a;background:#faf9f4;margin:0}}
main{{max-width:1080px;margin:auto;padding:3.5em 5vw}}h1,h2{{line-height:1.1;font-family:Georgia,serif;font-weight:500;letter-spacing:-.025em}}
h1{{font-size:clamp(2.7rem,6vw,5.2rem);margin:.3em 0 .4em}}h2{{font-size:2em;margin:1.45em 0 .7em}}
p{{max-width:76ch}}.top,small{{font:600 .8rem/1.7 ui-monospace,monospace;letter-spacing:.05em;color:#226b68}}.intro{{font:1.35rem/1.42 Georgia,serif}}
a{{color:#11635d;text-underline-offset:.18em}}.panel{{border-top:2px solid #154648;padding:1em 0}}.grid{{display:grid;grid-template-columns:repeat(auto-fit,minmax(215px,1fr));gap:1.3em;margin-top:1.8em}}
big{{font:2.2rem/1.25 Georgia,serif;display:block;color:#963e26}}.bar{{display:grid;grid-template-columns:minmax(8em,1fr) 2fr 4em;gap:.6em;align-items:center;font-size:.91em;margin:.5em 0}}
.bar span{{background:#e6e9e1}}i{{display:block;background:#287575;height:.85em}}strong,td{{font-variant-numeric:tabular-nums;text-align:right}}
.scroll{{overflow-x:auto;margin-top:1em}}table{{border-collapse:collapse;width:100%;font-size:.88em}}td,th{{padding:.58em;border-bottom:1px solid #ced7d3;text-align:right}}
th:first-child,caption{{text-align:left;white-space:nowrap}}caption{{color:#155753;font-weight:650;padding:.8em 0}}footer{{border-top:1px solid #819a9a;margin-top:3em;padding:1.2em 0}}
</style></head><body><main>
<div class="top">RLLLLRRRRR &nbsp; / &nbsp; 30–31 TRILLION MOVES &nbsp; / &nbsp; 25 DEC 2026</div>
<h1>When a link to home lasts</h1>
<p class="intro">The first change on a path must occur at its earliest minimum. This tells us where a connection can open. Subsequent writes decide how long it stays open.</p>
<p>The physical run ended on side 152. Across 352 gates there were {len(g):,} departures, including {len(exits):,} outward turns. The saved reverse route was unchanged in 101 checks. The predicted 570 moves worked on all 101 copies given a forced approach. A natural crossing from side 153 to 154 is still unobserved.</p>
<h2>Four short replays</h2>
<div class="grid">
<div class="panel"><small>30.010 TRILLION</small><big>1 move</big>Two cells were ready to switch together. The first linked both tracked headings to home. The second isolated one on a four-pose loop.</div>
<div class="panel"><small>30.047 TRILLION</small><big>354 moves</big>The connection survived the return home. On the next trip the ant reached (44,0,S) and read 8. This is the delay to arrival.</div>
<div class="panel"><small>30.410 TRILLION</small><big>11 moves</big>A second link to (44,0,S) was still present after six moves. The outward departure at (45,1,S) then isolated the target on eight poses.</div>
<div class="panel"><small>30.434 TRILLION</small><big>2 moves</big>Three successive switches expanded the same eight-pose circuit to 408, then 416 poses. The last switch left it detached with 20 poses.</div>
</div><p><a href="examples/README.md">Step through the four examples</a> · <a href="examples/check.py">Python replay</a> · <a href="lean/Eight31.lean">Seven-cell proof</a></p>
<h2>Which cells could switch first?</h2>
<p>The initial outer set fell from 205 candidates to 114 with the earlier rule and 112 using the whole path. The smaller local set fell from 18 to 14 to 13. The following totals count candidates separately on {a['boards']:,} eligible placement and stage combinations.</p>
{bars}
<p>The observed first visit was at a root in {a['visits']:,} cases. The first switch was an earliest minimum in {a['switches']:,}. Overlapping samples can count the same physical event several times.</p>
<h2>What the earlier board predicts</h2>
<p>Given which path won, the reduced circuit predicted the full sequence of immediate memberships in {hits(z,'correct','cases')} later cases, covering {z['clocks']:,} distinct first-switch times. Only {z['multi']} had multiple switches on that pass. It matched {z['right']} of those. Simply keeping the initially connected side after every switch would have scored {hits(z,'baseline','cases')}. The last predicted membership differed from membership at the closing home in {z['changed']} cases.</p>
{main_table}
<p>Visits and switches are exact cell calls. Survival asks whether the observed switching side remains linked at the next home. The primary rows exclude earlier placements. The inclusive rows include primary. Additional placements come from the denser search. A dash means no scored outcome.</p>
{ranking}
<p>These exploratory tests pool stages with overlapping windows. A changed call can move from one wrong choice to another. For mean traffic the ranking uses the whole path's average prior traffic divided by its minimum cost.</p>
<footer><a href="README.md">Study</a> · <a href="notes/methods.md">Methods and scope</a> · <a href="input/protocol.md">Original protocol</a> · <a href="data/chain-cases.csv">Case data</a> · <a href="data/proof.log">Lean log</a>
<p>Liam Welsh (lcww1) · Inspired by <a href="https://github.com/timClicks/turmite-autoresearch">Tim McNamara’s census</a>.</p></footer>
</main></body></html>
"""
    out=Path("report/index.html")
    if "--check" in sys.argv:
        need(out.read_text()==text)
    else:
        out.write_text(text)
if __name__=="__main__":
    main()
