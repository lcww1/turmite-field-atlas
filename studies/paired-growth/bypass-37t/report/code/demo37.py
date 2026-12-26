"""Render the four controlled routes and the complete subset table offline."""
from pathlib import Path
import json,sys
from html import escape
P=Path('report')
sys.path.insert(0,str(P/'examples'))
import bypass37 as f
def graph(a):
    z=f.loop(a,f.H)
    path=z[206:z.index((47,2,1))+1]
    f.need(path[0]==f.T)
    def point(x,y,*_):return 56+100*(x-43),42+88*(4-y)
    svg=['<svg role="img" aria-label="Frozen route from the timing site at 43,1 to 47,2. Numbers give departure offsets." viewBox="0 0 510 372">']
    for j in range(1,5):
        y=point(43,j)[1]
        svg.append(f'<path stroke="#d6ded4" d="M42 {y}H470"/><text x="15" y="{y+6}">{j}</text>')
    for i in range(43,48):
        x=point(i,0)[0]
        svg.append(f'<path stroke="#d6ded4" d="M{x} 20V329"/><text x="{x}" y="354">{i}</text>')
    pts=' '.join('%s,%s'%point(*p)for p in path)
    svg.append(f'<polyline fill="none" points="{pts}" stroke="#216865" stroke-linejoin="round" stroke-width="5"/>')
    for i,j in {(x,y)for x,y,h in path}|{(45,1)}:
        x,y=point(i,j);times=[str(k)for k,v in enumerate(path) if v[:2]==(i,j)]
        tint='#a94227'if (i,j)==(45,1)else '#173e42'
        if times:
            svg.append(f'<rect x="{x-26}" y="{y-15}" width="52" height="30" rx="14" fill="{tint}"/><text x="{x}" y="{y+5}" fill="white">{", ".join(times)}</text>')
        else:svg.append(f'<circle cx="{x}" cy="{y}" r="15" fill="none" stroke="{tint}" stroke-dasharray="3 2"/>')
    svg.append('<text x="256" y="281" fill="#a94227">Gate</text></svg>')
    return ''.join(svg)
