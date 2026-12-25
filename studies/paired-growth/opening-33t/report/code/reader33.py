"""Generate a compact offline reading copy directly from the final tables."""
from picture33 import emit,plan,waits,P
from pathlib import Path
from html.parser import HTMLParser
from observe import need,read
import json,sys
from statistics import median

def table(stem):return read(P/(stem+".csv"))
def value(rows,**cols):
    return next(v for v in rows if all(v[k]==str(x) for k,x in cols.items()))
def n(x):return f"{int(x):,}"
def summary(a):return f'{a["correct"]}/{a["total"]}'
def pct(x,y):return f'{100*int(x)/int(y):.1f}%'
class Links(HTMLParser):
    def handle_starttag(self,tag,attrs):
        for k,v in attrs:
            if k in ("src","href") and not v.startswith(("https://","#")):
                need((Path("report")/v).is_file(),v)

def main():
    a=table("checks")[-1];delays=table("delays33")
    plan();waits(delays)
    p=table("predictions33");data=table("experiment33");z=table("profile33")
    g=table("guard-openings")[0];t=json.loads((P/"tile33.json").read_text())
    b=json.loads((P/"all33.json").read_text())
    earlier=table("earlier33")[-1]
    rec=table("survival-summary")[0]
    endpoints=read("report/raw/walk.csv");u=endpoints[-1]
    need(int(u["t"])==33*10**12 and u["side"]=="152" and int(a["reverse_departures"])==0)
    hits=[r for r in read("report/raw/walk.focus") if r["tag"]=="gate" and r["departure"]=="1"]
    exits=sum(int(v["exit"])for v in hits)
    need(int(a["gates_departures"])==len(hits) and all(v["reverse_same"]=="1" for v in z))
    primary=[v for v in p if v["subset"]=="all" and v["trips"]=="4096" and v["sample"]=="reopen"]
    f=value(primary,metric="flow");one=value(primary,metric="one")
    po=value(p,sample="pair",trips=4096,subset="all",metric="flow")
    first=value(p,sample="reopen",trips=4096,subset="first",metric="flow")
    c=table("compare33")
    same=value(c,sample="reopen",same=1,subset="all",metric="flow")
    late=value(c,sample="reopen",same=1,subset="late",metric="flow")
    plain=value(c,sample="reopen",same=1,subset="late",metric="raw")
    need(plain["pairs"]==late["pairs"])
    fields=table("current-blocks33")
    count=sum(int(v["trip_count"]) for v in fields)
    changes=table("openings")
    near=[r for r in delays if r["target"]=="centre" and int(r["home"])<32000000000000]
    need(len(near)==76)
    stats=[int(r["wait"])for r in near if r["wait"]]
    full=[v for v in data if v["complete"]=="1"]
    need(len(full)==int(f["total"])+int(po["total"]))
    pos="NESW"[int(u["h"])]
    same_ring=sum(v["changed"]=="0" for v in z)
    ctr=sum(int(v["joins"])for v in changes if v["target"]=="centre")
    west=sum(int(v["joins"])for v in changes if v["target"]=="western")
    marker=sum(int(v["joins"])for v in changes if v["target"]=="marker")
    methods=[("Inward movement","inward"),("Radius ≤ 1","one"),("Radius ≤ "+value(primary,metric="radius")["threshold"],"radius"),
          ("Relaxed route cost","price"),("Traffic per required read","flow")]
    rows=""
    for tag,k in methods:
        q=value(primary,metric=k)
        rows+=f'<tr><th scope="row">{tag}</th><td>{q["tp"]}</td><td>{q["fp"]}</td><td>{q["fn"]}</td><td>{q["tn"]}</td><td><b>{summary(q)}</b></td></tr>'
    timeline="".join(f'<tr><th scope="row">{r["radius"]}</th><td>{n(r["start"])}</td><td>{n(r["trips"])}</td><td>{r["joins"]}</td><td>{r["cuts"]}</td></tr>'for r in table("earlier33")[::-1])
    vector=Path("report/data/vector-blocks.txt").read_text().strip().splitlines()
    need(len(vector)==100)
    nboards=sum(int(x.split()[-1]) for x in vector)
    cheap=min((int(r["total"]),int(r["checkpoint"]))for r in z if r["total"])
    close=z[-1]
    alltrips=sum(int(r["trips"]) for r in data)
    reach=int(f["tp"])+int(f["fp"])
    latepart=(f'The second half alone gave {late["agreement"]} with the adjustment and {plain["agreement"]} using traffic alone, over {late["pairs"]} matched comparisons.' if int(late["pairs"]) else "The second half alone provided no matched comparisons.")
    text=f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Which trip opens the way? · 33 trillion</title><link rel="stylesheet" href="reader.css"></head><body><main>
