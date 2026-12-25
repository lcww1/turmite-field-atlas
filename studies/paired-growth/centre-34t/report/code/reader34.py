"""Regenerate the reader from the verified publication tables."""
import sys,json
from pathlib import Path
from datetime import datetime
from html import escape
from html.parser import HTMLParser
from observe import need,read
P=Path('report')
def table(f):return read(P/'data'/(f+'.csv'))
def put(p,s):
    if '--check' in sys.argv:need(p.read_text()==s,p)
    else:p.write_text(s)
def fmt(n):return f'{int(n):,}'
def stat(n,label):
    return f'<div class="panel"><big>{n}</big>{label}</div>'
def tr(*args):return '<tr>'+''.join(f'<td>{escape(str(x))}</td>'for x in args)+'</tr>'
def diagram(vals):
    need(vals==[40,37,35,35,27,22,6,5,4,3,2,1,0,0,43])
    x=lambda i:40+i*56
    y=lambda v:213-4*v
    pts=' '.join(f'{x(i)},{y(v)}' for i,v in enumerate(vals))
    dots=''.join(f'<circle cx="{x(i)}" cy="{y(v)}" r="5" fill="{("#963e26" if i==14 else "#16605b")}"/><text x="{x(i)}" y="{y(v)-13}">{v}</text><text x="{x(i)}" y="245">{label}</text>'
        for i,(v,label)in enumerate(zip(vals,['Start']+list(range(1,13))+['Join','Hit'])))
    return f'''<svg role="img" aria-label="Minimum centre circuit radius by event trip" viewBox="0 0 865 264" style="min-width:660px;width:100%;font:15px system-ui;fill:#183f43;text-anchor:middle">
<path d="M40 53H824M40 133H824M40 213H824" stroke="#c7cfca" fill="none"/>
<path d="M{pts.split()[0]} L{' '.join(pts.split()[1:])}" stroke="#16605b" stroke-width="2.8" fill="none"/>{dots}</svg>'''
def pick(rows,**kwargs):return next(r for r in rows if all(r[k]==str(v) for k,v in kwargs.items()))
def main():
    checks=table('checks');last=checks[-1]
    need(len(checks)==101 and last['clock']=='34000000000000'and last['pose']=='(0, 0, 0)')
    test=table('conditional')
    need(len(test)==101 and all(all(r[k]=='1' for k in ('entry','finish','reads','turns','approach'))for r in test))
    seq=table('centre34')
    timing=table('timing34')
    calls=[json.loads(z)for z in (P/'forecasts/advance34.jsonl').read_text().splitlines()]
    ntrips=int(last['rank'])
    need(calls[-1]['call']['rank']==ntrips)
    blocks=table('current-blocks33')
    need(len(blocks)==100 and all(int(v[k])==0 for v in blocks for k in ('western_writes','marker_writes')))
    active=[z for z in timing if z['kind']=='trip']
    need(len(active)==len(seq)==14 and len(timing)==114 and sum(int(z['ahead_in_sample'])for z in timing)==113)
    need(all(float(z['lead_seconds'])>0 for z in timing))
    need(all(v['target']=='centre' for v in table('actual33') if int(v['home'])>=33*10**12 and any(int(v[k])for k in ('physical','joins','cuts'))))
    step=active[-1]
    arrival=pick(read(P/'forecasts/receipts.csv'),home=seq[-1]['home'])
    lead=(datetime.fromisoformat(arrival['received'])-datetime.fromisoformat(step['call'])).total_seconds()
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
    cases=table('experiment33')
    complete=sum(x['complete']=='1'for x in cases)
    approach=table('next-bounds')
    m=min(int(r['dynamic'])for r in approach)
    short=[v['pose']for v in approach if int(v['dynamic'])==m]
    need(set(short)=={'(44, 4, 2)','(45, 5, 2)'})
    alt=table('longer/race')
    z=pick(alt,group='main',trial=13)
    need(z['forecast']!=z['solo'] and z['complete']=='1')
    gates=int(last['gates_departures']);reverse=int(last['reverse_departures']);perim=int(last['perimeter_departures'])
    chart=diagram([int(seq[0]['radius_in'])]+[int(z['radius_out'])for z in seq])
    page=f'''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>When the centre connected · RLLLLRRRRR</title><link rel="stylesheet" href="reader.css">
<main><div class="top">RLLLLRRRRR &nbsp; / &nbsp; 33–34 TRILLION MOVES &nbsp; / &nbsp; 25 DEC 2026</div>
<h1>When the centre connected</h1>
<p class="intro">A forecast from one starting board identified the first surviving centre join and the exact read of 5 at move <strong>{fmt(seq[-1]['physical'])}</strong>. The independent physical run reached the same pose at the same clock.</p>
<p>Liam Welsh (lcww1) · <a href="README.md">Reproduction guide</a> · <a href="input/protocol.md">Original protocol</a> · <a href="notes/methods.md">Methods and limits</a></p>
<section class="grid">{stat('25','short-lived connections before the surviving join')}{stat('260','moves from the next home to the centre')}{stat('152','side at the end of the run')}</section>
<h2>The approach to home</h2>
<p>The centre is the incoming southward pose at (44, 0). A connection means that the home circuit on the current, frozen board contains that pose. It may be cut again before the ant can reach it.</p>
<div class="scroll"><strong>Nearest point of the centre circuit after each event trip</strong>{chart}</div>
<small>Event order, with unequal waits omitted. Radius is measured in cells.</small>
<p>Twelve failed trips brought the circuit from radius 40 to zero. Even then it passed through the origin with the wrong heading. Five quiet trips around a square advanced the digits from 5 to 0. On the next trip the first write at home fixed the centre arrival. At <strong>33,351,939,859,900</strong> the connection formed. Four moves later the ant returned home and began the 532-move trip that reached the centre. A cut two moves after the read left the circuit at radius 43 by the end of that trip.</p>
<p>The last failed square briefly connected the centre on its second write and disconnected it on its fourth. On the successful square the first write alone fixed the offset, even with the other three switches varied. We checked all 32 subsets on copies and proved the result for the two contracted graphs.</p>
<p><a href="notes/reconnection.md">How the two squares differ</a> · <a href="examples/squares.py">Replay</a> · <a href="lean/Square34.lean">Lean proof</a> · <a href="data/centre34.csv">All 14 trips</a></p>
<h2>What was forecast in advance?</h2>
<p>The first centre switch at (40, 0, S) occurred at 33,305,295,917,016. Its first two connections lasted one and ten moves. The eventual centre read was recorded in the forecast {lead:.1f} seconds before the first sparse record at or after that trip began reached the Mac. This measures log availability. No independent time authority was used.</p>
<p>All {len(active)} event trips and 100 block checkpoints matched, including {ntrips:,} completed trips and every home digit at the checkpoints. All 114 calls predated the corresponding mirrored boundaries. The post-call Ryzen sample was still behind in 113 cases. The sampler started after the first forecast. The 828-pose western circuit and four-pose marker circuit had zero writes and remained detached. The western arrival forecast still needs a positive test.</p>
<p><a href="forecasts/advance34.jsonl">Original calls</a> · <a href="forecasts/observations.jsonl">Ryzen samples</a> · <a href="data/timing34.csv">Timing comparisons</a> · <a href="data/changes33.csv">Switches since 25 trillion</a></p>
<h2>Side 153 remains open</h2>
<p>The physical walk ended at home on side 152. During the trillion moves there were {gates:,} departures from the 352 gate sites, {perim:,} from the perimeter and {reverse:,} from the reverse path. All 101 forced approaches on copies reproduced the predicted 570 moves, including colours, turns and endpoint. The natural 153-to-154 interval has yet to be observed.</p>
<p><a href="data/checks.csv">Physical checkpoints</a> · <a href="data/conditional.csv">Copy tests</a> · <a href="data/next-bounds.csv">Next guard bounds</a></p>
<h2>Why 301 moves, twice?</h2>
<p>The earlier two centre-to-west passages had 200 different poses. Remove three four-move squares from each and exactly the same 289 directions remain. The first passage leaves six cells reading 5, moving each square to an earlier point on the next route. Restarting at the centre with just the first passage’s writes predicts all 301 pre-arrival reads on the second passage. The copy diverges at the western read itself.</p>
<p>All 64 square patterns are possible on copies of each background. Each square adds four moves. Two different implementations checked all one million assignments of the six digits on each board. Some other routes also take 301 moves. The two physical observations establish a particular mechanism, with no general 301-move law.</p>
<p><a href="notes/passage.md">Six sites and two routes</a> · <a href="data/switches34.csv">Read offsets</a> · <a href="data/million34.csv">Full counts</a> · <a href="lean/Passage34.lean">Lean proof</a></p>
<h2>Can local scores rank shorter waits?</h2>
<p>In the rotated tests {complete} of {len(cases)} rows have a complete prediction window. Among equally distant circuits, does the higher score pick the one opening within 4,096 trips? Ties count half. The first-per-key check limits repeat observations. Pairs overlap and can share the same physical event.</p>
<div class="scroll"><table><thead><tr><th>Outcome</th><th>Rows</th><th>Cases</th><th>Early</th><th>Pairs</th><th>Traffic</th><th>Per read</th></tr></thead><tbody>{''.join(scores)}</tbody></table></div>
<p>Using the cutoffs fixed on the earlier development interval gives the following counts. Here “early” is a positive prediction.</p>
<div class="scroll"><table><thead><tr><th>Outcome</th><th>Score</th><th>Cases</th><th>Hits</th><th>False alarms</th><th>Misses</th><th>Correct late</th><th>Correct</th></tr></thead><tbody>{''.join(top)}</tbody></table></div>
<p>The separate survival check got {surv['correct']} of {surv['joins']} recorded cases right. The short side-choice heuristic missed main trial 13. The extended replay resolved the result after {fmt(z['wait'])} trips. All these are retrospective comparisons on the same trajectory.</p>
<p><a href="data/predictions33.csv">All horizons</a> · <a href="data/compare33.csv">Matched pairs</a> · <a href="data/survival-summary.csv">Survival</a> · <a href="data/longer/race.csv">Extended follow-up</a></p>
<h2>What to test next</h2>
<p>The next protected family has {len(approach)} candidate entries. The smallest lower bound is {m} completed trips at (44, 4, S) and (45, 5, S). A bound gives no date for a switch. Keep separate forecasts for the centre, western pose and marker, and test whether the two square patterns recur on other physical circuits.</p>
<footer>Thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a>. The forecasts and subsequent analysis here are by Liam Welsh. <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/opening-33t/">Previous study</a> · <a href="data/proof.log">Kernel log</a> · <a href="SHA256SUMS">Checksums</a></footer></main></html>
'''
    put(P/'index.html',page)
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