css="""
.picker{display:flex;flex-wrap:wrap;gap:.5em;padding:.4em 0}
.picker button,.picker label{font:inherit;background:#fffaf1;border:1px solid #9cafa9;border-radius:.4rem;padding:.4em .68em;color:#193f42;cursor:pointer}
.picker button[aria-pressed=true],.picker label:has(input:checked){background:#154648;color:white}
.picker input{accent-color:#af472a;width:1.05em;height:1.05em;vertical-align:middle}
.study{display:grid;grid-template-columns:1.1fr 1fr;align-items:center;gap:1.3rem;padding:1rem 0}
.study svg{font:600 16px system-ui;text-anchor:middle;max-width:510px}
.study h3{margin:.1em 0;font-weight:600}.study p{margin:.7em 0}
.chip{display:inline-block;font:600 .88rem ui-monospace,monospace;background:#deeae3;border-radius:.24rem;padding:.24em .6em;margin:.15em .27em .2em 0}
#number{margin-top:.35em}#chips{min-height:3em}
@media(max-width:670px){.study{display:block}.study svg{margin:1rem auto}main{padding:2em 5vw}}
"""
js="""
const arms=[...document.querySelectorAll('#arms button')],readers=[...document.querySelectorAll('#masks input')];
function select(i){
  arms.forEach((b,k)=>{b.setAttribute('aria-pressed',String(i===k));document.getElementById('route'+k).hidden=k!==i})
}
arms.forEach((b,i)=>b.addEventListener('click',()=>select(i)));
function show(){
  const r=data[readers.map(x=>x.checked?'1':'0').join('')];
  document.getElementById('number').textContent=r.histories+' '+(r.histories===1?'history':'histories')+' · '+r.assignments+' digit '+(r.assignments===1?'choice':'choices');
  document.getElementById('chips').replaceChildren(...r.survivors.split(' ').map(s=>{const b=document.createElement('span');b.className='chip';b.textContent=s.replaceAll('-','∅');return b}))
}
readers.forEach(x=>x.addEventListener('change',show));select(0);show();
"""
def demo():
    a,w=f.load();rows=f.arms(a,w);tables=f.table(f.earlier()[1])
    text=['Both new left turns divert the walker. Neither gate is read. The western target comes 319 moves after the first timing site.',
    'The upper gate is read after four moves. A second visit to (45,2) then reads 1 instead of 0. With writes the walker misses W and returns home early.',
    'The upper gate is read after twelve moves. A second visit to (46,2) then reads 1 instead of 0. With writes the western read shifts to offset 351.',
    'The upper gate returns at offset 4. Both replays agree on the western read at 315 and the second timing site at 831. This arm is a control with no claim of reachability.']
    names=['Measured','Suppress 45','Suppress 46','Suppress both']
    buttons=''.join(f'<button type="button">{n}</button>'for n in names)
    routes=[]
    for k,(r,name,note)in enumerate(zip(rows,names,text)):
        msg='Frozen and written routes agree.'if r['same']else 'First different position at trip offset '+str(r['mismatch'])+'.'
        hidden=' hidden'if k else ''
        routes.append(f'<section id="route{k}"{hidden}><div class="study">{graph(f.change(w,k,0))}<div><h3>{name}</h3><big>{r["written"]:,} moves</big><p>{note}</p><small>FROZEN TRIP · {r["frozen"]:,} MOVES</small><p>{msg}</p></div></div></section>')
    boxes=''.join(f'<label><input type="checkbox"{" checked" if k<2 else ""}> {name}</label>'for k,name in enumerate(['Timing (43, 1)','Timing (43, −2)','Gate (45, 1)','Gate (45, −2)']))
    body=f"""<h2>Why the gate was missed</h2>
<p>On a 404-move preparation trip, both columns changed from right to left at rows 2 and −3. Suppress either change by starting the two cells in its column at 9 instead of 0. Both read right on the preparation trip. The resulting digits are different on the later trip.</p>
<div class="picker" id="arms">{buttons}</div>{''.join(routes)}
<p><small>LOCAL FROZEN ROUTE</small> · Numbers on the lattice give offsets from (43, 1, S). A cell with two numbers is visited twice. The trip length above uses actual writes. The complete trip starts 206 moves before the first timing read.</p>
<h2>What can the path tell us?</h2><p>Choose which sites have been read since 36 trillion. The initial selection shows the two observed timing reads. Other subsets test the logic. Some cannot occur on a complete trip.</p>
<div class="picker" id="masks">{boxes}</div><div aria-live="polite"><big id="number"></big><div id="chips"></div></div>
<p>Each pair shows the targets on the home circuit during two groups of states on the earlier 348-move trip. C is the centre, W the western target, CW both and ∅ neither. The count uses the observed path alone and independent starting digits. Requiring symmetry at a return home rules out the mixed-gate answer CW/CW.</p>"""
    return body,'<script>const data='+json.dumps(tables,separators=(',',':'))+';'+js+'</script>'
def save(path,page):
    if '--check'in sys.argv:f.need(path.read_text()==page,str(path))
    else:path.write_text(page)
def main():
    body,script=demo()
    html=f"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Two reads and a bypass</title><style>{(P/'reader.css').read_text()}{css}</style>
<main><div class="top">RLLLLRRRRR · LIAM WELSH · 36–37 TRILLION</div><h1>Two reads and a bypass</h1>
<p class="intro">The western trip removed seven of ten possible histories. It took a route around both gates, so three remained compatible with the observed path.</p>
{body}<footer><a href="README.md">Run the witnesses</a> · <a href="previous.html">Earlier histories</a> · Slow-grower census by Tim McNamara</footer></main>{script}</html>"""
    save(P/'examples/index.html',html)
    return body,script
if __name__=='__main__':main()
