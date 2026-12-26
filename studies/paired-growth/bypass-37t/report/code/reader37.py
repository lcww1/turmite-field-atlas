"""Assemble a self-contained reader from the checked comparison tables."""
from demo37 import main as demo,save,css,P
from observe import need,read
from html import escape
from html.parser import HTMLParser
from collections import Counter
from datetime import datetime
from check37 import data
import sys
def table(name):return read(P/'data'/(name+'.csv'))
def num(v):return f'{int(v):,}'
def grid(header,rows):
    top=''.join('<th scope="col">'+escape(x)+'</th>'for x in header.split('|'))
    body=''.join('<tr>'+''.join('<td>'+escape(str(x))+'</td>'for x in row)+'</tr>'for row in rows)
    return '<div class="scroll"><table><thead><tr>'+top+'</tr></thead><tbody>'+body+'</tbody></table></div>'
def value(k,v):return f'<div class="panel"><big>{v}</big><small>{k}</small></div>'
def main():
    body,script=demo()
    checks=table('checks');last=checks[-1];endpoint=37000000000000
    need(int(last['clock'])==endpoint and len(checks)==101)
    need(all(z['arc_steps']=='570' and z['arc_same']=='1' for z in checks))
    need(all(z[k]=='1' for z in table('conditional')for k in ('entry','finish','reads','turns','approach')))
    raw=read(P/'raw/walk.csv')
    need(all(s['side']=='152'for s in raw))
    events=[r['call'] for r in data('advance37.jsonl')if r['call']['type']=='event']
    ranked=table('current-blocks33')
    need(len(ranked)==100 and int(last['rank'])==sum(int(z['trip_count'])for z in ranked))
    timing=table('timing37');more=table('readtiming37')
    departures=table('first37');m=table('projection37')
    need(m[-1]['histories']=='3'and [r['departure'] for r in departures]==['36572788223150','36572788223989','',''])
    actual=[x for z in events for x in z['events']]
    trip=[r for r in timing if r['kind']=='trip']
    early=sum(int(k['ahead_in_sample'])for k in timing)
    recent=[r for r in more if r['kind']=='block']
    ahead=sum(int(r['ahead'])for r in recent)
    receipts=read(P/'forecasts/receipts.csv')
    r=next(z for z in receipts if int(z['home'])==36572788222944)
    call=next(z for z in trip if int(z['clock'])==36572788223469)
    seconds=(datetime.fromisoformat(r['received'])-datetime.fromisoformat(call['call'])).total_seconds()
    need(seconds>0)
    detail=[]
    for title,name,k in [('Centre','centre','centre_visits'),('West','western','western_visits'),('Marker','marker','marker_visits')]:
        n=Counter(v[2]for v in actual if v[0]==name)
        hits=sum(int(row[k])for row in ranked)
        detail.append([title,n['join'],n['cut'],sum(z['at_close'][len(detail)]for z in events),n['read'],hits])
    detour=table('detour37');report=[]
    for label,cases in [('20–36 trillion',[z for z in detour if int(z['end'])<37]),('36–37 trillion',[z for z in detour if int(z['end'])==37])]:
        ones=[r for r in cases if r['changed']=='1']
        long=sum(z['label']=='longer'for z in cases)
        grow=sum(z['label']=='longer'for z in ones)
        split=sum(z['label']=='split'for z in cases)
        need(all(int(z['added'])>=4 and z['parts']=='1'for z in ones))
        report.append([label,len(cases),len(ones),grow,len(ones)-grow,long,split])
    need(report[0][1:5]==[290,193,168,25])
    north=table('north37');need(north[-1]['identical']=='1'and north[-1]['visits']=='0')
    nextcases=table('next-bounds')
    limit=min(int(x['dynamic'])for x in nextcases)
    count=sum(int(z['dynamic'])==limit for z in nextcases)
    titles={'pair':'First join','reopen':'Reopening'}
    comparisons=table('compare33');scores=[]
    def pct(d):return f"{float(d['agreement']):.1%}" if d['agreement'] else '—'
    for s in ('pair','reopen'):
        for sub in ('all','first'):
            def pick(k):return next(z for z in comparisons if z['sample']==s and z['subset']==sub and z['same']=='1' and z['metric']==k)
            a,b=pick('raw'),pick('flow')
            scores.append([titles[s],('All' if sub=='all'else 'First per key'),b['n'],b['opened'],b['pairs'],pct(a),pct(b)])
    guards=table('guard-survival')
    need(len(guards)==report[1][1])
    c=Counter(r['different_position'] for r in table('elimination37'))
    need(c=={'36572788223151':50,'36572788223990':25,'':25})
    headline=''.join([value('COMPLETE TRIPS',num(last['rank'])),value('SIDE AT 37 TRILLION','152'),value('HISTORIES FROM POSES','10 → 6 → 3')])
    html=f"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Two reads and a bypass · RLLLLRRRRR</title><style>{(P/'reader.css').read_text()}{css}</style>
