"""Generate the reader and check its local links."""
import sys,json
from pathlib import Path
from datetime import datetime
from html import escape
from html.parser import HTMLParser
from observe import need,read
P=Path('report')
def table(f):return read(P/'data'/(f+'.csv'))
def fmt(n):return f'{int(n):,}'
def stat(n,label):
    return f'<div class="panel"><big>{n}</big>{label}</div>'
def tr(*args):return '<tr>'+''.join(f'<td>{escape(str(x))}</td>'for x in args)+'</tr>'
def grid(headers,body):
    return '<div class="scroll"><table><thead><tr>'+''.join(f'<th>{h}</th>'for h in headers.split('|'))+'</tr></thead><tbody>'+''.join(body)+'</tbody></table></div>'
def pick(rows,**kwargs):return next(r for r in rows if all(r[k]==str(v) for k,v in kwargs.items()))
def diagram():
    return """<figure><svg viewBox="0 0 770 300" role="img" aria-label="The centre and western circuits share one cell at 45,1. The detour visits 44,1 twice, through opposite headings.">
<defs><marker id="point" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto"><path d="M0 0L6 3 0 6z" fill="#155753"/></marker></defs>
<g font-family="system-ui,sans-serif" font-size="16" fill="#18383c">
<rect x="30" y="10" rx="12" width="710" height="280" fill="#eef1e9"/>
<g stroke="#abbeb3" stroke-width="1" fill="none"><path d="M62 34H398V274H62Z M174 34V274 M286 34V274 M62 114H398 M62 194H398"/></g>
<g fill="#537074" font-size="13"><text x="108" y="28">43</text><text x="220" y="28">44</text><text x="332" y="28">45</text>
<text x="45" y="78">2</text><text x="45" y="158">1</text><text x="45" y="238">0</text></g>
<path d="M118 234V182Q118 154 146 154H202Q230 154 230 126V102Q230 74 258 74H314Q342 74 342 102V126Q342 154 314 154H258Q230 154 230 182V206Q230 234 202 234H119" stroke="#155753" fill="none" stroke-width="5" marker-end="url(#point)"/>
<path d="M154 154H179 M260 74H282 M314 154H294 M230 181V204" stroke="#155753" stroke-width="3" marker-end="url(#point)"/>
<path d="M342 234V182Q342 154 370 154H398" fill="none" stroke="#a94724" stroke-width="4" stroke-dasharray="7 5"/>
<path d="M354 145L422 80 H446 M236 238L420 225H446" stroke="#a94724" stroke-width="1.4" fill="none"/>
<circle cx="342" cy="154" r="12" fill="none" stroke="#a94724" stroke-width="3"/>
<circle cx="230" cy="234" r="7" fill="#155753"/>
<g font-weight="600"><text x="458" y="77" fill="#963e26">Shared cell · (45, 1)</text><text x="458" y="220">Centre · (44, 0, S)</text></g>
<text x="458" y="103">South on the centre circuit,</text><text x="458" y="125">north on the western circuit.</text>
<text x="458" y="246">Read two moves later.</text></g></svg>
<figcaption>The eight-pose circuit before the surviving join. The dashed line marks the western path inside the shared cell. The two curves through (44, 1) use different incoming headings.</figcaption></figure>"""
def main():
    checks=table('checks');last=checks[-1];test=table('conditional')
    need(len(checks)==len(test)==101 and last['clock']=='35000000000000')
    need(all(all(r[k]=='1' for k in ('entry','finish','reads','turns','approach'))for r in test))
    seq=table('links35');timing=table('timing35')
    calls=[json.loads(z)for z in (P/'forecasts/advance35.jsonl').read_text().splitlines()]
    ntrips=int(last['rank']);tot=table('totals35')
    need(calls[-1]['call']['rank']==ntrips==sum(int(v['trips'])for v in tot))
    fours=sum(int(v['fours']) for v in tot)
    blocks=table('current-blocks33')
    need(len(blocks)==100 and len(seq)==7)
    active=[z for z in timing if z['kind']=='trip']
    need(len(active)==3 and len(timing)==103)
    ahead=sum(int(z['ahead_in_sample'])for z in timing)
    need(all(float(z['lead_seconds'])>0 for z in timing))
    arrival=pick(read(P/'forecasts/receipts.csv'),home=seq[-1]['home'])
    lead=(datetime.fromisoformat(arrival['received'])-datetime.fromisoformat(active[-1]['call'])).total_seconds()
    rows=table('predictions33');comp=table('compare33')
    def row(k,s):return pick(rows,sample=s,metric=k,trips=4096,subset='all')
    def compare(s,sub,k):return pick(comp,sample=s,subset=sub,same=1,metric=k)
    def pct(d):return f"{float(d['agreement']):.1%}" if d['agreement'] else '—'
    scores=[];top=[]
    for s,title in [('pair','First join'),('reopen','Reopening')]:
        for sub,label in [('all','All'),('first','First per key')]:
            a,b=[compare(s,sub,k) for k in ('raw','flow')]
            scores.append(tr(title,label,b['n'],b['opened'],b['pairs'],pct(a),pct(b)))
        for k,name in [('radius','Radius'),('flow','Traffic per read')]:
            b=row(k,s)
            top.append(tr(title,name,*[b[v] for v in ('total','tp','fp','fn','tn','correct')]))
    surv=pick(table('survival-summary'),sample='all')
    cases=table('experiment33');complete=sum(x['complete']=='1'for x in cases)
    approach=table('next-bounds')
    m=min(int(r['dynamic'])for r in approach);short=[v['pose']for v in approach if int(v['dynamic'])==m]
    gates=int(last['gates_departures']);reverse=int(last['reverse_departures']);perim=int(last['perimeter_departures'])
    need(perim==0 and gates==4 and reverse==0 and last['arc_same']=='1')
    time=fmt(seq[4]['clock'])
    need(seq[4]['action']=='read' and time=='34,674,517,095,640')
    labels=[tr(fmt(r['clock']),r['target'].title(),r['action'].title(),r['site'],r['read'],r['before'],r['after'])for r in seq]
    old=[r for r in table('near35')if r['target']=='centre']
    need(len(old)==68 and all(int(r['home'])<34*10**12 for r in table('near35')))
    page=f'''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>A shared cell on two circuits · RLLLLRRRRR</title><link rel="stylesheet" href="reader.css">
<main><div class="top">RLLLLRRRRR &nbsp; / &nbsp; 34–35 TRILLION MOVES &nbsp; / &nbsp; 25 DEC 2026</div>
<h1>A shared cell on two circuits</h1>
<p class="intro">The ant left a zero at (45, 1). It returned 248,286,896,640 moves later, opened a path to the western circuit and read 6 at the centre two moves after that. The advance calculation predicted the western join and centre read to the move.</p>
<p>Liam Welsh (lcww1) · <a href="README.md">Reproduction</a> · <a href="input/protocol.md">Protocol</a> · <a href="notes/methods.md">Methods</a></p>
<section class="grid">{stat('100 / 100','complete-home checkpoints matched')}{stat('13','moves between the western join and cut')}{stat('152','side after 35 trillion moves')}</section>
<h2>How a failed attempt helped</h2>
<p>A connection means the circuit from home would pass through a particular heading if the colours were held fixed. The ant keeps writing, so a connection can vanish before the ant arrives. The first centre connection lasted one move. It left an eight-pose circuit in place of a four-pose one. The new circuit and the 828-pose western circuit shared just one cell.</p>
{diagram()}
<p>When the centre reconnected at (43, 0), the link survived until the next return home. On the following trip the ant traversed all eight poses in order. It read the prepared zero from the southward heading, passed through (44, 1) and reached the centre at <strong>{time}</strong>. The western connection disappeared before a physical visit. The marker had no join, cut or visit.</p>
{grid('Move before write|Target|Event|Pose|Read|Length before|Length after',labels)}
<p>Lengths describe the frozen target circuit on either side of the write. Heading numbers 0 to 3 denote north, east, south and west. <a href="data/bridge35.csv">Eight poses</a> · <a href="notes/bridge-call.md">Mechanism proposed before the read</a> · <a href="data/links35.csv">Events</a></p>
<h2>Four fields, one trillion-move path</h2>
<p>Only two of the 352 gates were used. At both (45, 1) and its reflection (45, −2), the two departures read 9 then 0. Change the initial digit to 7 at either or both. The edited reads are 7 then 8. All four digits turn right. With exactly two departures per site the positions and headings agree at every step by induction, even though the frozen connections differ.</p>
{grid('Upper digit|Lower digit|Western join|Western cut|At the next home',[tr('9 · recorded','9','+186','+199','Separate circuits of 12 and 844'),tr('7','9','+193','+199','One circuit of 856'),tr('9','7','+186','+199','One circuit of 856'),tr('7','7','None','None','Separate circuits of 28 and 828')])}
<p>The offsets are relative to the start of the centre-read trip. At the next home the two targets share a circuit exactly when one digit is edited. A third read at an edited site would turn left on the original and right on the copy. These are controlled checkpoint edits. Only the first field was observed from blank.</p>
<p><a href="examples/tile35.py">Short replay</a> · <a href="data/tile35.csv">Departure ledger</a> · <a href="data/control35.csv">Control</a> · <a href="lean/Parallel35.lean">Itinerary proof</a></p>
<h2>What was forecast?</h2>
<p>The advance computation used just the 34-trillion board. It identified three trips with events and all seven rows above. The call for the centre-read trip was recorded {lead/60:.1f} minutes before the first corresponding sparse record arrived. All 103 calls preceded the relevant local checkpoint receipt. In {ahead} cases the subsequent observation still showed the remote logs behind the predicted clock. The two-cell controls are retrospective.</p>
<p><a href="forecasts/advance35.jsonl">Calls</a> · <a href="data/timing35.csv">Timing evidence</a> · <a href="data/current-blocks33.csv">All 100 blocks</a></p>
<h2>What four-move trips can do</h2>
<p>Of {fmt(ntrips)} complete trips, {fmt(fours)} lasted four moves ({fours/ntrips:.2%}). None placed one of the three targets on the square’s exterior arcs. This interval supplies a large negative control. The earlier records supply the positive cases.</p>
<p>Geometry reduces 120 abstract placements to 22 for the centre on reflected fields, for each direction. For any upper target a surviving join must already exist by the second write. Without fixing a target, all 312 allowed local signatures appear by move 3,088,076 from blank.</p>
<p>In the earlier centre records, 68 four-move trips placed it on an exterior arc. Of those, 54 never joined, 12 led to a visit and two lost the connection on the fourth write. On the latter two boards the other neighbour’s digit explains why the next successful square started 8 or 24 moves later.</p>
<p><a href="notes/geometry.md">Argument and limits</a> · <a href="data/repairs35.csv">Recoveries</a> · <a href="examples/README.md">Small tests</a> · <a href="data/totals35.csv">Census</a> · <a href="data/near35.csv">Earlier records</a></p>
<h2>Where growth stands</h2>
<p>The physical walk finished at {last['pose']} on side 152. It did not reach side 153. The 570-move prediction from 153 to 154 is still untested. There were {reverse} reverse-path, {perim} perimeter and {gates} gate departures, with no outward crossing. All 101 copied approach tests retained the predicted route. These copies cannot establish a natural arrival time.</p>
<p>The smallest lower bound among {len(approach)} protected entries is {m} completed trips at {escape(', '.join(short))}. <a href="data/checks.csv">Physical observations</a> · <a href="data/conditional.csv">Copies</a> · <a href="data/next-bounds.csv">Bounds</a></p>
<h2>Do local scores distinguish shorter waits?</h2>
<p>Of {len(cases)} rotated rows, {complete} have a complete prediction window. For pairs at equal radius with one opening within 4,096 trips, the percentages give the fraction ranked correctly. Each tied score earns half credit. Pairs can share an event.</p>
{grid('Outcome|Rows|Cases|Early|Pairs|Traffic|Per read',scores)}
<p>Using thresholds set on the earlier development interval gives the counts below. A positive prediction means an opening within the window.</p>
{grid('Outcome|Metric|Cases|Hits|False alarms|Misses|Correct late|Correct',top)}
<p>The separate survival test got {surv['correct']} of {surv['joins']} recorded cases right. <a href="data/predictions33.csv">Five horizons</a> · <a href="data/compare33.csv">All comparisons</a> · <a href="data/survival-summary.csv">Survival</a></p>
<footer>Thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a>. The independent walk, forecasts and analysis here are by Liam Welsh. <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/centre-34t/">Previous study</a> · <a href="data/proof.log">Kernel log</a> · <a href="SHA256SUMS">Checksums</a></footer></main></html>
'''
    if '--check'in sys.argv:need((P/'index.html').read_text()==page)
    else:(P/'index.html').write_text(page)
    class Links(HTMLParser):
        def handle_starttag(self,t,attrs):
            for k,v in attrs:
                if k=='href' and not v.startswith('https:'):need((P/v).is_file(),v)
    if '--check' in sys.argv:Links().feed(page)
    print('Reader verified',ntrips,len(seq),lead,reverse,perim,gates,'next',m,len(short))
    for s in ('pair','reopen'):
        for sub in ('all','first'):
            raw,adj=[compare(s,sub,k) for k in ('raw','flow')]
            print(s,sub,raw['pairs'],pct(raw),pct(adj))
if __name__=='__main__':main()
