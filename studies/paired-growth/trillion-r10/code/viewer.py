"""Build a self-contained map. Every frame corresponds to a saved physical state."""
from pathlib import Path
import sys,json
sys.path.insert(0,str(Path(__file__).resolve().parent))
from audit import *
def viewer(d,src,raw,out):
    summary=json.loads((d/'summary.json').read_text())
    e={r['side']:r for r in rows(src/'events.csv') if r['side']>=147}
    paths={};frames=[];first={};old=set()
    r=rows(src/'samples.csv')[-1];f=decode(r,load_bytes(src,r))
    visited0=set(f)|{xy(r)}
    final=summary['final'];last=final['clock'];east=final['east'];west=final['west']
    south=final['south'];north=final['north']
    def frame(r,g):
        seen=set(g)|{xy(r)}
        active={p for p,(n,t) in g.items() if n>f.get(p,(0,-1))[0]}|{xy(r)}
        check(set(first)<=active and active|visited0==seen,'activity')
        for pt in active:first.setdefault(pt,len(frames))
        s=r['side']
        route={}
        if s%2==0:
            if s not in paths:
                paths[s]=list(predicted(s+1)[2])
            route=predicted(s+1)[2]
        bad=[p for p,c in route.items() if g.get(p,(0,-1))[0]%10!=c]
        changed=[p for p in route if g.get(p,(0,-1))[1]>=e[s]['t']]
        writes=0
        if route:
            fg=bases[s]
            writes=sum(g.get(p,(0,))[0]-fg.get(p,(0,))[0] for p in route)
        distances={}
        if len(bad)==1:
            tx,ty=bad[0];tracked={p for p,(_,t) in g.items() if t>=max(e[s]['t'],100*B)}|{xy(r)}
            distances={pt:abs(pt[0]-tx)+abs(pt[1]-ty) for pt in tracked}
        z=min(distances.values()) if distances else None
        frames.append(dict(t=r['t'],s=s,u=e[s]['t'],x=r['x'],y=r['y'],h=r['heading'],occupied=len(active),
                           visited=len(seen),missing=bad[:8],ready=len(route)-len(bad),touched=changed[:8],writes=writes,
                           distance=z,near=sorted(k for k,v in distances.items() if v==z)))
    bases={148:decode(e[148],load_bytes(src,e[148]))}
    frame(r,f)
    for p in sorted((raw/'chunks').glob('b[0-9][0-9][0-9][0-9]')):
        if frames[-1]['t']==last:break
        for event in rows(p/'events.csv'):
            s=event['side'];e[s]=event
            if s%2==0:bases[s]=decode(event,load_bytes(p,event))
        b=rows(p/'samples.csv')[-1];g=decode(b,load_bytes(p,b))
        frame(b,g)
    field=[[x,y,int((x,y) in visited0),first.get((x,y),-1)] for x,y in sorted(set(first)|visited0)]
    check(frames[-1]['t']==last and len(frames)==summary['chunks']+1,'viewer coverage')
    pairs=[{k:r[k] for k in 'side wait start gap inset observed_writes verdict'.split()} for r in read(d/'crossings.csv')]
    data=dict(frames=frames,field=field,box=[west,east,south,north],paths=paths,pairs=pairs,summary=summary)
    with out.open('x') as result:result.write(html.replace('%%%DATA%%%',json.dumps(data,separators=(',',':'))))
