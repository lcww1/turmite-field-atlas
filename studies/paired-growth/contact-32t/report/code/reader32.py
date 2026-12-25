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
    return Counter({k:sum(int(r.get(k,0)) for r in records) for k in cols.split()})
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
    refined=[r for r in get("refined") if r["later"]=="1"]
    lines=[]
    for k,title in (("roots","First visit"),("graph","First switch"),("mean","Switch by mean traffic")):
        cases=[r for r in refined if r[k+"_gain"]!=""]
        gain=Counter(int(r[k+"_gain"]) for r in cases)
        total=sum(int(r[k+"_correct"]) for r in cases)
        row=[title,len(cases),total-gain[1]+gain[-1],total,sum(int(r[k+"_changed"]) for r in cases),gain[1],gain[-1]]
        print(row)
        lines.append(row)
    scores=[]
    for label,m in [("Separated · primary","primary"),("Separated · inclusive","all"),("Separated · additional","extra"),
                    ("Apart · primary","primary"),("Apart · inclusive","all"),("Apart · additional","extra")]:
        cohort="separated" if label.startswith("Separated") else "apart"
        entries=[r for r in get("chain-summary") if (r["sample"],r["cohort"],r["stage"])==(m,cohort,"C")]
        s=mass(entries,cols)
        scores.append([label,s["boards"],hits(s,"visit31_hit","visits"),hits(s,"switch_hit","switches"),
                 hits(s,"prior31_hit","switches"),hits(s,"switch31_hit","switches"),hits(s,"hold_correct","switches"),hits(s,"always_lost","switches")])
    main_table=table("Exact cells and survival at the first ordered change (C)",["Cohort","Boards","Visit","Switch · original","Upstream","Whole path","Survival","Always lost"],scores)
    ranking=table("Additional exclusions in this interval",["Call","Observed","Whole path","Revised","Changed","Gained","Lost"],lines)
    s=Counter({k:int(v) for k,v in get("survival-summary")[0].items() if k!="sample"})
    need(s['joins']==a['switches']==len(get("survival")))
    if live: print("Forecast",s)
    rows=[]
    for name in ("target","partner"):
        z=[r for r in get("last-change") if r["role"]==name]
        need(len(z)==s["joins"])
        m=mass(z,"toggles skipped after final")
        need(m['toggles']+m['skipped']==m['after'] and m['final']==s[name+'_final'])
        print(name,dict(m))
        rows.append([name.title(),s[name+"_lost"],s[name+"_4"],s[name+"_8"],s[name+"_rejoined"],s[name+"_final"],f"{m['toggles']:,}",f"{m['skipped']:,}"])
    failure=table("After the first connection",["Query","Lost","On 4","On 8","Rejoined","Linked at home","Flips","Tests skipped"],rows)
    lag=[]
    for i in (0,6,12,24):
        k="seen"+str(i)
        lag.append(["Opening" if not i else "+"+str(i),s[k],s[k+"_right"],s[k+"_loss"],s[k+"_cert"]])
    delay=table("Correct closing predictions for the target",["Observation","Eligible","Keep current status","Always lose","Starting board"],lag)
    rows=[]
    for r in get("decision-summary"):
        if r["period"]!="later":continue
        need(r["same_last"]==r["joins"])
        rows.append([r["role"].title(),r["joins"],r["already"],*[r["fixed"+e]+"/"+r["open"+e] for e in ("6","12","24")],
                     r["median_fixed"],r["median_lead"]])
    decision=table("Cases from 31.20 trillion · guaranteed by each offset",["Query","Cases","At opening","+6","+12","+24","Median offset","Moves left¹"],rows)
    f=get("first-loss")
    loss=table("Can the first detached loop reconnect?",["Query","Loop size","Losses","No shared cell","Only inert reads","Rejoined","Later contact²"],
        [[r['role'].title(),r["size"],r["losses"],r["no_meeting"],r["contact_only"],r["returned"],r["delayed"]] for r in f])
    for r in f:
        need(sum(int(r[k]) for k in ("no_meeting","contact_only","returned"))==int(r["losses"]))
    snap=get("snapshot")
    count=sum(r["kind"]=="placement" for r in snap)
    misleading=sum(r["kind"]=="placement" and r["earliest"]!=r["delay"] for r in snap)
    print("Placement snapshots",count,"mismatches ignoring digit",misleading)
    if live:return
    checks=get("checks")
    g=[r for r in read("report/raw/walk.focus") if r["tag"]=="gate" and r["departure"]=="1"]
    exits=[r for r in g if r["exit"]=="1"]
    last=checks[-1]
    need(len(checks)==101 and int(last["clock"])==32000000000000 and len(g)==int(last["gates_departures"]))
    need(all(r["arc_same"]=="1" and r["arc_steps"]=="570" for r in checks))
    need(len(get("conditional"))==101 and all(r["reads"]=="1" and r["finish"]=="1" and r["turns"]=="1" for r in get("conditional")))
    outer=get("guard-survival")
    need(all(r["correct"]=="1" for r in outer))
    guards=sum(int(r["target_final"]) for r in outer)
    raw=[r for r in read("report/raw/walk.csv") if r["kind"] in ("I","E","C")]
    need(len(raw)==101 and all(int(r["side"])==152 for r in raw))
    timeline=[(0,13),(15,37),(39,42),(178,188)]
    trace=next(r for r in get("last-change") if r["role"]=="target" and r["switch_clock"]=="31088309267103")
    need([z[0] for z in literal_eval(trace["history"])]==[n for x in timeline for n in x])
    bands="".join(f'<i style="position:absolute;left:{100*u/188:.3f}%;width:{100*(v-u)/188:.3f}%;height:100%"></i>' for u,v in timeline)
    text=f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>The next change of contact · RLLLLRRRRR</title><link href="reader.css" rel="stylesheet"></head>
