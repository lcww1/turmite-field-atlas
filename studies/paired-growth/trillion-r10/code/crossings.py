"""Build the crossing inspector from recovered approaches and sampled departures."""
from pathlib import Path
import sys,json,csv
from collections import defaultdict
sys.path.insert(0,str(Path(__file__).resolve().parent))
from analysis import *
def render(d,html):
    starts=defaultdict(list);walks=defaultdict(list);edits=defaultdict(list)
    for r in read(d/'approaches.csv'):starts[int(r['side'])].append(r)
    for r in read(d/'windows.csv'):
        if int(r['before_next_expansion']):walks[int(r['side'])].append(r)
    for r in rows_mixed(d/'writes.csv'):
        if r['route']=='predicted':edits[r['side']].append(r)
    all_cases=[]
    for r in rows_mixed(d/'crossings.csv'):
        s=r['side']
        if r['verdict']!='PASS':continue
        p=starts[s]+walks[s];k=len(starts[s])
        check(k>=2 and len(walks[s])==r['gap'] and len(edits[s])==2,'viewer segment')
        data=[]
        for j,z in enumerate(p):
            check(int(z['t'])==r['start']+j-k,'trace clock')
            data.append([int(z[key]) for key in ('x','y','heading','read')]+[z['turn']])
        data.append([r['end_x'],r['end_y'],r['end_heading'],None,None])
        for a,b in zip(data,data[1:]):
            x,y,h,c,l=a;h=turn(h,l)
            check(word[c]==l and go(x,y,h)==tuple(b[:2]) and h==b[2],'trace transition')
        check([xy(w) for w in edits[s]]==[tuple(data[-3][:2]),tuple(data[k-2][:2])],'write points')
        all_cases.append(dict(side=s,t=r['start'],wait=r['wait'],inset=r['inset'],gap=r['gap'],across=r['across'],
                              down=r['down'],cells=r['observed_cells'],k=k,data=data,writes=edits[s]))
    with html.open('x') as f:f.write(page.replace('%%%CASES%%%',json.dumps(all_cases,separators=(',',':'))))
def rows_mixed(p):
    return [{k:(int(v) if v and v.lstrip('-').isdigit() else v) for k,v in r.items()} for r in read(p)]
