"""Generate a standalone view of the saved physical waits."""
import pathlib,json,csv
with open('home-waits.csv') as fp:
    data=[[int(x[k]) for k in ('even','elapsed','to_first','between_homes','after_last','northbound_crossings','closed')] for x in csv.DictReader(fp)]
html="""<!doctype html><html lang="en-GB"><meta charset="utf-8"><title>RLLLLRRRRR · Waiting for a crossing</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
*{box-sizing:border-box}body{background:#fbfaf6;color:#183542;font:16px/1.5 system-ui,sans-serif;margin:0}main{max-width:1020px;width:92%;margin:25px auto}
header{border-bottom:1px solid #abc3bd;padding:8px 0}header,dt{font-size:12px;font-weight:700;letter-spacing:.09em;color:#275951;text-transform:uppercase}
h1{font:500 clamp(30px,4.6vw,48px)/1.15 Georgia;margin:20px 0 12px}
p{max-width:850px;margin:10px 0 16px}.key{display:flex;flex-wrap:wrap;gap:16px;align-items:center;font-size:14px}i{font-style:normal;font-size:20px}svg{width:100%;display:block;touch-action:pan-y}
label{font-weight:650}input{width:100%;accent-color:#026555;cursor:pointer}
nav{display:flex;gap:6px;align-items:center;flex-wrap:wrap}button{border:1px solid #adbfbb;background:white;color:inherit;padding:6px 10px;border-radius:5px;cursor:pointer}
button:hover{background:#e1eee7}dl{display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px}dd{margin:0;font:500 clamp(17px,2.4vw,26px)/1.4 ui-monospace,monospace;letter-spacing:-.045em}
#selected{margin:12px 0 8px;font-weight:640;font-variant-numeric:tabular-nums}small{font-size:14px;color:#446266}a{color:inherit}footer{margin:18px 0;padding:12px 0;border-top:1px solid #c0d3cd;font-size:14px}
@media(max-width:640px){dl{grid-template-columns:1fr;gap:7px}.key{gap:4px 12px}svg{min-height:174px}main{margin:10px auto}}
</style>
<main><header>RLLLLRRRRR &nbsp; / &nbsp; Ryzen evidence through 10¹² moves</header>
<h1>What happens between expansions?</h1>
<p>Every completed wait starting on side 4k + 2 has exactly one visit home. Every completed wait starting on side 4k contains at least one full circuit between visits home. Here home means (0, 0) facing north.</p>
<div class="key"><span><i style="color:#006a61">●</i> Starting side 4k</span><span><i style="color:#b34317">◆</i> Starting side 4k + 2</span><span>△ Side 152 · lower bound</span></div>
<svg viewBox="0 0 910 312" id="graph" role="img" aria-label="Wait in moves on a log scale versus starting even side. Select a point using the controls below."></svg>
<label for="slider">Select a starting side</label><input id="slider" type="range" min="2" max="152" value="148" step="2">
<nav><button data-e="28">28</button><button data-e="60">60</button><button data-e="96">96</button><button data-e="128">128</button><button data-e="148">148</button><button data-e="150">150</button><button data-e="152">152 · open</button></nav>
<div id="selected" aria-live="polite"></div>
<dl><div><dt>To first home</dt><dd id="in"></dd></div><div><dt>Between homes</dt><dd id="loops"></dd></div><div><dt id="outtitle">To next side</dt><dd id="out"></dd></div></dl>
<p id="flux"></p>
<small>The chart uses a logarithmic scale. Each point represents the whole wait from an even side to the next odd side. The side 152 observation stops at the cutoff. The wait remains open. The middle interval counts all moves between the first and last observed visits home. The northbound count includes every x on the horizontal line y = −½.</small>
<footer><a href="index.html">Study</a> · <a href="home-waits.csv">Waiting times</a> · <a href="crossing-tours.csv">Expansion circuits</a> · <a href="contact.csv">First contacts</a></footer>
</main>
<script>
const rows=__ROWS__,$=id=>document.getElementById(id),fmt=t=>t.toLocaleString('en-GB'),put=(id,t)=>$(id).textContent=t,graph=$('graph');
const X=e=>72+(e-2)*5.38,Y=t=>261-Math.log10(t)*19;
let base='';
function label(x,y,t,a='middle'){base+='<text x="'+x+'" y="'+y+'" text-anchor="'+a+'" font-size="14" fill="#35555b">'+t+'</text>'}
label(10,17,'Moves','start');
for(let [j,t] of ['1','100','10k','1M','100M','10B','1T'].entries()){
 const y=Y(100**j);base+='<path d="M63 '+y+'H892" stroke="#cfdbd6"/>';label(52,y+5,t,'end')
}
for(const e of [2,16,32,48,64,80,96,112,128,144,152])label(X(e),281,e);
label(472,306,'Even side at the start of the wait');
for(const [e,w,a,m,b,u,closed] of rows){
 const x=X(e),y=Y(w);let mark=closed?(e%4===0?'<circle r="4.6" fill="#006a61"/>':'<path d="M0 -5L5 0L0 5L-5 0Z" fill="#b34317"/>'):'<path d="M0 -6L6 5L-6 5Z" fill="#fff" stroke="#006a61" stroke-width="2"/>';
 base+='<g transform="translate('+x+','+y+')"><title>Side '+e+' · '+fmt(w)+' moves</title>'+mark+'</g>'
}
function select(e){
 const [s,t,a,m,b,u,closed]=rows[e/2-1];$('slider').value=s;
 graph.innerHTML=base+'<circle cx="'+X(s)+'" cy="'+Y(t)+'" r="9" fill="none" stroke="#163245" stroke-width="2"/>';
 put('selected','Side '+s+(closed?' → '+(s+1):' · still waiting')+' · '+fmt(t)+' moves'+(closed?'':' so far'));
 put('in',fmt(a));put('loops',fmt(m));put('out',fmt(b));put('outtitle',closed?'To next side':'To cutoff');
 put('flux',m?fmt(u)+' northbound crossings in the middle interval, averaging '+(m/u).toFixed(5)+' moves per crossing.':'Exactly one visit home. The next circuit reached the next odd side.');
}
$('slider').oninput=e=>select(+e.target.value);
for(const btn of document.querySelectorAll('button'))btn.onclick=()=>select(+btn.dataset.e);
graph.onclick=ev=>{const p=new DOMPoint(ev.clientX,ev.clientY).matrixTransform(graph.getScreenCTM().inverse());select(Math.max(2,Math.min(152,2+2*Math.round((p.x-72)/10.76))))};
select(148)
</script></html>"""
with open('waits.html','x') as out:out.write(html.replace('__ROWS__',json.dumps(data,separators=(',',':'))))
