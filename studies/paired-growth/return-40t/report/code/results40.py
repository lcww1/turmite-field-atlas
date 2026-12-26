"""Build the study from the saved records, or recheck the published copy."""
from pathlib import Path
from collections import defaultdict,Counter
from hashlib import sha256
from html import escape
from statistics import median
import csv,sys,json,re,struct,ast
P=Path('report')
D=P/'data'
def need(x):
    if not x:raise ValueError("comparison failed")
def rows(f):
    with Path(f).open()as stream:return list(csv.DictReader(stream))
def read(k):return rows(D/(k+'.csv'))
def total(table,key):return sum(int(r[key])for r in table)
def publish(k,s):
    f=P/k
    if '--check'in sys.argv:need(f.read_text()==s)
    else:f.write_text(s)
def main():
    grid=[q for q in rows(P/'raw/walk.csv') if q['kind']in ('I','C')]
    need(len(grid)==101 and all(int(q['t'])==39*10**12+i*10**10 and int(q['side'])==152 for i,q in enumerate(grid)))
    status=read('checks')[-1]
    n=int(status['rank']);end=int(status['last_home'])
    need(n==int(grid[-1]['homes'])-int(any(int(grid[-1][k]) for k in ['x','y','h'])))
    need(len(read('conditional'))==101 and all(int(r[k]) for r in read('conditional') for k in ['entry','finish','approach','reads','turns']))
    gates=[r for r in rows(P/'raw/walk.focus')if r['tag']=='gate' and int(r['departure'])]
    need(len(gates)==int(status['gates_departures']))
    a,b,c=read('timing40'),read('readtiming40'),read('advance-test40')
    need(sum(r['kind']=='block'for r in a)==sum(r['kind']=='block'for r in b)==100)
    hit={int(r['t']):tuple(int(r[v]) for v in ['x','y','h','read']) for r in rows(P/'raw/walk.links')}
    anchor={39011159783376:(38,2,2,9),39011159783378:(37,1,2,9),39014883416160:(38,2,2,0),
        39014883416162:(37,1,2,0),39014883416478:(43,1,2,0),39014883416517:(43,-2,1,0),
        39117280675666:(43,1,2,1),39117280675853:(43,-2,1,1)}
    need(all(hit[t]==z for t,z in anchor.items()))
    section={(46,11),(46,10),(46,12),(47,12),(47,13)}
    subsequent=[]
    with (P/'raw/walk.outer').open()as f:
        for r in csv.DictReader(f):
            if int(r['t'])>=39680744586032 and (int(r['x']),int(r['y']))in section:subsequent.append(r)
    shots=[q for q in gates if int(q['exit'])]
    need(sum(int(q['home'])in (39652585114368,39680744585436) for q in shots)==8)
    reg=read('guard-score')
    need(len(reg)==204 and sum(int(q['first'])for q in reg)==1)
    first,=[q for q in reg if int(q['first'])]
    need(ast.literal_eval(first['pose'])==(38,2,2))
    logic=read('logic40');need(len(logic)==128 and [total(v,'linked') for v in [logic[:64],logic[64:]]]==[10,43])
    sr=read('survey40')
    need(len(sr)==100 and total(sr,'trips')==n and total(sr,'focus')==1)
    need(all(int(r['block'])==i and int(r['end'])-int(r['start'])>0 and
        (int(r['start'])==38999999999944 if not i else sr[i-1]['end']==r['start']) for i,r in enumerate(sr)))
    need(int(sr[-1]['end'])==end)
    for k in ['Return40','Exchange40']:need(k in (P/'lean/modules').read_text().split())
    sys.path.insert(0,str(P/'examples'))
    import return40 as rt
    tables=re.findall(r'#\[([0-9,]+)\]',(P/'lean/Return40.lean').read_text())
    need([tuple(map(int,q.split(',')))for q in tables]==[rt.EARLY,rt.LATE,rt.THIRD])
    rev=read('recovery40');byid=defaultdict(list)
    for key in ['33234579148228','33615939207516']:
        for r in read('beyond'+key):byid[int(r['index'])].append(r)
    need(len(rev)==len(byid)==12)
    for row in rev:
        v=byid[int(row['index'])]
        prev=int(row['edited_home'])
        for i,r in enumerate(v,1):
            need(int(r['block'])==i and int(r['start'])==prev and prev-int(r['end'])==int(r['moves'])>=10**10)
            prev=int(r['end'])
        need(len(v)==20 or v[-1]['verdict']!='open')
    failed=sum(v[-1]['verdict']!='open' for v in byid.values())
    motifs=[read('motifs'+str(i))[0]for i in range(33,41)]
    need(int(motifs[-1]['complete'])==n and total(motifs[:-1],'squares32')==19)
    allhits=read('nextvisit40')
    need(len(allhits)==total(motifs,'anchors32'))
    groups=defaultdict(list)
    for r in allhits:groups[r['first'],r['square']].append(r)
    need(len(groups)==total(motifs,'squares32'))
    reached=[v[0] for v in groups.values() if all(r['hit']for r in v)]
    old=[r for r in reached if int(r['first'])<39*10**12]
    need(len(old)==19 and all(r['partner']=='1'for r in allhits if r['hit'] and int(r['first'])<39*10**12))
    delays=sorted(int(r['trip'])-int(r['third']) for r in old)
    need(delays[-1]==73011595268 and delays[-2]==15562751348)
    need(len(groups)==len(reached)==20 and all(r['partner']=='1'for r in allhits))
    need(len(read('contrast40'))==64 and total(read('contrast40'),'linked')==18)
    data='\n'.join('| '+str(i-1)+'–'+str(i)+' | '+' | '.join(format(int(r[k]),',') for k in ['touched4','anchors8','anchors20','anchors32','squares32'])+' |'for i,r in enumerate(motifs,33))
    txt=f"""# Two ways back to home

Liam Welsh (lcww1) · RLLLLRRRRR · 40 trillion physical moves · 26 December 2026

**The two targets at (43,1,S) and (43,−2,E) reconnected to home.** After seven short-lived joins in the [previous interval](https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/traffic-39t/), both targets survived to the next home and the moving ant reached them on the next trip. A later trip brought them back by exchanging eleven poses.

[Illustrated summary](index.html) · [First return](notes/return.md) · [Second return](notes/exchange.md) · [Inverse histories](notes/reverse.md)

## The decisive turn

The two approaches with the lowest registered bound both read 9, then 0. Of 204 registered approaches across nine circuits, {sum(int(q['seen'])>0 for q in reg)} were seen by the first switch. The first switch at (38,2,S) joined the upper circuit for one state. The switch two moves later at (37,1,S) restored the connection. The first physical target reads were at 39,014,883,416,478 and 39,014,883,416,517. Clocks count moves completed before a read. The [short replay](examples/return40.py) and [Lean proof](lean/Return40.lean) separate actual visits from conditional tests on the two frozen layouts.

## A different return

At 39,117,280,675,316 a twelve-move trip brought an 868-pose circuit to home. It kept 857 of the former long circuit's poses and took eleven from the short one. [The exact exchange criterion](lean/Exchange40.lean) assumes the measured cyclic order. The detached piece must have eleven poses for the length to stay fixed.

The [complete-trip census](data/survey40.csv) examined {n:,} trips from the two home cuts. Of {total(sr,'twelve'):,} twelve-move trips, {total(sr,'shape'):,} had the specified opening colours and {total(sr,'ordered'):,} satisfied the cyclic order. Of those, {total(sr,'preserved'):,} preserved the original lengths. Among these, {total(sr,'length868'):,} had long length 868, {total(sr,'exact868'):,} of those had the example's exact twelve reads and {total(sr,'both868'):,} of the length-868 transfers carried both specified headings. The family was selected after observing this case.

## Where the growth sequence repeats

We searched independently inside each trillion-move window. The three changes are 4 to 8, 8 to 20 and 20 to 32. Repeated lengths are allowed between changes. Each upper four-cycle touched by a changed turn is counted once per trip. We follow each fixed heading on that square whose site and reflection stay unread. The count of paired headings can exceed the number of starting squares.

| Trillion moves | Touched squares | Pairs at 8 | Pairs at 20 | Pairs at 32 | Distinct starts reaching 32 |
|---|---:|---:|---:|---:|---:|
{data}

The earlier seven windows produced 19 distinct starts. All 19 went on to a physical visit, including the column-43 case in this interval. From the home starting the final growth trip to the home starting the visit trip, its gap was 73,011,595,268 moves. The next longest was 15,562,751,348. The median was {int(median(delays)):,} moves. The last window provided a twentieth case at (38,0,S). The next physical trip after reconnection visited both targets in this pair. Its approach also took 332 moves, yet [25 of 64 settings](data/contrast40.csv) differed from the column-43 result. This [further comparison](examples/contrast40.py) shows why the trip length alone cannot predict survival.

[Search code](code/motifs40.py) · [Paired replays](examples/growth40.py) · [First subsequent visits](data/nextvisit40.csv) · [Return trips](examples/nextvisit40.py)

A circuit is followed only while it stays entirely in the upper exterior, max(|x|, y) at least 27, with its reflected partner. A circuit that leaves this region, grows beyond the search limit, or crosses a window boundary can be missed. For a given square a changed turn on its sites is necessary for growth. The survey inspects both possible headings of every switched upper site before each trip and checks every outer colour, previous stamp and end count. The short replays verify selected trips. Exhaustiveness for the seven previous windows requires their separate raw ledgers. The 40-trillion archive includes the latest ledger and all selected examples. Neither the observed returns nor the intervention proportions establish a universal return law.

## The twelve edited histories

The [recovery method](notes/reverse.md) crosses the two points where the earlier calculation lost alignment. Each candidate is continued for up to twenty blocks of at least ten billion moves, stopping on whole trips. The new budget failures total {failed} of 12. Earlier measured prefix counts still exclude all twelve. These alternative histories are separate from the physical run.

## Physical checks and timing

The Ryzen resumed at (4,4,N) at 39 trillion, 56 moves into a trip. Its previous home was 38,999,999,999,944. At 40 trillion the pose was {status['pose']} with north, east, south and west numbered 0 through 3. The last complete home was {end:,}. [Endpoint checks](data/checks.csv) give {status['perimeter_departures']} perimeter departures and {status['reverse_departures']} departures on the reverse route. Of {len(gates)} departures at the 352 gate cells, {total(gates,'exit')} exited outward. Side 152 persisted. The [conditional 570-move test](data/conditional.csv) passed on all 101 copied fields. There was no natural side-153 arrival and no physical 153-to-154 interval to time.

### The eastern gates

[Two trips](examples/strip40.py), 892 and 596 moves long, accounted for eight exits at the inner gates. Each reached column 47. At (47,14) and (47,13) the digits advanced from 8 to 9 to 0. All three digits turn right. The first trip changed a different route at (46,11) and (47,12).

For entries from the west at rows 11, 13, 15 and 17, the minimum number of imposed entries to reach column 48 dropped from three to two. The unique shortest pair enters (46,11,E) twice. On the second local passage the ant reaches (48,13,E) in four moves. The test preserves five specified cells between passages except for the first passage's own writes. At other entry rows the bound can be shorter. The [conditional call](forecasts/strip40.txt) supplies no mechanism or date for the second entry. From the end of the second trip through 40 trillion, the number of subsequent physical departures on those five cells was {len(subsequent)}.

### Timing

Both reduced walks matched all 100 ten-billion-move endpoints. The 338-site stream also matched 1,245 departures. The early site record correctly called both switch reads and both target reads on the following trip before the corresponding physical records arrived. The second successful return was reconstructed after it occurred. In the [primary stream](data/timing40.csv), {total(a,'ahead_in_sample')}/{len(a)} calls and in the [338-site stream](data/readtiming40.csv), {total(b,'ahead')}/{len(b)} calls were ahead of a subsequent physical sample. Of the primary event calls with a later register row, {total(c,'passed')}/{len(c)} passed [both timing tests](data/advance-test40.csv). Late matches count only as replays. The samples compare recorded checkpoints and register clocks, not continuous wall-clock execution.

## Reproduce

Run the Python examples from the examples folder with Python 3.10 or later. Run the full archive from the directory containing report with Python 3.13 and a C++20 compiler. Use a fresh work directory. The default command is sh report/verify.sh.

- --lean builds and kernel-checks all {len((P/'lean/modules').read_text().split())} modules with Lean 4.35.0.
- --deep reconstructs the twelve homes and repeats the long reverse runs.
- --exchange repeats the twelve-step census across the entire trillion.
- --forecast regenerates both transcripts from the starting field.
- --ledger replays the physical trip selection.
- --waits, --vector and --search repeat the ancillary comparisons.

The [protocol](input/protocol.md) records the starting questions. The twelve-step census and six-site comparisons are exploratory follow-ups. Thanks to Tim McNamara for the [slow-grower census](https://github.com/timClicks/turmite-autoresearch) that motivated the study.
"""
    publish('README.md',txt)
    report_html(txt,sr,len(reached),len(groups))
    print('40T',status['pose'],n,'trips. Gates',len(gates),'outward',total(gates,'exit'),'earlier and new starts',len(groups),'paired visits',len(reached),'failures',failed)

