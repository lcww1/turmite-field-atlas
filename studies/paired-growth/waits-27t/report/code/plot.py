"""Offline interactive forecast audit. Only Python's standard library is needed."""

from observe import P, read, need
from pathlib import Path
from collections import defaultdict
import json


def render():
    estimates = {r["trial"]: r for r in read(P / "estimates.csv")}
    ports = {r["trial"]: r for r in read(P / "new-ports.csv")}
    details = defaultdict(list)
    for r in read(P / "new-encounters.csv"):
        details[r["trial"]].append(
            (int(r["rank"]), int(int(r["changes"]) > 0), int(r["mask"]))
        )
    data = []
    for r in read(P / "new-predictors.csv"):
        i = r["trial"]
        e = estimates[i]
        w = ports.get(i, {})
        item = {
            k: int(r[k])
            for k in "trial x y rotation clock gap complete side both pair touched changed".split()
        }
        item.update(
            strict=int(e["strict"]),
            estimate=float(e["first"]) if e["first"] else None,
            pick=int(e["predicted"]),
            steps=[[j - int(r["opening"]), d, m] for j, d, m in details[i]],
            top=w.get("top"),
            site=None
            if not w.get("switch_x")
            else [int(w["switch_" + k]) for k in ("x", "y", "visits", "rank")],
        )
        data.append(item)
    scores = [
        q
        for q in read(P / "comparison.csv")
        if q["predictor"] == "first" and q["group"] != "development"
    ]
    need(len(scores) == 2)
    payload = HTML.replace("%%ROWS%%", json.dumps(data, separators=(",", ":"))).replace(
        "%%SCORES%%", json.dumps(scores)
    )
    return payload


