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
    def rows(n,name,y):
        return f'<g data-row="{n}"><text x="0" y="{y+19}">{name}</text>'+''.join(
           f'<rect data-offset="{j}" x="{86+23*(j-161)}" y="{y}" width="20" height="28" rx="3"/>' for j in range(161,190))+'</g>'
    ticks=''.join(f'<text text-anchor="middle" x="{96+23*(j-161)}" y="19">{j}</text>' for j in range(162,190,3))
    return f'''<section id="lab"><div id="inputs36">
<fieldset><legend>Change a gate to R</legend>
<label><input type="checkbox">Upper (45, 1)</label>
<label><input type="checkbox">Lower (45, −2)</label></fieldset>
<fieldset><legend>Choose active state offsets</legend>
<label><input type="checkbox">162, 163</label>
<label><input type="checkbox" checked>169, 172, 173</label>
<label><input type="checkbox" checked>177, 180, 181</label>
<label><input type="checkbox">187, 188</label></fieldset></div>
<figure><svg viewBox="0 0 762 109" role="img" aria-label="Which targets share the home circuit at each state offset">{ticks}{rows('centre','Centre',32)}{rows('western','West',69)}</svg>
<figcaption>Each column represents one state, from offset 161 through 189. A coloured square means the target shares the frozen home circuit. All states outside this range are disconnected.</figcaption></figure>
<output id="out36" aria-live="polite"></output><button id="reset36">Restore recorded settings</button>
<noscript>Enable JavaScript to try the switches. The table below gives the result for each gate setting.</noscript></section>'''
def demo():
    html=f'''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Which target reaches home? · RLLLLRRRRR</title><style>{(P/'reader.css').read_text()}</style>
<main><div class="top">RLLLLRRRRR &nbsp; / &nbsp; LIAM WELSH &nbsp; / &nbsp; 25 DECEMBER 2026</div>
<h1>One walk, 46 histories</h1>
<p class="intro">Four times in 348 moves, the western target briefly shared the home circuit. Changing two earlier digits sends those same openings to the centre. The ant makes exactly the same moves in both cases.</p>
<p>Imagine pausing the ant and tracing the route from home with the colours held fixed. Each coloured square marks a state where that route reaches the indicated target. Switch either gate to send the openings to both targets. Switch both gates to send them to the centre alone.</p>
{diagram()}
<h2>What the copy changes</h2>
<p>The trip starts at move 35,581,028,190,820. Offset 169 shows the field after the departure at offset 168. The first connection closes on the following move. None survives the return home, and there is no physical visit to either target heading.</p>
<p>Each checkbox changes one or two initial digits at 34 trillion. These edits preserve the physical positions and headings through 35.59 trillion. For agreement through 36 trillion both extra groups must be off, leaving 10 possible histories. Earlier colour reads can differ. The recorded field is the one reached from blank. The other fields are controlled comparisons.</p>
{grid('Control|Cell or cells|Initial change',[
tr('Upper gate','(45, 1)','9 → 7'),tr('Lower gate','(45, −2)','9 → 7'),
tr('Add 162, 163','(44, 4) and (45, 2)','7 → 8 and 8 → 9'),
tr('Remove 169, 172, 173','(43, 1)','6 → 5'),
tr('Remove 177, 180, 181','(43, −2)','6 → 5'),
tr('Add 187, 188','(44, −5) and (45, −3)','7 → 8 and 8 → 9')])}
<p>The 16 choices of timing include one empty pattern. For each other pattern the possible destinations are west, centre or both. That makes 46 different histories.</p>
<footer>West is (−45, 46, W), centre is (44, 0, S) and home is (0, 0, N). The model uses Tim McNamara's slow-grower census as a starting point. See README.md for the independent Python replay.</footer>
</main><script>{(P/'experiment.js').read_text()}</script></html>
'''
    path=P/'examples/index.html'
    if '--check' in sys.argv:need(path.read_text()==html)
    else:path.write_text(html)