def report_html(txt,sr,reached,groups):
    s="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Two ways back to home · RLLLLRRRRR</title>
<link rel="stylesheet" href="reader.css">
<style>
main{max-width:850px} svg{width:100%;height:auto}figure{margin:1.5em 0}figcaption{font-size:.95rem}td,th{font-variant-numeric:tabular-nums}table{width:100%}
</style><main>
<header><p class="tag">FIELD ATLAS &nbsp; / &nbsp; RLLLLRRRRR &nbsp; / &nbsp; 40 TRILLION</p>
<h1>Two ways back to home</h1>
<p class="lead">Seven connections broke before the ant got home. Then a turn at (37, 1) held long enough for the ant to visit both targets.</p>
<p>Liam Welsh · 26 December 2026 &nbsp; <a href="README.md">Results and reproduction</a></p></header>
<h2>Why the connection lasted</h2>
<p>Each letter represents a pair of cells. A filled square marks a turn that changed on the trip. The earlier F cut off both targets. In the later layout, C was enough to secure both targets whatever happened at D, E and F.</p>
<figure><svg viewBox="0 0 530 168" role="img" aria-label="Earlier A B C and F changed, both targets detached. Later A B and C changed, both connected."><g fill="#122f38" font-family="system-ui" font-size="19">"""
    for i in range(6):
        x=110+i*46
        s+=f'<text x="{x+15}" y="25" text-anchor="middle">{chr(i+65)}</text>'
        for j,mask in enumerate(['111001','111000']):
            y=44+j*63
            fill='#006c60' if mask[i]=='1' else '#fcfaf3'
            s+=f'<rect x="{x}" y="{y}" width="30" height="30" rx="4" stroke="#006c60" stroke-width="2" fill="{fill}"/>'
    s+=f"""<text x="0" y="66">Earlier</text><text x="0" y="129">Later</text><text x="395" y="66">Detached</text><text x="395" y="129">Connected</text></g></svg>
