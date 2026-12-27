"""Render an offline reader from the audited experiment tables."""
from pathlib import Path
import csv,json,sys
from collections import Counter
p=Path(__file__).resolve().parent
def load(n):
    with (p/(n+'47.csv')).open()as src:return list(csv.DictReader(src))
paths={}
for q in load('cuts')+load('paths'):
    key=q.get('mask',q.get('case'))
    if key not in ('2823','2855','2830','2831','11/4','99/4'):continue
    path=paths.setdefault(key,[[44,3,'E',0]])
    assert len(path)==int(q['offset'])
    path.append([int(q['x']),int(q['y']),q['heading'],int(q['read'])])
assert [len(paths[k])-1 for k in ('2823','2855','2830','2831','11/4','99/4')]==[413,114,42,413,34,70]
grid={(int(r['a']),int(r['b'])):int(r['duration'])for r in load('grid')}
hist=Counter(int(r['cut'])for r in load('hybrids'))
assert sum(hist.values())==8192 and len(hist)==124
page="""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>One cell, 299 extra moves · RLLLLRRRRR</title>
<style>
:root{color-scheme:light;--ink:#17313b;--teal:#006f67;--rust:#b44621;--sub:#52666e;--line:#cbd6d5}
*{box-sizing:border-box}body{max-width:1020px;margin:0 auto;background:#f8f8f3;color:var(--ink);padding:38px 4vw 60px;font:17px/1.5 system-ui,sans-serif}a{color:var(--teal)}
h1,h2{font-family:Georgia,serif;line-height:1.06;letter-spacing:-.025em;margin:18px 0}h1{font-size:clamp(2.25rem,6vw,4.25rem)}h2{font-size:clamp(1.7rem,4vw,2.3rem);margin-top:40px}p{max-width:77ch;margin:12px 0 18px}.eyebrow{font-size:.77rem;text-transform:uppercase;letter-spacing:.13em;font-weight:740;color:var(--teal)}.intro{font-size:1.13em}
section{border-top:1px solid var(--line);padding-top:20px;margin:28px 0}.flex,.cases{display:flex;flex-wrap:wrap;gap:8px;align-items:center}.grid{display:grid;grid-template-columns:1fr 1fr;gap:15px}.map{background:white;border:1px solid var(--line);border-top:4px solid currentColor;min-width:0;padding:13px;color:var(--teal)}.map:nth-child(2){color:var(--rust)}.map h3{font-size:1rem;margin:0}.map svg,svg.hist{display:block;width:100%;height:auto}output,.badge,button,.state{font-variant-numeric:tabular-nums}.state{font-size:.93rem;border-top:1px solid var(--line);padding-top:6px;color:var(--ink);min-height:3.5em}button{font:inherit;cursor:pointer;background:white;color:var(--ink);font-size:.89em;border:1px solid #9badab;padding:7px 11px;border-radius:5px}button[aria-pressed=true],button:hover{color:#fff;background:var(--ink)}button:focus-visible,input:focus-visible{outline:3px solid #bd6b02;outline-offset:3px}input{flex:1;min-width:90px;cursor:pointer;accent-color:var(--teal)}.label{font-weight:650}output{min-width:6em}#milestones{margin:12px 0 16px}#milestones button{font-size:.8rem}#about{min-height:3em}.aside,footer,small{font-size:.89rem;color:var(--sub)}.legend{font-size:.87rem;margin:8px 0 12px}table{border-collapse:separate;border-spacing:4px;width:100%;max-width:660px;text-align:center;font-variant-numeric:tabular-nums}td{font-weight:620;padding:7px}th{font-size:.86rem}.mark{fill:var(--ink)}footer{padding-top:15px;border-top:1px solid var(--line);margin-top:35px}
@media(max-width:570px){body{padding:24px 14px;font-size:16px}.grid{gap:6px}.map{padding:6px}.map h3,.map .state{font-size:.82rem}td{padding:3px}.map .state{min-height:5em}.cases button{font-size:.8rem}}
</style>
<header><div class="eyebrow">Turmite field atlas · RLLLLRRRRR · Eastern controls</div>
<h1>One cell, 299 extra moves</h1>
<p class="intro">Two boards give the same turn at every cell. A single digit at (45, −1) differs. On the second visit it sends one walk east and the other west. The connection lasts 413 moves in one case and 114 in the other.</p></header>
<p>These are controlled replays of the eastern opening at move <strong>45,218,309,932,811</strong>. A connection means that following the current turns from home, without writing, would reach (48, 7, east). The moving ant still writes on every departure. It never reads that target before the first cut in any of the 8,192 trials.</p>
<section>
<div class="cases" id="cases" aria-label="Choose a comparison"></div>
<p id="about"></p>
<div class="flex"><label class="label" for="tick">Offset</label><output id="clock" for="tick"></output><button id="back" aria-label="Previous step">−</button><input type="range" min="0" id="tick" value="15"><button id="more" aria-label="Next step">+</button></div>
<div class="flex" id="milestones"></div>
<div class="grid"><div class="map" id="left"></div><div class="map" id="right"></div></div>
<div class="legend">The filled dot shows the ant before that departure. The arrow gives the outgoing direction. The square marks the decisive cell. Both maps use the same scale, with north up. A trace stops at the departure that cuts the connection.</div>
<p class="aside" id="explain" aria-live="polite"></p>
<noscript>The step viewer requires JavaScript. Both walks read a left turn at offset 11. Their turns differ at 15 and their positions at 16.</noscript>
</section>
<h2>What changed at the cut?</h2>
<p>Follow the frozen route from home up to the target. A changed turn off this route leaves it intact. On the route it may shorten the path, insert another circuit or send the route back to home without the target. Only the last case cuts the connection.</p>
<p>The first such change cut the link in 7,934 trials. In the other 258 it inserted a circuit. In the first comparison, the 413-move route first adds 48 poses at offset 304. Eight changes reshape the route before the ninth cuts it at (42, −2, north).</p>
<h2>One opening, 124 durations</h2>
<p>We combined all 13 differing digits from two home boards, keeping the first 231 moves and the 32-pose target circuit fixed. Each bar counts trials with that exact duration. The most frequent duration was 38 moves, in 1,472 trials.</p>
<svg class="hist" role="img" aria-label="Histogram of 8192 controlled durations from 34 to 413 moves" viewBox="0 0 840 210">__HIST__</svg>
<small>Horizontal axis in moves. The vertical scale shows the square root of the trial count to keep rare durations visible. Hover over a bar for its count.</small>
<h2>A repeatable 16-move delay</h2>
<p>A separate experiment fixes the opening 12 moves later. Rows set the digit at (45, 1), columns at (44, 1). All 24 boards have the same initial turns. Each number is the delay to the first cut.</p>
<table aria-label="Duration by two starting digits"><thead><tr><th>Row</th><th>5</th><th>6</th><th>7</th><th>8</th><th>9</th><th>0</th></tr></thead><tbody>__GRID__</tbody></table>
<p>Compare rows 1 and 3 in each column. The first route takes 16 extra moves to reach the same pose at (44, 1, west). From there every remaining position and every frozen home circuit agrees through the cut, although 13 digits still differ. The extra delay is exactly 16 in all six comparisons.</p>
<footer>Liam Welsh (lcww1) · December 2026 · Based on the <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/eastern-return-46t/">46 trillion move eastern witness</a>. Tim McNamara’s <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a> motivated this study. Only the 34-move baseline in the last comparison is from the unedited walk. These controls do not estimate the frequency of natural openings.</footer>
<script>
const data=__PATHS__, get=id=>document.getElementById(id), tick=get('tick');
const tests=[
 ['Same initial turns','2823','2855','4 at (45, −1)','3 at (45, −1)',[45,-1],15,[[0,'Open'],[11,'First read'],[15,'Turn differs'],[16,'Paths split'],[114,'Right cut'],[304,'Detour'],[413,'Left cut']],'At offset 11 the two readings, 4 and 3, both turn left. By offset 15 the same cell holds 5 and 4, so the turns differ. The first different positions are at offset 16.'],
 ['Largest difference','2830','2831','4 at (44, −2)','5 at (44, −2)',[44,-2],25,[[0,'Open'],[25,'Turn differs'],[26,'Paths split'],[42,'Left cut'],[308,'Detour'],[413,'Right cut']],'The largest change in duration from a single digit is 371 moves. This time the starting turns differ. The first read of that cell sends the ant west on the left and east on the right.'],
 ['Natural vs edited','11/4','99/4','Natural walk','Edited board',[45,1],3,[[0,'Open'],[3,'Turn differs'],[4,'Paths split'],[5,'Revisit'],[34,'Left cut'],[70,'Right cut']],'The first different turn occurs at (45, 1, south) at offset 3. The last 17 departure poses are the same in both cases, reached 36 moves apart.']];
let current=0,xy;
function button(text,click,to){const b=document.createElement('button');b.textContent=text;b.onclick=click;get(to).append(b);return b}
function choose(i){current=i;const t=tests[i],both=data[t[1]].concat(data[t[2]]);
 Array.from(get('cases').children).forEach((b,j)=>b.setAttribute('aria-pressed',j===i));
 get('about').textContent=t[8];tick.max=Math.max(data[t[1]].length,data[t[2]].length)-1;tick.value=t[6];
 get('milestones').replaceChildren();t[7].forEach(([v,label])=>button(v+' · '+label,()=>{tick.value=v;draw()},'milestones'));draw()}
function draw(){const t=tests[current],n=Number(tick.value);get('clock').value=n+' / '+tick.max;
 const both=data[t[1]].slice(0,n+1).concat(data[t[2]].slice(0,n+1),[t[5],[43,-3],[46,3]]);
  const xs=both.map(q=>q[0]),ys=both.map(q=>q[1]),x0=Math.min(...xs),y0=Math.max(...ys),w=Math.max(...xs)-x0,h=y0-Math.min(...ys),s=Math.min(308/w,238/h);
 xy=([x,y])=>[180+(x-x0-w/2)*s,146+(y0-y-h/2)*s];

 let dots='';
 for(let x=x0;x<=x0+w;x++)for(let y=y0-h;y<=y0;y++){const pt=xy([x,y]);dots+='<circle cx="'+pt[0]+'" cy="'+pt[1]+'" r="1.6" fill="#dbe3e1"/>'}
 ['left','right'].forEach((id,j)=>{let seq=data[t[1+j]],end=seq.length-1,k=Math.min(n,end),v=seq[k],pos=xy(v),mark=xy(t[5]);
 const dir=('NESW'.indexOf(v[2])+((v[3]>=1&&v[3]<=4)?-1:1)+4)%4;
 const arrow='<path transform="translate('+pos.join(' ')+') rotate('+(dir*90)+')" d="M0 -6 V-18 M-5 -13 L0 -19 L5 -13" stroke="currentColor" fill="none" stroke-width="3"/>';
 const pts=seq.slice(0,k+1).map(q=>xy(q).join(',')).join(' '),side=t[3+j],turn=(v[3]>=1&&v[3]<=4)?'left':'right';
 get(id).innerHTML='<h3>'+side+' · '+end+'</h3><svg viewBox="0 0 360 290" role="img" aria-label="Trace to departure '+k+'">'+dots+'<polyline points="'+pts+'" fill="none" stroke="currentColor" stroke-linejoin="round" stroke-width="3" opacity=".65"/><rect x="'+(mark[0]-10)+'" y="'+(mark[1]-10)+'" width="20" height="20" stroke="#282f36" stroke-width="2" fill="none"/><circle cx="'+pos[0]+'" cy="'+pos[1]+'" r="7" fill="currentColor" stroke="white" stroke-width="1.7"/>'+(k==end?'':arrow)+'</svg><div class="state">('+v.slice(0,3).join(', ')+') · '+v[3]+' → '+turn+'<br><b>'+(k==end?'Cut at '+k:'Linked after '+k)+'</b></div>'});
 const a=data[t[1]][n],b=data[t[2]][n];get('explain').textContent=(!a||!b)?'Only the longer connection remains in view.':a[0]!=b[0]||a[1]!=b[1]?'The two positions differ at this departure.':a[3]!=b[3]?'Same position, different digits.':'The ant is at the same position and reads the same digit in both trials.'}
tests.forEach((t,i)=>button(t[0],()=>choose(i),'cases'));tick.oninput=draw;get('back').onclick=()=>{tick.stepDown();draw()};get('more').onclick=()=>{tick.stepUp();draw()};choose(0);
</script></html>"""
def rect(n):
    return f'<td style="background:hsl(172 49% {95-(n-34)*.37:.2f}%)">{n}</td>'
tab=''.join('<tr><th>'+str(a)+'</th>'+''.join(rect(grid[a,b])for b in [5,6,7,8,9,0])+'</tr>'for a in range(1,5))
bars=''
for n in [0,100,400,900,1600]:
    y=174-4*n**.5
    bars+=f'<path d="M54 {y}H824" stroke="#cbd6d5"/><text x="48" y="{y+5}" text-anchor="end" font-size="14">{n}</text>'
for k in [0,100,200,300,400]:
    bars+=f'<text x="{55+k*1.82}" y="197" text-anchor="middle" font-size="14">{k}</text>'
for k,v in sorted(hist.items()):
    h=4*v**.5
    bars+=f'<rect x="{54+k*1.82}" y="{174-h}" width="1.72" height="{h}" fill="#006f67"><title>{k} moves · {v} trials</title></rect>'
page=page.replace('__HIST__',bars).replace('__GRID__',tab).replace('__PATHS__',json.dumps(paths,separators=(',',':')))
path=p/'duration.html'
if '--write' in sys.argv:path.write_text(page)
assert path.read_text()==page