def get(k):return json.loads((P/'data'/(k+'.json')).read_text())
def main():
    demo()
    checks=table('checks');last=checks[-1];test=table('conditional')
    need(len(checks)==len(test)==101 and last['clock']=='36000000000000')
    need(all(all(r[k]=='1' for k in ('entry','finish','reads','turns','approach'))for r in test))
    timing=table('timing36')
    calls=[json.loads(z)for z in (P/'forecasts/advance36.jsonl').read_text().splitlines()]
    event,=[c['call']for c in calls if c['call']['type']=='event']
    ntrips=int(last['rank'])
    need(calls[-1]['call']['rank']==ntrips==sum(int(z['trip_count']) for z in table('current-blocks33')))
    need(len(timing)==101 and all(int(z['ahead_in_sample']) and float(z['lead_seconds'])>0 for z in timing))
    lead=(datetime.fromisoformat(read(P/'forecasts/receipts.csv')[0]['received'])-datetime.fromisoformat(next(z for z in timing if z['kind']=='trip')['call'])).total_seconds()
    gates,reverse,perim=[int(last[x+'_departures'])for x in ('gates','reverse','perimeter')]
    need(not reverse and not perim and all(r['arc_same']=='1'and int(r['arc_steps'])==570 for r in checks))
    need(all(not r['read']for r in table('divergence36')))
    approach=table('next-bounds')
    m=min(int(r['dynamic'])for r in approach);short=[v['pose']for v in approach if int(v['dynamic'])==m]
    trf=get('transfer36')
    need([trf[str(z)]['schedules']for z in (35590000000000,36000000000000)]==[46,10])
    summary=get('class36')
    interval=[]
    for case in ('34-35','35-36','34-36'):
        v=summary[case]
        interval.append(tr(case.replace('-','–'),fmt(v['used']),fmt(v['editable']),len(str(v['assignments'])),sum(v['counts'].values())))
    cut=get('cuts36')
    work=[]
    for k,tag in (('any','Any finite edits'),('same_path','Path fixed, extra pins'),('short_proof','Two closed sets and four paths')):
        v=cut[k]['follow'];work.append(tr(tag,v['size'],v['read'],v['switched_during'],v['different_at_end']))
    ps=table('pairs36')
    full=ps[:6];need(len(full)==6 and full[-1]['field']=='36')
    def add(k):return fmt(sum(int(r[k])for r in full))
    trials=[tr(fmt(z['field']) if z['field'].isdigit()else z['field'].replace('-','–'),fmt(z['pairs']),fmt(z['multiple']),z['maximum'],fmt(z['masks']),fmt(z['edges']))for z in ps]
    examples=table('changes36')
    need(len(examples)==32)
    table1=[]
    for k,t in [('LL','West'),('LR','Both'),('RL','Both'),('RR','Centre')]:
        r=pick(examples,mode=k,offset=168)
        table1.append(tr(k,t,fmt(r['home_length']),r['from_home_c']or'—',r['from_home_w']or'—'))
    windows=[]
    for x,y in zip(event['events'][::2],event['events'][1::2]):
        windows.append(tr(fmt(x[1]),fmt(y[1]),y[1]-x[1],str(tuple(x[3])),str(tuple(y[3]))))
    rows=table('predictions33');comp=table('compare33')
    def row(k,s):return pick(rows,sample=s,metric=k,trips=4096,subset='all')
    def compare(s,sub,k):return pick(comp,sample=s,subset=sub,same=1,metric=k)
    def pct(d):return f"{float(d['agreement']):.1%}" if d['agreement'] else '—'
    scores=[];top=[]
    for s,title in [('pair','First join'),('reopen','Reopening')]:
        for sub,label in [('all','All'),('first','First per key')]:
            a,b=[compare(s,sub,k) for k in ('raw','flow')]
            scores.append(tr(title,label,b['n'],b['opened'],b['pairs'],pct(a),pct(b)))
        for k,name in [('radius','Radius'),('flow','Traffic per required read')]:
            b=row(k,s)
            top.append(tr(title,name,*[b[v] for v in ('total','tp','fp','fn','tn','correct')]))
    surv=pick(table('survival-summary'),sample='all')
    page=f'''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>From 46 possible histories to 10 · RLLLLRRRRR</title><link rel="stylesheet" href="reader.css">
<main><div class="top">RLLLLRRRRR &nbsp; / &nbsp; 35–36 TRILLION MOVES &nbsp; / &nbsp; LIAM WELSH &nbsp; / &nbsp; 25 DEC 2026</div>
<h1>One walk, 46 histories, then 10</h1>
<p class="intro">The ant made the same 348 moves in every copy. On the recorded board the route from home to the west opened four times. Through 35.59 trillion moves the path admitted 46 different histories of those connections. Later departures ruled out 36 of them.</p>
<div class="grid">{stat('4','predicted western openings observed')}{stat('6','states connected to the west')}{stat('0','physical reads of the three target headings')}{stat('152','side at 36 trillion moves')}</div>
<h2>What happened on the Ryzen</h2>
<p>At a given instant, imagine freezing all digits. Starting at home and following the current turns gives a circuit. We asked whether it contains the centre (44, 0, S), the west (−45, 46, W) or the marker (48, 10, N). An actual walk changes the field on every departure. A connection can disappear before the ant can use it.</p>
<p>Only one of {fmt(ntrips)} complete trips had any of the forecast events. Trip {fmt(event['trip'])} began at {fmt(event['home'])}. All four western openings read 0 and every closure read 4. Each clock labels the departure that changed the connection. Headings 0, 1, 2, 3 denote N, E, S, W.</p>
{grid('Opening move|Closing move|Duration|Opens at|Closes at',windows)}
<p>On first opening, reaching the western mark from home on the frozen field would take 601 moves. The next departure closed the route. None survived the return home.</p>
<p>A reduced model starting at 35 trillion predicted all eight changes. It matched the preceding home clock, trip rank and full digit field digest at all 100 checkpoints. Each call was saved before a subsequent Ryzen sample still behind the predicted clock. The western call preceded the first logged record from that trip by {lead:.1f} seconds on the monitoring machine.</p>
<p><a href="input/protocol.md">Initial plan</a> · <a href="forecasts/advance36.jsonl">Forecasts</a> · <a href="data/timing36.csv">Timing checks</a> · <a href="data/changes36.csv">State transitions</a></p>
<h2>Try the gate experiment</h2>
<p>The controls here use the physical path through 35.59 trillion. Start with the recorded walk. Switch one gate, then the other. One edit sends all four openings to both targets. Two edits transfer the openings to the centre alone. The first two controls choose the destination. The remaining four choose when a connection exists.</p>
{diagram()}
<p>At the first opening on each copy, the following distances are measured along the frozen circuit from home. Both single edits reach both targets, by different routes.</p>
{grid('Upper and lower|Connected|Home circuit length|To centre|To west',table1)}
<p>Both extra groups must be off to fit the longer path through 36 trillion. Neither of the two gates has yet been read for a third time since 34 trillion. The measured next read would be 1, giving a left turn, while the single-site copy would read 9 and turn right.</p>
<p>The four gate outcomes were <a href="notes/west-prediction.md">predicted before the physical trip</a>, after the model had predicted the timings. Replaying all four gave identical poses and reads during the trip. Earlier colour reads at the edited sites differ. The further changes below were found afterwards.</p>
<h2>What controls the timing?</h2>
<p>The cells (43, 1) and (43, −2) each have five consecutive right turns. Starting either at 5 instead of 6 leaves a different turn pending. The upper cell alone controls the first two openings and the lower one controls the last two. Other edits can introduce two extra windows. The four groups use disjoint sets of cells.</p>
<p>Through 35.59 trillion there are 16 combinations of times. Fifteen nonempty combinations each have three choices of destination. With the one empty history that gives <strong>46</strong>. The example runs 64 controls to realise them all. The full check proves the upper bound by testing which choices can affect home at all 349 states, first using the path through 35.59 trillion and then through 36 trillion.</p>
<h2>Two reads narrow the answer</h2>
<p>Which edited boards are still consistent with the later physical path? At <strong>35,883,143,262,152</strong>, the read of 0 at (44, 4) ruled out the first extra window. That left 22 histories. At <strong>35,883,143,262,493</strong>, the read of 0 at (45, −6) ruled out the other extra window. That left <strong>10</strong>. A conflicting turn would show up in the next position one move later. The earlier trip itself never changes.</p>
<p><a href="data/disclosure36.csv">Which choices remained after each read</a> · <a href="notes/windows.md">How to reproduce each window</a> · <a href="examples/README.md">Small replay</a> · <a href="data/transfer36.json">Exact counts</a> · <a href="lean/Transfer36.lean">Lean implication</a></p>
<h2>How much information is missing?</h2>
<p>Fix every position and heading. Allow changes only to initial digits of sites used in the specified interval. Every alternative digit must give the same local prefix of turns. At 34 trillion, either gate could start at 5 through 9 and turn right twice. Only 9 leaves a left turn. The two targets therefore share a circuit at 35 trillion on <strong>8/25</strong> of all compatible assignments, even varying the other 644 flexible sites. This is a counting fraction, without any assumption that edited boards occur in nature.</p>
{grid('Interval in trillions|Used sites|Flexible|Digits in assignment count|Gate choices',interval)}
<p>Allowing untouched cells to vary changes the answer. Changing only (46, −1) and (46, −2) to zero bypasses the gates. Guaranteeing the two-gate result requires at least 254 fixed turns on an otherwise arbitrary board, or 251 additional untouched turns given the 34–35 trillion path. The two minima use different constraints.</p>
{grid('35 trillion certificate|Fixed turns|Revisited|Changed turn during run|Different at 36T',work)}
<p>These are particular sufficient sets. A changed turn means a certificate needs checking again. It does not imply a different connection. The larger set protects two closed regions and four approach paths.</p>
<p><a href="notes/theorem.md">Arguments and proof scope</a> · <a href="data/pinned36.csv">Fixed turns</a> · <a href="data/cuts36.json">Lower bounds and every omission</a> · <a href="data/choices36.csv">Local alternatives</a></p>
<h2>Switching several contacts</h2>
<p>Two distinct circuits meet at shared cells in reverse cyclic order. Holding everything else fixed, switching any k &gt; 0 of those contacts leaves exactly k circuits. Across six boards we tested {add('pairs')} pairs and {add('masks')} nonempty switch sets. All subsets up to eight contacts were replayed, with fixed samples for larger lists. The last three rows restrict contacts to flexible visited cells and overlap the snapshot tests.</p>
{grid('Home or interval|Pairs|Multiple contacts|Max contacts|Subsets|Moves checked',trials)}
<p><a href="notes/plan36.md">Scope of test</a> · <a href="data/pairs36.json">Complete results</a> · <a href="lean/Contacts36.lean">Return map</a></p>
<h2>Where growth stands</h2>
<p>At 36 trillion the pose was {last['pose']}. The walk stayed at side 152 with {gates} departures from the 352 monitored gates, {perim} from the perimeter and {reverse} from the reverse path. All 101 conditional copies retained the 570-move prediction. The natural transition from 153 to 154 remains untested.</p>
<p>The smallest lower bound among {len(approach)} registered entries at the final home is {m} trips, attained by {len(short)}. This is a lower bound on access, not an estimated arrival time. <a href="data/next-bounds.csv">Bounds</a> · <a href="data/checks.csv">Physical walk</a> · <a href="data/conditional.csv">Copies</a> · <a href="data/divergence36.csv">Censored controls</a></p>
<p>The northern circuit at (47, 11, S) changed from 12 to 668 to 664 to 20 poses. It shared the home circuit for six moves. The local register now has 22 exposed entries, up from 18. Its smallest bound is 44 trips at (43, 12, E). <a href="data/north36.csv">Exact changes</a> · <a href="data/junction.csv">New register</a></p>
<h2>Local comparisons</h2>
<p>At equal radius, compare a case opening within 4,096 trips against a later case. Higher traffic on the earlier case scores one, ties score half. A dash means there were no comparable pairs. Windows can overlap.</p>
{grid('Outcome|Rows|Cases|Early|Pairs|Traffic|Per required read',scores)}
<p>Fixed development thresholds give the following counts. The separate survival test got {surv['correct']} of {surv['joins']} recorded cases right.</p>
{grid('Outcome|Metric|Cases|Hits|False alarms|Misses|Correct late|Correct',top)}
<p><a href="data/predictions33.csv">All five horizons</a> · <a href="data/compare33.csv">Pair comparisons</a> · <a href="data/survival-summary.csv">Survival checks</a></p>
<footer>Thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a>. Walk, forecasts, proofs and analysis by Liam Welsh. <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/memory-35t/">Previous study</a> · <a href="README.md">Verification</a> · <a href="data/proof.log">Kernel log</a> · <a href="SHA256SUMS">Checksums</a></footer></main>
<script src="experiment.js"></script></html>
'''
    if '--check'in sys.argv:need((P/'index.html').read_text()==page)
    else:(P/'index.html').write_text(page)
    class Links(HTMLParser):
        def handle_starttag(self,t,attrs):
            for k,v in attrs:
                if k in ('href','src') and not v.startswith('https:'):need((P/v).is_file(),v)
    if '--check' in sys.argv:Links().feed(page)
    print('Reader verified',ntrips,lead,reverse,perim,gates,'next',m,len(short),short[:4])
    for s in ('pair','reopen'):
        for sub in ('all','first'):
            raw,adj=[compare(s,sub,k) for k in ('raw','flow')]
            print(s,sub,raw['pairs'],pct(raw),pct(adj))
if __name__=='__main__':main()