<figcaption>Of 64 settings preserving each approach, 10 connected the targets on the earlier board and 43 on the later board. These are conditional comparisons.</figcaption></figure>
<p><a href="notes/return.md">The six switches</a> · <a href="examples/return40.py">Short replay</a> · <a href="lean/Return40.lean">Proof</a></p>
<h2>Eleven poses traded places</h2>
<p>A later twelve-move trip delivered an 868-pose circuit to home. It replaced eleven poses and kept 857. The new home route visited both targets. The detached route had exactly twelve poses.</p>
<table><thead><tr><th>Measured twelve-move family</th><th>Trips</th></tr></thead><tbody>"""
    for desc,key in [('Opening digits','shape'),('Four arcs in order','ordered'),('Lengths preserved','preserved'),('Long circuit of length 868','length868'),('Both targets carried home at length 868','both868')]:
        s+=f'<tr><td>{desc}</td><td>{total(sr,key):,}</td></tr>'
    s+=f"""</tbody></table>
<p><a href="notes/exchange.md">Arc lengths</a> · <a href="examples/exchange40.py">Short replay</a> · <a href="lean/Exchange40.lean">Proof</a></p>
<h2>How often did the circuits grow in the same way?</h2>
<p>Across eight separate trillion-move windows, {groups} distinct starts showed the sequence 4 → 8 → 20 → 32 in the outer band. By the end of the run {reached} had a physical return for every tracked upper heading. The search excludes circuits that leave the band.</p>
<p><a href="examples/growth40.py">Growth replays</a> · <a href="data/nextvisit40.csv">Subsequent visits</a> · <a href="notes/reverse.md">Twelve alternative histories</a></p>
<h2>Side 152 at forty trillion</h2>
<p>All 101 conditional checks reproduced 570 moves on copies. The physical test still needs an arrival on side 153 and a second arrival on side 154.</p>
<p><a href="README.md">Forecast timing and limitations</a> · <a href="data/checks.csv">Physical record</a> · <a href="https://github.com/timClicks/turmite-autoresearch">Tim McNamara’s census</a></p>
</main></html>
"""
    publish('index.html',s)
if __name__=='__main__':main()