<main><div class="top">PAIRED GROWTH &nbsp; / &nbsp; RLLLLRRRRR &nbsp; / &nbsp; 36–37 TRILLION MOVES</div>
<h1>Two reads and a bypass</h1>
<p class="intro">The walker finally returned to the western target. On the way out and back it settled the timing of a much earlier connection. The two cells that could identify its destination were both bypassed.</p>
<div class="grid">{headline}</div>
<h2>The decisive trip</h2>
<p>On move 36,572,788,222,877 a turn at (3, 0) connected home to W. The connection survived until the return at 36,572,788,222,944. The next trip lasted 1,252 moves. Offsets below are measured from departure from home.</p>
{grid('Offset|Departure|Pose|Digit|Consequence',[(206,'36,572,788,223,150','(43, 1, S)',1,'10 histories → 6'),(525,'36,572,788,223,469','(−45, 46, W)',7,'W read'),(526,'36,572,788,223,470','(−45, 47, N)',4,'W disconnected'),(1045,'36,572,788,223,989','(43, −2, W)',1,'6 histories → 3')])}
<p>Positions first differ one step after the two timing reads. Of 100 earlier digit assignments at the four deciding sites, 50 fail at the first comparison and 25 more at the second. The remaining 25 contain three distinct histories of target membership. They agree on when home was connected on the 348-move trip starting at 35,581,028,190,820.</p>
{body}
<h2>Two answers after symmetry</h2>
<p>The measured history has W alone at offsets 169, 172, 173, 177, 180 and 181 of the earlier trip. An <a href="data/balanced37.csv">eight-site control</a> gives C alone at all six. Its total visit count, alternating row and column sums, per-cell parity and home reflection agree. These checks cannot certify a blank-start trajectory. The measured walk remains the only demonstrated one.</p>
<p><a href="data/projection37.csv">All 101 boundaries</a> · <a href="data/elimination37.csv">100 comparisons</a> · <a href="data/arms37.csv">Frozen and written paths</a> · <a href="notes/reasoning.md">Proof guide</a></p>
<h2>The next trip joined two loops</h2>
<p>The western trip left the old 12-pose loop on the 1,228-pose home circuit. On the next trip, the read of 0 at (47, 9, N) brought the four-pose square into that circuit. Its size went from 4 to 1,348, 1,352, 1,344 and finally 16. Eleven moves separated the join and cut. All four old square poses and eight of the old twelve survive together, plus four other poses. The northern 20-pose loop was untouched.</p>
<p>A <a href="examples/square37.py">paired digit edit</a> preserves those 1,228 moves and leaves the square separate. The registered guard sample below has its own selection rule. It counts first openings of refreshed protected circuits, so the square example is examined separately.</p>
{grid('Interval|Openings|One changed link|Detached larger¹|Still on home¹|Larger, all|Split, all',report)}
<p>¹ Of cases with a single changed outgoing link. The intact part of the old loop forces a detour of at least four moves, in multiples of four. The historical sample includes six 12-to-20 enlargements. Thirteen cases across different original lengths use the northern eight-pose insertion, up to translation. We check every pose of each original loop. A split means several final loops contain the original poses, here classified after separating cases where the opening partner is still on home.</p>
<p><a href="data/detour37.csv">All recorded openings</a> · <a href="data/exchange37.csv">Adjacent trips</a> · <a href="lean/Detour37.lean">Detour theorem</a></p>
<h2>Advance predictions against the physical walk</h2>
<p>The main model used only the verified opening field. It matched 100 home clocks, ranks and complete digit fields, plus {len(events)} trips with target events. Of {len(timing)} calls, {early} preceded a later sample whose checkpoint and last logged visit were still earlier than the prediction. The W read was logged {seconds:.1f} seconds before receipt of the first sparse record on or after its trip. This measures log timing, not the execution clock of an individual move.</p>
{grid('Target|Joins|Cuts|Linked at close²|Exact heading reads|Cell visits (all headings)',detail)}
<p>² The at-close count is restricted to event trips. Cell visits include the opposite heading. The separate 35-site forecast started after the walk. {ahead} of its 100 checkpoint calls passed the same advance test. The other {100-ahead} are replay comparisons. <a href="forecasts/advance37.jsonl">Original calls</a> · <a href="data/timing37.csv">Timing</a> · <a href="data/readtiming37.csv">Supplement</a></p>
<h2>What remains open</h2>
<p>The natural run has not reached side 153. The predicted 570 moves are the interval from first landing on side 153 to first landing on side 154. All 101 copied approaches passed. The 352 gates recorded {last['gates_departures']} departures, the reverse path {last['reverse_departures']} and the perimeter {last['perimeter_departures']}. At the last complete home there are {len(nextcases)} refreshed approaches. At least {limit} complete trips must precede a first switch in that set, with {count} approaches tied for the smallest bound.</p>
<h2>Where to watch next</h2>
<p>The earlier four-pose trap did not last. In the trip returning at 36,602,602,409,344, the two gate headings came together on a <a href="data/ring44.csv">44-pose loop</a> disjoint from home. No further departure occurred at any of its 38 sites. Tracking that loop by itself gives <a href="data/gate44.csv">16 northern approaches</a>. The earliest lower bound for a turn change is trip 44 after the checkpoint, at (42, 4, S) or (43, 2, E). A first switch alone would not imply a gate read.</p>
<h2>Comparing waits</h2>
<p>The table compares early and later events for the same key at 4,096 trips. Agreement counts a win if the earlier event had the higher score, with half credit for ties. Repeated windows can overlap. The separate survival check got {sum(r['correct']=='1'for r in guards)} of {len(guards)} guard cases right.</p>
{grid('Event|Rows|Cases|Early|Pairs|Traffic|Per required read',scores)}
<p><a href="data/predictions33.csv">All five horizons</a> · <a href="data/compare33.csv">Comparisons</a> · <a href="data/next-bounds.csv">Next register</a> · <a href="data/checks.csv">Side checks</a></p>
<footer>Liam Welsh (lcww1) · 26 December 2026. Thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a>. <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/histories-36t/">Previous study</a> · <a href="README.md">Verification</a> · <a href="examples/index.html">Small examples</a> · <a href="data/proof.log">Kernel log</a> · <a href="SHA256SUMS">Checksums</a></footer></main>{script}</html>"""
    save(P/'index.html',html)
    class Links(HTMLParser):
        def handle_starttag(self,t,attrs):
            for k,v in attrs:
                if k in ('href','src') and not v.startswith('https:'):need((P/v).is_file(),v)
    if '--check' in sys.argv:Links().feed(html)
    print('Complete trips',last['rank'],'through',last['last_home'],'visits',detail,'early',early,len(timing),seconds,ahead)
    print('Guard comparison',report,'scores',scores,'lower bound',limit,count)
if __name__=='__main__':main()