html=r"""<!doctype html><html lang="en-GB"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RLLLLRRRRR · Where the ant went</title>
<style>
*{box-sizing:border-box}body{font:16px/1.5 -apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif;background:#fbfaf6;color:#142e38;margin:0}
main{width:min(1100px,92%);margin:0 auto;padding:25px 0 40px}header,footer{display:flex;gap:.8em;justify-content:space-between;flex-wrap:wrap;padding:10px 0;color:#225650}
header,.tag,dt{font-weight:700;letter-spacing:.105em;text-transform:uppercase;font-size:12px}
header{border-bottom:1px solid #bdcfc7}h1{font:500 clamp(30px,4.4vw,53px)/1.16 Georgia,serif;letter-spacing:-.025em;margin:21px 0 10px}h2{font:500 26px Georgia,serif}
p{margin:.5em 0 .8em}.lede{max-width:840px;font-size:17px}.cols{display:grid;grid-template-columns:1.04fr 1fr;gap:5%;align-items:center}
figure{margin:0;max-width:100%}canvas{display:block;width:100%;max-width:510px;aspect-ratio:1/1.07;margin:auto;touch-action:pan-y}
section{min-width:0}footer,small,figcaption{font-size:14px;line-height:1.45;color:#426061}footer{border-top:1px solid #bdcfc7;margin-top:22px}a{color:inherit}
.legend{display:flex;gap:6px 16px;justify-content:center;flex-wrap:wrap;font-size:13px}.legend i{margin-right:5px;width:10px;height:10px;display:inline-block;border-radius:2px}
.tag,dt{color:#335e59}.num,dd,table,#pointer{font-variant-numeric:tabular-nums}.num{font:550 clamp(26px,3.3vw,42px)/1.3 ui-monospace,monospace;letter-spacing:-.06em}
input{width:100%;accent-color:#066f66;cursor:pointer;margin:12px 0 3px}
nav{display:flex;flex-wrap:wrap;gap:7px;align-items:center;margin:5px 0 18px}button{background:#fff;border:1px solid #adbfba;border-radius:6px;padding:8px 12px;font-size:14px;color:inherit;cursor:pointer}
button:hover{background:#dfeae5}button:disabled{opacity:.4;cursor:default}#end{background:#155d54;color:white;border-color:#155d54}
dl{display:grid;grid-template-columns:1fr 1fr;gap:12px 8px;margin:12px 0 18px}dd{margin:1px 0 0;font-size:18px;font-weight:580}
.note{border-left:3px solid #bd561c;background:#f6eee3;padding:12px 16px;margin-bottom:15px}.note strong{color:#8a390f}.note p{margin:5px 0 0}
#pointer{display:block;min-height:25px;text-align:center;margin-top:8px}#curve{display:block;width:100%;height:50px;margin-top:8px;overflow:visible}
table{border-collapse:collapse;width:100%;text-align:right;font-size:14px}td,th{padding:6px 9px;border-bottom:1px solid #cfdbd7;white-space:nowrap}th{color:#335e59}
@media(max-width:760px){.cols{grid-template-columns:1fr;gap:12px}figure{max-width:420px;width:100%;margin:auto}header{font-size:10px}main{padding:10px 0 25px}.lede{font-size:16px}dl{gap:6px}dd{font-size:16px}#pointer{font-size:12px}}
</style></head>
<body><main><header><span>RLLLLRRRRR &nbsp; / &nbsp; Ryzen replay</span><span>14 December 2026</span></header>
<h1 id="title"></h1><p class="lede" id="intro"></p>
<div class="cols"><figure>
<canvas id="map" width="1020" height="1092" aria-label="Visited sites and cumulative activity after the restart, with east to the right and north up"></canvas>
<figcaption><div class="legend"><span><i style="background:#d1dbd8"></i>Visited before restart</span><span><i style="background:#0b726b"></i>Active since restart</span><span><i style="background:#dd7e24"></i>Predicted route</span><span><i style="background:#a92340;border-radius:50%"></i>Missing colour</span><span><i style="background:#172438;border-radius:50%"></i>Head</span></div>
<small id="pointer">Point to a cell to inspect its history.</small></figcaption></figure>
<section><div class="tag">Completed moves</div><div id="clock" class="num"></div>
<svg viewBox="0 0 400 50" id="curve" role="img" aria-label="Number of distinct sites occupied since restart at each checkpoint" preserveAspectRatio="none"><path id="area" fill="#dfece5"/><path id="line" stroke="#156b62" stroke-width="1.8" fill="none"/><path id="tick" stroke="#172438" stroke-width="1.7"/></svg>
<input type="range" id="range" aria-label="Choose the replay checkpoint" min="0" step="1">
<nav><button id="start">100 billion</button><button id="prev" aria-label="Previous checkpoint">−10B</button><button id="next" aria-label="Next checkpoint">+10B</button><button id="end">Final state</button></nav>
<dl><div><dt>Side</dt><dd id="side"></dd></div><div><dt>Head</dt><dd id="pose"></dd></div><div><dt>Active since restart</dt><dd id="active"></dd></div><div><dt>Visited since blank</dt><dd id="visited"></dd></div><div style="grid-column:1/-1"><dt>Moves since this side first appeared</dt><dd id="age"></dd></div></dl>
<div class="note"><strong id="forecast"></strong><p id="detail"></p></div>
<small>The map and curve count every site occupied from move 100 billion to the selected clock, including the current head. Each step selects a saved checkpoint. The orange route assumes inset 10.</small>
</section></div>
<section id="list" hidden><h2>New crossing tests</h2><div style="overflow:auto"><table><thead><tr><th>Replay</th><th>First landing</th><th>Prior wait</th><th>Gap</th><th>Inset</th><th>Writes</th><th>Result</th></tr></thead><tbody id="body"></tbody></table></div></section>
<footer><span>East right, north up. Each cell retains its original coordinates.</span><span><a href="crossings.html">Step through a crossing</a> &nbsp; <a href="index.html">Report</a> &nbsp; <a href="dataset/checkpoints.csv">Checkpoints</a></span></footer>
</main><script>
const data=%%%DATA%%%, F=data.frames, last=F.length-1, $=id=>document.getElementById(id),write=(id,t)=>$(id).textContent=t,fmt=v=>Number(v).toLocaleString("en-GB"),pt=(x,y)=>"("+x+", "+y+")",pair=p=>pt(...p);
const head=["north","east","south","west"],cv=$('map'),g=cv.getContext('2d'), [w,e,s,n]=data.box, u=Math.min(435/(e-w+5),466/(n-s+5)),X=x=>255+(x-(e+w)/2)*u,Y=y=>273-(y-(n+s)/2)*u;
const field=new Map(data.field.map(c=>[pt(c[0],c[1]),c]));
const T=data.summary;let i=last;
write('title',T.first_arrivals===0?"Still on side 148 at "+(T.horizon===1e12?"one trillion moves":fmt(T.horizon)+" moves"):"From side 148 to side "+T.final.side);
write('intro',T.first_arrivals===0?"No new crossing occurred. The ant left the predicted route alone throughout the extension. The previous 58 crossings remain the last completed tests.":T.completed_pairs+" new pairs completed. "+(T.verdicts.PASS||0)+" passed all tests for two writes, inset 10 and the exact crossing. Select a pair in the table to step through it.");
g.scale(2,2);
function dot(x,y,r,colour,fill){g.beginPath();g.arc(X(x),Y(y),r,0,Math.PI*2);g.fillStyle=fill;g.fill();g.strokeStyle=colour;g.lineWidth=2;g.stroke()}
function label(x,y,t,color,align='center'){g.fillStyle=color;g.textAlign=align;g.fillText(t,x,y)}
function square(x,y,col){g.fillStyle=col;g.fillRect(X(x)-u/2,Y(y)-u/2,u+.14,u+.14)}

function draw(t){
 g.clearRect(0,0,510,546);g.font='13px system-ui';const axis='#456662';
 const route=data.paths[t.s]||[];
 for(const [x,y,v,k] of data.field){
   if(k>=0&&k<=i)square(x,y,'#0b726b');
   else if(v)square(x,y,'#d1dbd8');
 }
 for(const [x,y] of route)square(x,y,'#dd7e24');
 for(const [x,y] of t.touched)dot(x,y,5,'#84420e','#fff8e5');
 for(const [x,y] of t.missing)dot(x,y,5,'#a92340','#a92340');
 dot(t.x,t.y,4,'white','#172438');
 if(t.missing.length===1){
   const [tx,ty]=t.missing[0];
   const k=t.near[0];
   if(k&&t.distance>0){
     g.strokeStyle='#a92340';g.lineWidth=1.3;g.setLineDash([3,4]);g.beginPath();
     g.moveTo(X(tx),Y(ty));g.lineTo(X(tx),Y(k[1]));g.lineTo(X(k[0]),Y(k[1]));g.stroke();g.setLineDash([]);
     if(k[0]!==t.x||k[1]!==t.y)dot(...k,3,'#a92340','#fff');
   }
   label(X(tx),Y(ty)-15,pair([tx,ty])+' · required write','#981938','left');
 }
 if(t.touched.length===1){const [x,y]=t.touched[0];label(X(x),Y(y)+25,'First write · '+pt(x,y),'#84420e','right')}
 g.font='12px ui-monospace,monospace';
 label(X(0),Y(s)+23,'x = 0',axis);
 label(X(w)-9,Y(0)+4,'0',axis,'right');
 label(X(e)+14,Y(n)+4,'+'+n,axis,'left');
 label(X(e)+14,Y(s)+4,String(s),axis,'left');
}
function seek(k){
 i=Math.min(last,Math.max(0,k));const t=F[i];$('range').value=i;
 $('tick').setAttribute("d","M"+400*i/last+" 1v48");
 for(const id of ['start','prev'])$(id).disabled=i===0;
 for(const id of ['end','next'])$(id).disabled=i===last;
 write('clock',fmt(t.t));write('side',t.s);write('active',fmt(t.occupied));write('visited',fmt(t.visited));write('pose',pt(t.x,t.y)+' '+head[t.h]);write('age',fmt(t.t-t.u));
 if(t.s%2===0){
   write('forecast','Waiting for side '+(t.s+1));
   let msg=t.ready+' of '+data.paths[t.s].length+' first reads match. '+fmt(t.writes)+' route write'+(t.writes===1?'':'s')+' since side '+t.s+'.';
   if(t.missing.length===1)msg+=' The closest site occupied since '+(t.u>1e11?'side '+t.s:'restart')+' is '+t.distance+' lattice steps from '+pair(t.missing[0])+'. The dashed guide marks the distance.';
   write('detail',msg);
 }else{write('forecast','Side '+t.s+' reached');write('detail','The next even side had not appeared at this clock.')}
 draw(t);
}
$('range').max=last;$('range').oninput=ev=>seek(+ev.target.value);
$('start').onclick=()=>seek(0);$('end').onclick=()=>seek(last);$('prev').onclick=()=>seek(i-1);$('next').onclick=()=>seek(i+1);
const routeLine=F.map((t,j)=>(j?'L':'M')+400*j/last+' '+(47-43*t.occupied/F[last].occupied)).join(' ');
$('line').setAttribute('d',routeLine);$('area').setAttribute('d',routeLine+' L400 48 H0 Z');
function inspect(ev){
 const rect=cv.getBoundingClientRect(),x=Math.round((510*(ev.clientX-rect.left)/rect.width-255)/u+(e+w)/2),y=Math.round((273-546*(ev.clientY-rect.top)/rect.height)/u+(n+s)/2);
 const c=field.get(pt(x,y)),k=c?c[3]:-1;
 let msg=c&&c[2]?'Already visited by 100 billion':'Unvisited';
 if(k>=0&&k<=i)msg=k?'First active in the interval ending at '+fmt(F[k].t):'At the restart position';
 write('pointer',pt(x,y)+' · '+msg);
}
cv.onpointermove=inspect;cv.onclick=inspect;cv.onpointerleave=()=>write('pointer','Point to a cell to inspect its history.');
for(const row of data.pairs){
 $('list').hidden=false;const tr=document.createElement('tr');
 for(const k of ['side','start','wait','gap','inset','observed_writes','verdict']){
  const el=document.createElement('td');el.textContent=row[k]?(k==='verdict'?row[k]:fmt(row[k])):'—';if(k==='side'){const link=document.createElement('a');link.href='crossings.html#'+row[k];link.textContent=row[k]+' → '+(+row[k]+1);el.textContent='';el.appendChild(link)}tr.appendChild(el);
 }
 $('body').appendChild(tr)
}
seek(last);
</script></body></html>"""
if __name__=='__main__':viewer(*map(Path,sys.argv[1:5]))