<div class="top">FIELD ATLAS&nbsp; / &nbsp;RLLLLRRRRR&nbsp; / &nbsp;32–33 TRILLION</div>
<h1>Which trip opens<br>the way?</h1>
<p class="intro">At 33 trillion moves the walker was still on side 152, at ({u["x"]}, {u["y"]}, {pos}). A calculation from the 32.74-trillion board called the next centre opening before it appeared in the physical log.</p>
<p>Liam Welsh · 25 December 2026 · <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/contact-32t/">Previous public study</a></p>
<div class="grid"><div class="panel"><small>PHYSICAL WALK</small><big>{n(count)}</big>complete home trips between the two preceding homes</div><div class="panel"><small>352 GATES</small><big>{len(hits)} departures</big>{exits} outward moves at monitored gates</div><div class="panel"><small>REVERSE ROUTE</small><big>{a["reverse_departures"]} departures</big>unchanged at all 101 checkpoints</div></div>
<p><b>Side 153 has yet to occur.</b> The 570-move prediction for the next two landings remains untested in the physical walk. All 101 forced trials on copies passed the colour, turn and endpoint comparisons. <a href="data/conditional.csv">Copy tests</a> · <a href="data/checks.csv">Physical counts</a></p>
<h2>One opening called in advance</h2>
<p>The calculation started from one board and stopped at the first switch on the detached centre circuit. It gave <b>trip 4,261,189,504</b>, move <b>32,798,171,176,101</b>, at (39, 0, E) reading 0. Every field matched. The prediction was recorded 24 seconds before the next physical checkpoint arrived. The link was cut 21 moves later.</p>
<p>This was a prospective test over 58,171,176,101 moves. The program still computes the intervening dynamics, using reflection and a six-cell table. The lead in wall time depends on the machines and their loads. The duration of the link was measured afterwards.</p>
<p><a href="data/call-3280.json">Original call</a> · <a href="data/after-call.csv">Ryzen status after the call</a> · <a href="data/call-checkpoints.txt">Mirror times</a> · <a href="notes/passage.md">Timing and caveats</a></p>
<h2>Two moves of contact earlier in the run</h2>
<p>A link means the walker would reach the target if the colours were frozen. At (41, 1, S), the observed sequence 8, 9, 0 opened a four-pose circuit on move <b>{n(g["clock"])}</b>. Just {g["duration"]} moves later (40, 2, N) cut the connection. It was gone by the next return to home, the pose (0, 0, N).</p>
<p>All 193 original entry headings competed. Two separate calculations recovered the winning trip, position, heading, clock and digit. Both are retrospective. Neither was told where the first switch would occur.</p>
<ul><li>From {n(t["start"])}, a six-cell table near home and reflection of complete trips gave <b>trip {n(t["trips"])}</b>. It handled {pct(t["internal"],t["trips"])} of trips entirely inside the patch and then continued through the rest. This covered {n(t["opening"]-t["start"])} physical moves before the read.</li>
<li>From the home following the earlier 9, a different algorithm grouped identical trips. It found the opening on trip {n(b["trips"])} and recovered the entire closing digit board.</li></ul>
<p><a href="data/guard-openings.csv">Physical record</a> · <a href="data/tile33.json">Six-cell result</a> · <a href="data/all33.json">Five-circuit result</a> · <a href="lean/Tile33.lean">Locality proof</a></p>
<h2>Which failures will reopen?</h2>
<p>Of {f["total"]} complete failed-opening windows, {f["opened"]} reopened within 4,096 trips. Predicting the more common outcome every time would get {f["baseline"]} right. The thresholds below were fixed from the preceding trillion moves.</p>
<div class="scroll"><table><caption>Next opening within 4,096 trips</caption><thead><tr><th>Signal</th><th>Hits</th><th>False alarms</th><th>Misses</th><th>Correct negatives</th><th>Correct</th></tr></thead><tbody>{rows}</tbody></table></div>
<p>For every possible entry cell, divide its historical departure count during 26–27 trillion by the number of further reads needed to change its turn. Take the highest score. This raised {reach} alerts, including {f["tp"]} true ones. Restricting to the first eligible observation per placement gave {summary(first)} correct. For the separate two-circuit competition the score got {summary(po)} right.</p>
<p>Among pairs at the same radius with different outcomes, the adjusted score ranked the earlier case higher with agreement {same["agreement"]} over {same["pairs"]} comparisons, counting ties as half. {latepart} It identified the actual opening cell as a top choice in {same["top"]} of {same["opened"]} early cases, including {same["sole"]} unique winners. The windows overlap on a single walk.</p>
<p><b>Interpretation.</b> Traffic is informative even at the same radius. Dividing by the number of reads needed has a smaller and less consistent effect. In the later matched set raw traffic alone ranked all 38 comparisons correctly and the adjusted score ranked 36 correctly. Those comparisons reuse cases. The strict main sample contained 34 reopening windows, with 33 correct classifications and just nine early reopenings. Only two met the stricter separated, post-change criterion.</p>
<p>Two exact programs agreed on all {len(data)} windows, covering {n(alltrips)} home trips counted with overlap. {len(data)-len(full)} windows were excluded from threshold scoring. A separate survival test matched {rec["correct"]}/{rec["joins"]} opening trips. <a href="data/predictions33.csv">All horizons</a> · <a href="data/compare33.csv">Matched comparisons</a> · <a href="data/experiment33.csv">Individual forecasts</a> · <a href="data/survival-summary.csv">Survival</a></p>
<h2>One event, four starting boards</h2>
<p>In the earlier interval the centre circuit came successively closer. The waiting times did not fall steadily. Each bar runs from the end of a failed trip to the next trip with a centre opening.</p>
<img src="waits.svg" alt="Log-scale waits to the next centre opening for the eight failed trips in the preceding interval. The last wait is eight trips." width="790" style="max-width:100%;height:auto">
<p>Across {len(stats)} earlier centre failures from 25 to 32 trillion the median observed wait was {n(median(stats))} trips, ranging from {n(min(stats))} to {n(max(stats))}. Only {sum(t<=4096 for t in stats)} reopened within 4,096. <a href="data/delays33.csv">All waits and radii</a></p>
<div class="scroll"><table><caption>Replaying the same successful opening at {n(earlier["opening"])}</caption><thead><tr><th>Radius</th><th>Starting home</th><th>Trip that survives</th><th>Joins</th><th>Cuts</th></tr></thead><tbody>{timeline}</tbody></table></div>
<p>Each calculation supplied one starting board. All recovered the exact arrival at (44, 0, S) on move {n(earlier["arrival"])}, reading {earlier["digit"]}. The longest calculation examined {n(earlier["inspected"])} frozen-route positions. This still requires substantial computation, even when the repeated trips are grouped.</p>
<p><a href="examples/README.md">Four small inputs and replay instructions</a> · <a href="data/earlier33.csv">Forecasts</a> · <a href="data/changes33.csv">Archived changes</a> · <a href="lean/Batch33.lean">Trip proof</a> · <a href="lean/Window33.lean">Window proof</a></p>
<h2>Two passages to the west</h2>
<p>Seven failed trips made 17 short-lived connections before the centre and the western heading stayed connected together on move 32,738,252,713,701. The closing radii were 38, 24, 23, 17, 17, 16 and 14. There was no radius-one warning.</p>
<p>Twice the walker went from the centre to (−45, 46, W) in 301 moves. The two passages differed at 200 of 302 poses. At the western heading the first read changed 4 to 5. The second visit then turned right and penetrated to <b>layer 10</b> two moves later. The western link was cut 11 moves before the centre link. The centre returned twice more on its own.</p>
<p><a href="notes/passage.md">Exact timeline</a> · <a href="data/passages33.csv">Aligned paths</a> · <a href="examples/west33.py">2,420-move replay</a> · <a href="data/later33.csv">Two replays from failed trips</a></p>
<h2>The western route</h2>
<p>The western heading and the centre belong to one 804-pose circuit at the starting home. It encloses a region of 9,284 cells. Even allowing either turn anywhere, a first exit can occur at only 203 headings. All lie on that circuit. Either of the named headings is one possibility among many.</p>
<img src="region.svg" alt="The gold circuit separates home from the green reverse path. The dark points mark the possible first exits." width="750" style="max-width:100%;height:auto">
<p>The original centre circuit was identical at {same_ring} of the 101 preceding homes. The recorded trips included {ctr} centre joins, {west} western joins and {marker} marker joins. From the initial home a path reaching any cell of the reverse route needs at least 28 distinct changes of circuit and 97 departures at crossing cells. At the most favourable sampled home, corresponding to checkpoint {n(cheap[1])}, that second lower bound was {cheap[0]}. At the last home it was {close["total"]}, including {close["after"]} from the western circuit to the reverse route. At the last home the western circuit had {close["western"]} poses and the centre circuit had {close["centre"]}. These costs give no date for renewed growth.</p>
<p>The split left the 828-pose western orbit on every route from home to either the reverse cells or the exterior in the final frozen graph. Its contribution fell from 38 to 35 required departures, while the inner contribution rose from 59 to 69. The western route is still worth watching even though the centre has broken away.</p>
<p><a href="data/rim33.csv">Exit poses</a> · <a href="data/barrier33.csv">Shortest paths</a> · <a href="data/profile33.csv">101 measurements</a> · <a href="lean/Barrier33.lean">Crossing lemma</a></p>
<h2>Next tests from home</h2>
<p>The <a href="data/next-bounds.csv">new 200-entry comparison</a> starts with (40, 0, S) and (48, 10, S) tied at a lower bound of 47 trips. They need four and three reads respectively to change turn. These are candidates, and another cell can win. Repeat the timestamped procedure independently for the centre and west and record the first cut as a separate prediction.</p>
<footer><p><b>Verification</b> · 100 independent ten-billion-move replays, {n(nboards)} board comparisons and the Lean kernel check. The proofs cover the stated mathematical lemmas. The physical observations are computational results.</p>
<p><a href="input/protocol.md">Protocol</a> · <a href="notes/methods.md">Methods and limits</a> · <a href="data/proof.log">Lean log</a> · <a href="README.md">Reproduction</a> · <a href="SHA256SUMS">Checksums</a></p>
<p>With thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">census of slow growers</a> and our exchanges on exact comparisons.</p></footer></main></body></html>
"""
    emit("index.html",text)
    if Path("report/SHA256SUMS").exists():Links().feed(text)
if __name__=="__main__":main()