page=r"""<!doctype html><html lang="en-GB"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>RLLLLRRRRR · Crossing inspector</title>
<style>
*{box-sizing:border-box}body{margin:0;font:16px/1.45 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;background:#fbfaf6;color:#142e38}main{width:min(1090px,92%);margin:auto;padding:24px 0}
header,footer,.section{display:flex;align-items:center;flex-wrap:wrap;gap:10px;justify-content:space-between}
header,footer{padding:10px 0;color:#285d56;border-bottom:1px solid #c3d4cb}
header,.kicker,dt{color:#235b54;text-transform:uppercase;font-size:12px;font-weight:700;letter-spacing:.1em}
h1{font:500 clamp(30px,4.2vw,49px)/1.15 Georgia,serif;margin:20px 0 10px;letter-spacing:-.02em}
p{margin:0 0 12px}a{color:inherit}select,button{font:inherit;font-size:14px;color:#143f3d;background:#fff;border:1px solid #b5c6bd;border-radius:6px;padding:7px 11px;cursor:pointer}
button:enabled:hover,select:hover{background:#e1ebe3}button:disabled{opacity:.44;cursor:default}
#play{background:#155d54;color:white;min-width:76px}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:5%;align-items:center}
canvas{display:block;max-width:500px;width:100%;margin:auto}
figcaption{display:flex;justify-content:center;gap:6px 16px;flex-wrap:wrap;font-size:13px;color:#435b5a}
figure{margin:0}i{display:inline-block;width:10px;height:10px;border-radius:50%;margin-right:5px}
#clock{font:580 clamp(22px,3.2vw,37px)/1.25 ui-monospace,monospace;letter-spacing:-.05em}
#phase{display:inline-block;border-radius:4px;background:#d9ebe5;color:#144e46;padding:4px 9px;font-size:14px;font-weight:600;margin-bottom:12px}
dl{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin:13px 0}
dd{margin:0;font-variant-numeric:tabular-nums;font-size:18px;font-weight:580}
input{width:100%;margin:8px 0;accent-color:#066f66;cursor:pointer}
nav{display:flex;gap:6px;flex-wrap:wrap;margin:4px 0 12px}
table{width:100%;font-variant-numeric:tabular-nums;border-collapse:collapse;font-size:14px}
td,th{text-align:left;border-bottom:1px solid #cdd9d0;padding:7px 4px;white-space:nowrap}th{font-weight:580;color:#42635b}
small,footer{display:block;font-size:14px;line-height:1.45;color:#42605e}small{margin-top:12px}
footer{border:0;border-top:1px solid #c3d4cb;margin-top:21px}
@media(max-width:730px){.grid{grid-template-columns:1fr;gap:14px}main{padding:10px 0}figure{max-width:380px;margin:auto;width:100%}table{font-size:12px}td,th{padding:5px 2px}#phase{margin-bottom:5px}}
</style></head><body><main>
<header><span>RLLLLRRRRR &nbsp; / &nbsp; Crossing inspector</span><a href="replay.html">All checkpoints ↗</a></header>
<div class="section"><h1 id="title"></h1><select id="case" aria-label="Select a completed crossing"></select></div>
<p id="lede"></p>
<div class="grid"><figure>
<canvas id="board" width="1000" height="1020" aria-label="Observed crossing path with the last part of the approach in orange and a magnified view of the head"></canvas>
<figcaption><span><i style="background:#b44b1b"></i>Approach</span><span><i style="background:#066e65"></i>Crossed</span><span><i style="background:#afc9c3"></i>Ahead</span><span><i style="background:#ac214b"></i>Write sites</span><span><i style="background:#102331"></i>Head</span></figcaption>
</figure>
<section><span id="phase"></span><div class="kicker">Completed moves</div><div id="clock"></div>
<dl><div><dt>Head</dt><dd id="head"></dd></div><div><dt>Next departure</dt><dd id="symbol"></dd></div></dl>
<input id="progress" type="range" min="0" step="1" aria-label="Move within the recorded segment">
<nav><button id="play">Play</button><button id="prev">−1</button><button id="next">+1</button><button id="approach">Approach</button><button id="write">2nd write</button></nav>
<nav><button id="entry">Entry</button><button id="corner">Corner</button><button id="finish">Landing</button></nav>
<div class="kicker">Writes on the route during the wait</div><table><thead><tr><th>Site</th><th>Departure clock</th><th>Colour</th></tr></thead><tbody id="writes"></tbody></table>
<small id="scope"></small></section></div>
<footer>East right, north up. The clock names the state just before a departure. The pale line shows the remaining observed path. <a href="dataset/crossings.csv">Crossing tests</a> · <a href="dataset/approaches.csv">Reconstructed approaches</a> · <a href="dataset/windows.csv">Recorded reads</a></footer>
</main>
<script>
const cases=%%%CASES%%%, get=id=>document.getElementById(id),write=(id,s)=>get(id).textContent=s,fmt=n=>n.toLocaleString('en-GB'),pt=(x,y)=>'('+x+', '+y+')';
const g=get('board').getContext('2d'),head=['north','east','south','west'];
g.scale(2,2);
let q,i,end,k,c,timer=null;
function stop(){clearInterval(timer);timer=null;write('play','Play')}
function label(x,y,s,color='#355958',size=13,align='left'){g.fillStyle=color;g.textAlign=align;g.font=size+'px system-ui';g.fillText(s,x,y)}
function path(a,b,color,width,x,y){
 if(b<=a)return;g.beginPath();g.strokeStyle=color;g.lineWidth=width;g.lineCap='round';g.lineJoin='round';
 for(let j=a;j<=b;j++){const [p,r]=q.data[j];g.lineTo(x(p),y(r))}g.stroke()
}
function dot(x,y,r,color){g.beginPath();g.fillStyle=color;g.arc(x,y,r,0,Math.PI*2);g.fill()}
function paint(x,y,d){
 path(k,end,'#afc9c3',d,x,y);path(0,k,'#e7c8b1',d,x,y);path(0,Math.min(i,k),'#b44b1b',d,x,y);path(k,i,'#066e65',d,x,y);
 for(const w of q.writes){dot(x(w.x),y(w.y),d+3,'#ac214b');dot(x(w.x),y(w.y),d+.8,'#fff')}
 const [a,b,h]=q.data[i];g.save();g.translate(x(a),y(b));g.rotate(Math.PI*h/2);
 g.beginPath();g.moveTo(0,-d-6);g.lineTo(d+3,d+4);g.lineTo(0,d+1);g.lineTo(-d-3,d+4);g.closePath();g.fillStyle='#102331';g.strokeStyle='#fff';g.lineWidth=2;g.stroke();g.fill();g.restore()
}

function draw(){
 const [px,py]=q.data[i],v=413/q.side,X=x=>248+(x-q.inset-.5)*v,Y=y=>256-(y+.5)*v;
 g.clearRect(0,0,500,510);
 g.fillStyle='#edf1e9';g.fillRect(X(q.data[k][0]),Y(q.data[k][1]),(q.side+1-2*q.inset)*v,q.side*v);
 paint(X,Y,3);
 label(X(q.data[k][0]),Y(q.data[k][1])-19,'Entry · '+pt(...q.data[k]));
 label(X(q.data[end][0]),Y(q.data[end][1])+28,'Landing · '+pt(...q.data[end]),'#355958',13,'right');
 const x=203,y=261;
 g.save();g.fillStyle='#fffffc';g.fillRect(x-112,y-112,224,224);g.beginPath();g.rect(x-112,y-112,224,224);g.clip();
 for(let h=-5;h<=5;h++)for(let j=-5;j<=5;j++)dot(x+20*h,y+20*j,1.25,'#b7cbc2');
 paint(a=>x+(a-px)*20,b=>y-(b-py)*20,5);g.restore();
 label(x,y-124,'Around the head · 11 × 11','#355958',14,'center');
 label(x,y+140,pt(px,py)+' · '+head[q.data[i][2]],'#142d38',15,'center')
}
function seek(j){
 i=Math.max(0,Math.min(j,end));const [x,y,h,v,l]=q.data[i],d=i-k;
 get('progress').value=i;get('prev').disabled=i===0;get('next').disabled=i===end;
 write('phase',i===end?'First landing on side '+(q.side+1):i===k-2?'Second write':i<k?'Approach · '+(-d)+' moves to entry':i===k?'First landing on side '+q.side:(i<c?'Across':i<c+4?'Corner':'Down')+' · '+d+' / '+q.gap);
 write('clock',fmt(q.t+d));write('head',pt(x,y)+' '+head[h]);write('symbol',v===null?'End of crossing':v+' → '+((v+1)%10)+', '+(l==='L'?'left':'right'));
 draw();if(i===end)stop()
}
function choose(side){
 stop();q=cases.find(z=>z.side===side)||cases[0];k=q.k;end=q.data.length-1;c=k+4*q.across;
 get('case').value=q.side;get('progress').max=end;
 write('title','Side '+q.side+' → '+(q.side+1)+' in '+q.gap+' moves');
 write('lede','During the '+fmt(q.wait)+'-move wait, the ant wrote exactly once to each of two sites on the '+q.cells+'-site route. The observed inset was '+q.inset+'.');
 get('writes').innerHTML=q.writes.map(w=>'<tr><td>'+pt(w.x,w.y)+'</td><td>'+fmt(w.last_departure)+'</td><td>'+w.before+' → '+w.after+'</td></tr>').join('');
 write('scope','The slider starts '+k+' moves before entry, reconstructed backwards from the saved landing. The first write was earlier. The crossing uses the recorded reads and has '+q.across+' across blocks and '+q.down+' down blocks.');
 seek(k-2)
}
for(const item of cases){const z=document.createElement('option');z.textContent='Side '+item.side+' → '+(item.side+1);z.value=item.side;get('case').appendChild(z)}
get('case').onchange=e=>{choose(+e.target.value);location.hash=q.side};
window.onhashchange=()=>choose(+location.hash.slice(1));
get('progress').oninput=e=>{stop();seek(+e.target.value)};
for(const [id,n] of Object.entries({prev:()=>i-1,next:()=>i+1,approach:()=>0,write:()=>k-2,entry:()=>k,corner:()=>c,finish:()=>end})){
 get(id).onclick=()=>{stop();seek(n())}
}
get('play').onclick=()=>{if(timer){stop();return}if(i===end)seek(0);write('play','Pause');timer=setInterval(()=>seek(i+1),34)};
choose(+location.hash.slice(1));
</script></body></html>"""
if __name__=='__main__':render(*map(Path,sys.argv[1:3]))
