"""Regenerate the optional HTML reading copy with Python Markdown."""
from pathlib import Path
import json, re
import markdown
from audit import unit, U, V

def panel():
    paths = {}
    for profile,name in [(U,'U'),(V,'V')]:
        path = [[i+min(0,5-k),i+min(k,5),k,h,c] for i,k,h,c in unit(profile,0)]
        assert len({tuple(p[:2]) for p in path})==20
        for a,b in zip(path,path[1:]):
            h=(a[3]+(-1 if a[4]==0 else 1))%4
            dx,dy=[(1,0),(0,1),(-1,0),(0,-1)][h]
            assert (a[0]+dx,a[1]+dy,h)==(b[0],b[1],b[3])
        paths[name]=path
    return '''<section id="demo"><div class="kicker">Interactive proof example</div>
<h3>One more layer</h3>
<p>Each column shows one lane. Read down the two rows to see the old and new fronts. The gold outline marks the next departure.</p>
<button id="u" type="button">U crossing</button>
<button id="v" type="button">V crossing</button>
<svg id="trace" role="img" viewBox="0 0 600 161" style="width:100%;display:block;margin:.6rem 0" aria-label="Ten lanes of two colours"></svg>
<label for="clock" id="status"></label><input id="clock" type="range" min="0" max="20" value="8">
<button id="start">Start</button><button id="back">−1</button><button id="next">+1</button><button id="end">Finish</button>
<p>Both crossings change the old front from 1 to 2 and the next one from 0 to 1. Lane −1 or 9 lies outside the nine layers of cells used in a cross-section.</p>
</section><script>
(()=>{
const paths=PATHS,el=id=>document.getElementById(id),s=el('clock')
let mode='U'
function show(){
const n=Number(s.value),p=paths[mode],q=p[n]
el('u').setAttribute('aria-pressed',mode==='U')
el('v').setAttribute('aria-pressed',mode==='V')
let svg='<g fill="#dcfaf0" font-size="15"><text x="0" y="22">Lane</text><text x="0" y="69">Old</text><text x="0" y="124">Next</text></g>'
p.forEach(([u,v,k,h,c],i)=>{
const x=52+53*(mode==='U'?8-k:9-k), y=c?39:94
const val=c+Number(i<n)
if(c)svg+='<text x="'+(x+23)+'" y="22" text-anchor="middle" fill="#dcfaf0" font-size="16">'+k+'</text>'
svg+='<rect rx="6" x="'+x+'" y="'+y+'" width="46" height="46" fill="'+['#f2f1df','#92dfc6','#379580'][val]+'" stroke="'+(i===n?'#ffb75b':'#10383b')+'" stroke-width="'+(i===n?5:1)+'"/>'
svg+='<text x="'+(x+23)+'" y="'+(y+30)+'" text-anchor="middle" font-size="21" font-weight="bold" fill="'+(val===2?'white':'#10383b')+'">'+val+'</text>'
})
el('trace').innerHTML=svg
el('status').textContent=n+' of 20 moves completed'+(q?' · Next cell ('+q[0]+', '+q[1]+') · '+(q[4]?'R':'L'):' · The stripe has advanced by one')
el('back').disabled=n===0
el('next').disabled=n===20
}
s.oninput=show
for(const m of ['U','V'])el(m.toLowerCase()).onclick=()=>{mode=m;show()}
for(const [id,f] of [['start',()=>0],['back',n=>n-1],['next',n=>n+1],['end',()=>20]])el(id).onclick=()=>{s.value=f(Number(s.value));show()}
show()
})()
</script>'''.replace('PATHS',json.dumps(paths)).replace('outside the nine layers of cells used in a cross-section','outside the nine lanes needed by the passage')

def render(name):
    return markdown.markdown(Path(name).read_text(),extensions=['markdown.extensions.tables','markdown.extensions.toc','markdown.extensions.sane_lists'])
body=render('README.md').replace('<!-- sweep -->',panel()).replace('href="CHECKS.md"','href="#check"')
body+='<details id="check"><summary>Reproduction and evidence</summary>'+render('CHECKS.md')+'</details>'
body+='<script>document.querySelectorAll(\'a[href="#check"]\').forEach(a=>a.onclick=()=>document.querySelector("#check").open=true)</script>'
body=body.replace('<table>','<div class="scroll"><table>').replace('</table>','</table></div>')
assert '<section id="demo">' in body and len(body.split('<table>'))>=9
Path('index.html').write_text(Path('layout.html').read_text().replace('REPORT',body))