<body><main>
<div class="top">FIELD NOTES &nbsp; / &nbsp; RLLLLRRRRR &nbsp; / &nbsp; 31–32 TRILLION MOVES</div>
<h1>Will the link to home last?</h1>
<p class="intro">A return can cross a detached circuit without reconnecting it. What matters is the first shared cell whose next read changes its turn. You can find that cell from a single board.</p>
<p><a href="README.md">Run record</a> · <a href="examples/README.md">Nine examples</a> · <a href="notes/methods.md">Methods and limits</a> · <a href="lean/Read32.lean">Lean proof</a></p>
<div class="grid">
<div class="panel"><small>PHYSICAL ENDPOINT</small><big>Side 152</big>The 570 moves worked on 101 prepared copies. The natural crossing remains untested.</div>
<div class="panel"><small>GIVEN THE OPENING TRIP</small><big>{s['correct']}/{s['joins']}</big>Complete histories correct, including every turn change after the opening. {s['joins']-s['made']} abstentions.</div>
<div class="panel"><small>STILL LINKED AT HOME</small><big>{s['target_final']}/{s['joins']}</big>A link means the frozen home route reaches the target. A physical visit is a separate event.</div>
</div>
<h2>A connection lost four times</h2>
<p>At move 31,088,309,267,103 the heading (29,5,S) joined the home circuit. The coloured segments mark the moves during which it was linked. After a gap of 136 moves it briefly rejoined.</p>
<figure style="margin:1.4em 0">
<div style="height:2.3em;background:#e8ded0;position:relative" aria-hidden="true">{bands}</div>
<figcaption style="display:flex;justify-content:space-between"><small>0 · OPENING</small><small>94</small><small>188 · LAST LOSS</small></figcaption>
</figure>
<p>The link broke at offsets 13, 37, 42 and 188. It reformed at 15, 39 and 178. The <a href="examples/check.py">small replay</a> checks all seven changes.</p>
<h2>Why the 21st link reached the centre</h2>
<p>The first twenty links to (44,0,S) failed. At 31,797,232,740,278 a turn change at (1,1,N) joined it again. The opposite heading fell away seven moves later. The centre stayed linked.</p>
<p>One shared cell mattered. The return read 2 at (1,0,W). The digit became 3, which still gives a left turn. With the 252-move route intact, the visit came exactly <strong>1 + 9 + 252 = 262 moves</strong> after the switch. The ant read 9 at 31,797,232,740,540, then read 0 there 488 moves later. <a href="data/physical-survival.csv">Check the switches</a>.</p>
<p>The read of 0 briefly linked the western heading (−45,46,W). Three moves later the opposite heading (44,0,N) detached on four poses. The western heading lasted one more move before a read of 4 at (44,−2,S) detached it on 804 poses. The western site was never reached on that trip.</p>
<h2>Two earlier links that failed</h2>
<p>One trip earlier a switch at (42,1,E) protected a route to (44,2,S). There were 148 moves left after that write, followed by 212 moves from home. Counting the opening move gives <strong>1 + 148 + 212 = 361</strong> moves between reads. The untouched digit at the destination was 0, so arriving there opened the way to the centre.</p>
<p>At 31,707,021,703,920 the centre (44,0,S) joined the home circuit. The opposite heading at (44,2,N) dropped out at +11. The centre lasted to +66, returned at +69 and detached again at +76. Its final loop of 100 poses shared no cell with the remaining 147 departures. The ant never arrived on this trip. <a href="data/links.csv">Read the four changes</a>.</p>
<h2>One board tells us what happens next</h2>
<p>Mark the route from home to the target, stopping before the target. If they are apart, mark the target’s entire loop instead. Trace the remaining return without writing. Where the paths share a cell they must use opposite headings. The first shared cell showing 0 or 4 flips the connection. If none exists, the outcome is settled.</p>
<p>This requires a completing trip with the query absent from the remaining return. All {count:,} placement snapshots passed the check. Ignoring the digit and taking the first shared cell would give the wrong answer in {misleading:,}. This diagnostic was developed during the run.</p>
{loss}
<p>² Rejoined later than the first shared cell. These cases are included in “Rejoined”. “Inert” means the cell was read without changing its turn. Four and eight count poses, including heading.</p>
<h2>Which heading are we following?</h2>
<p>The partner is opposite the opening heading at the same cell. The tracked target can be elsewhere on the circuit. In {s['different']} cases their first losses differed, counting the absence of a loss. In {s['end_diff']} they even ended differently.</p>
{failure}
<p>The jump calculation skips membership tests between flips. It still applies intervening exchanges. Counts are overlapping placement cases across {s['unique']} distinct opening clocks on a single walk.</p>
{delay}
<p>Only trips still open at each offset are included. The conditional calculation knows the starting board and query headings on the trip that opens the link. It does not identify that trip in advance.</p>
{decision}
<p>¹ Median moves remaining after the deciding write. The last flip equals the first point beyond which no subset of the remaining turn exchanges can upset the outcome. See <a href="data/decisions.csv">decision witnesses</a>.</p>
<h2>Where will it open?</h2>
<p>This is the harder forecast. At earlier home boards, {a['sites']:,} candidate records fell to {a['left']:,} after the whole-path test and {b['remain']:,} after route exclusions. The table counts exact cell hits and changes from the whole-path rule.</p>
{ranking}
{main_table}
<p>Primary excludes keys already used in 21–31 trillion. Inclusive main contains primary. Additional keys exclude both. A dash means no observed outcome. The last two columns compare a forecast made before the opening trip with always predicting loss.</p>
<h2>What did the physical walk do?</h2>
<p>The 352 monitored gates recorded {len(g):,} departures, {len(exits):,} outward. The reverse route matched at all 101 checkpoints. Across {len(outer)} refreshed outer openings, {guards} tracked headings were still connected at the following home. These are separate from the placement sample.</p>
<p>At the first outer opening, (42,2,S) switched on its fourth read. A circuit of 588 poses formed. A single move later (41,2,W) detached the tracked heading on a 64-pose circuit. The remaining 294 moves could no longer change the outcome.</p>
<footer>Liam Welsh (lcww1) · 25 December 2026 · Following Tim McNamara’s <a href="https://github.com/timClicks/turmite-autoresearch">census</a>.<br>
<a href="input/protocol.md">Protocol</a> · <a href="data/guard-survival.csv">Outer openings</a> · <a href="data/survival.csv">Placement cases</a> · <a href="data/proof.log">Kernel log</a> · <a href="verify.sh">Checks</a></footer>
</main></body></html>
"""
    out=Path("report/index.html")
    if "--check" in sys.argv:need(text==out.read_text())
    else:out.write_text(text)
if __name__=="__main__":main()