HTML = """<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>A clock for two cells · RLLLLRRRRR</title>
<style>
*{box-sizing:border-box}body{background:#f8f7f0;color:#16313b;margin:0;font:16px/1.5 system-ui,sans-serif}
main{max-width:1110px;margin:auto;padding:34px clamp(14px,4vw,46px) 60px}
h1,h2,h3{font:normal 2rem/1.1 Georgia,serif;margin:12px 0;letter-spacing:-.02em}
h1{font-size:clamp(36px,5.4vw,60px)}h2{font-size:27px}
small,.tag{font:600 12px/1.5 ui-monospace,monospace;letter-spacing:.07em;color:#006357;text-transform:uppercase}
p{max-width:77ch;margin:10px 0 16px}
select,button{font:inherit;color:inherit;background:white;padding:6px 8px;border:1px solid #93a7a5;border-radius:6px;max-width:100%;cursor:pointer}
button{margin-right:4px}label{display:inline-flex;gap:.5em;align-items:center;flex-wrap:wrap}
article{display:grid;grid-template-columns:1.07fr 1fr;gap:26px;align-items:start}
section{min-width:0}aside{background:#fffef9;padding:20px;border-radius:14px;border:1px solid #dddcd5;min-width:0}
#summary{font-size:18px;letter-spacing:-.01em;padding:12px 0;margin:14px 0;border-block:1px solid #bdccc5}
svg{width:100%;display:block;overflow:visible}svg text{font:13px system-ui;fill:#334f55}
.dot{cursor:pointer}.dot:hover,.dot:focus{stroke:#182d32;stroke-width:3px}
table{font-size:14px;border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}td,th{padding:6px 0;border-bottom:1px solid #dfe6dd;text-align:left}
td{text-align:right}th{font-weight:500}footer{margin-top:28px;border-top:1px solid #bdccc5;font-size:.91rem}
#desc,#detail,#axis{font-size:.91rem}strong{color:#006052}
@media(max-width:790px){article{grid-template-columns:1fr}aside{padding:14px}section{max-width:520px}main{max-width:600px}}
</style>
<main>
<div class=tag>Field atlas · RLLLLRRRRR · 26–27 trillion moves</div>
<h1>When will two cells split?</h1>
<p>After the first switch, the neighbours still show the same digit. A split requires a trip through just one of two upward passages. Select a point to see what happened between those events.</p>
<label>Sample <select id="group"><option value="1">Later, previously unseen placements</option><option value="0">All placements with a switch</option></select></label>
<div id="summary" aria-live="polite"></div>
<article><section>
<h2>Predicted and observed waits</h2>
<svg id="plot" viewBox="0 0 460 430" aria-label="Predicted versus observed trip gaps, log scale"></svg>
<div id="axis"></div>
</section>
<aside>
<small>Inspect a placement</small>
<p><button id="prev" aria-label="Previous placement">←</button><select id="sample" aria-label="Placement"></select> <button id="next" aria-label="Next placement">→</button></p>
<div id="detail" aria-live="polite"></div>
<h2>During the wait</h2>
<svg id="timeline" viewBox="0 0 430 114" aria-label="Encounter trips"></svg>
<div id="desc"></div>
</aside>
</article>
<footer>
<p><b>Reading the forecast.</b> At the first home after the opening switch, count how many writes each exposed site received over the previous trillion moves. Divide each count by the visits it still needs to change turn. Take the largest result, S. The estimated gap is 150,036,688,885.75 / S trips. A “side” is the passage used alone on the first unequal trip. Up is relative to the rotated pattern.</p>
<p>The restricted sample starts at 26.2 trillion and excludes all placements and orientations sampled from 25 to 26 trillion. Each placement has a billion moves of follow-up from the sampled home. The observation windows can overlap. Rank comparisons include unresolved waits only when the shorter gap is known. All evidence comes from one deterministic walk.</p>
<small>Liam Welsh · 25 December 2026 · Offline study</small>
</footer>
</main>
<script>
const rows=%%ROWS%%, scores=%%SCORES%%, by=id=>document.getElementById(id), fmt=n=>Number(n).toLocaleString('en-GB',{maximumFractionDigits:1});
const line=(x,y,u,v,c,w=1)=>'<line x1="'+x+'" y1="'+y+'" x2="'+u+'" y2="'+v+'" stroke="'+c+'" stroke-width="'+w+'"/>';
const text=(x,y,msg,a='middle')=>'<text x="'+x+'" y="'+y+'" text-anchor="'+a+'">'+msg+'</text>';
const labels=['1','10','100','1k','10k','100k','1M','10M','100M','1B','10B','100B','1T'];
const colour='#007664',red='#af441d',gray='#dbe2db';
let list,index=0;
function choose(){
const strict=Number(by('group').value), stats=scores[strict];
list=rows.filter(d=>!strict||d.strict).sort((a,b)=>a.gap-b.gap);
by('summary').innerHTML='<strong>'+stats.complete+' of '+stats.eligible+'</strong> waits ended in a split · <strong>'+fmt(100*stats.fraction)+'%</strong> of comparable pairs ranked correctly · <strong>'+stats.side_wins+' of '+stats.side_cases+'</strong> side calls correct';
by('sample').innerHTML=list.map((d,i)=>'<option value="'+i+'">('+d.x+', '+d.y+') '+ 'NESW'[d.rotation]+' · '+(!d.complete?'&gt; ':'')+fmt(d.gap)+'</option>').join('');
select(list.findIndex(d=>d.clock===26250000003436));
}
function select(n){
index=n<0?0:n;
const d=list[index], len=list.length;
by('sample').value=index;
const max=Math.max(8,Math.ceil(Math.log10(Math.max(...list.map(r=>Math.max(r.estimate||0,r.gap))))));
const x=j=>62+j*366/max, y=j=>371-j*343/max;
let grid='';
for(let i=0;i<=max;i++){
grid+=line(x(i),y(0),x(i),y(max),gray)+line(x(0),y(i),x(max),y(i),gray);
if(max<=9||!(i%2))grid+=text(x(i),391,labels[i])+text(51,y(i)+4,labels[i],'end');
}
grid+=line(x(0),y(0),x(max),y(max),'#758680',1.6)+text(244,418,'Predicted gap in trips')+text(62,14,'Observed gap in trips','start');
const dot=(r,i)=>{
if(!r.estimate)return '';
const cx=x(Math.log10(r.estimate)),cy=y(Math.log10(Math.max(r.gap,1)));
return (!r.complete?line(cx,cy,cx,cy-14,red,2):'')+'<circle class="dot" tabindex="0" role="button" cx="'+cx+'" cy="'+cy+'" r="'+(i===index?7:4.7)+'" fill="'+(i===index?'#ffbd56':r.complete?colour:'#fff')+'" stroke="'+(i===index?'#142e36':r.complete?'#eff8ef':red)+'" stroke-width="1.7" onclick="select('+i+')" onkeydown="if(event.key===&quot;Enter&quot;)select('+i+')"><title>('+r.x+', '+r.y+') · '+fmt(r.gap)+' trips</title></circle>';};
by('plot').innerHTML=grid+list.map((r,i)=>i===index?'':dot(r,i)).join('')+dot(d,index);
by('axis').innerHTML='Both axes use powers of ten. Above the line the wait lasted longer than predicted. A hollow dot gives a lower bound. '+(len-list.filter(r=>r.estimate).length)+' cases lack a finite estimate.';
const row=(a,b)=>'<tr><th>'+a+'</th><td>'+b+'</td></tr>',side=k=>k===1?'A':k===-1?'B':'—';
by('detail').innerHTML='<p>Reference home at move <b>'+fmt(d.clock)+'</b></p><table>'+row('Forecast in trips',d.estimate?fmt(d.estimate):'—')+row('Observed trips',(d.complete?'':'&gt; ')+fmt(d.gap))+row('Side forecast / actual',side(d.pick)+' / '+side(d.side))+row('Trips touching either circuit',fmt(d.touched))+row('Trips touching A or B',fmt(d.pair))+row('Trips using both passages',fmt(d.both))+'</table>';
const at=j=>84+323*j/Math.max(1,d.gap);
let track=text(84,14,'Opening','start')+text(408,14,d.complete?'Split':'Last home','end');
['Touched','Changed','Passage'].forEach((a,i)=>track+=text(75,37+26*i,a,'end')+line(84,32+26*i,408,32+26*i,gray));
for(const [j,c,m] of d.steps){
if(m===1||m===2)continue;
const u=at(j);
track+=line(u,25,u,39,'#778e9e',1.5);
if(c)track+=line(u,51,u,65,red,2);
if(m===3)track+=line(u,77,u,91,colour,3);
}
by('timeline').innerHTML=track+text(84,109,'0','start')+text(408,109,fmt(d.gap)+' trips','end');
by('desc').innerHTML='Ticks count intervening trips on a linear time scale. Each green tick marks a trip through both passages.'+(d.site?'<p>The first change on either circuit came at ('+d.site[0]+', '+d.site[1]+') on visit '+d.site[2]+'. That site ranked '+d.site[3]+' by adjusted traffic.</p>':d.gap===1&&d.complete?'<p>One passage was already connected at the reference home.</p>':'');
}
by('prev').onclick=()=>select((index+list.length-1)%list.length);
by('next').onclick=()=>select((index+1)%list.length);
by('sample').onchange=e=>select(Number(e.target.value));
by('group').onchange=choose;
choose();
</script></html>"""
if __name__ == "__main__":
    path = Path("report/waits.html")
    payload = render()
    if path.exists():
        need(path.read_text() == payload)
    else:
        path.write_text(payload)
