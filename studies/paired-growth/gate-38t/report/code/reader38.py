"""Produce the local reader from verified tables. No outside resources."""
from pathlib import Path
from collections import Counter
import sys,csv,html
P=Path("report")
def read(k):
    with (P/k).open()as f:return list(csv.DictReader(f))
def data(k):return read('data/'+k+'.csv')
def a(x):
    return html.escape(str(x))
def build():
    fields=read('raw/walk.csv')
    stop=fields[-1];checks=data('checks');q=checks[-1]
    assert int(stop['t'])==38000000000000 and len(checks)==101
    side=int(stop['side']);rank=int(q['rank'])
    trials=data('conditional')
    gate=data('first38')
    events=data('relay38')
    sources=data('next-seeds')[-1]
    choices=data('questions38')
    inverse=Counter(r['test']for r in data('inverse38'))
    assert inverse=={'open':103,'transition':8} and sum(int(r['chosen'])for r in choices)==36
    first=data('projection38')[0];last=data('projection38')[-1]
    assert first['histories']=='3'and last['histories']=='1'
    timed=''
    for k,key,model in [('timing38','ahead_in_sample','Three target poses'),('readtiming38','ahead','77 watched sites')]:
        rows=data(k);b=[r for r in rows if r['kind']=='block'];e=[r for r in rows if r['kind']!='block']
        assert len(b)==100
        timed+=f'<tr><td><a href="data/{k}.csv">{model}</a></td><td>{len(b)} / 100</td><td>{len(e)}</td><td>{sum(int(r[key])for r in rows)} / {len(rows)}</td></tr>'
    doors=''
    for i,r in enumerate(events):
        x=int(r['first_x']);n=int(r['after'])
        doors+=f"""<tr><td>{i+1}</td><td>{int(r['home']):,}</td><td>({x}, {r['first_y']})</td><td>{r['joins']}</td><td>{r['losses']}</td><td><div class="track"><b style="width:{n/4}%"></b><span>{n}</span></div></td></tr>"""
    limit='The 570-move prediction is still untested. Neither natural landing occurred.'
    if side>=153:
        limit='Check the natural first arrivals in the event ledger.'
    duration=Counter(int(x['duration'])for x in data('spans38'))
    assert max(duration)==71 and sum(duration.values())==26
    assert (P/'data/proof.log').read_text().strip().endswith('Kernel check passed.')
    return f"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>One turn decides the gate · RLLLLRRRRR</title>
<style>
*{{box-sizing:border-box}}body{{margin:0;background:#f8f6ee;color:#193833;font:17px/1.6 system-ui,sans-serif}}
main{{max-width:1000px;padding:3em max(1.1rem,5vw);margin:auto}}h1,h2{{font-family:Georgia,serif;line-height:1.07;letter-spacing:-.035em;font-weight:500}}h1{{font-size:clamp(2.65rem,6vw,4.8rem);margin:.32em 0}}h2{{font-size:2.1rem;margin:1.5em 0 .4em}}a{{color:#065c5a;text-underline-offset:.2em}}p{{max-width:72ch}}small{{font-size:.79rem;letter-spacing:.1em;text-transform:uppercase;font-weight:650}}
.intro{{font:1.36rem/1.45 Georgia,serif}}.pill{{background:#08554c;border-radius:6px;padding:.5rem .85rem;color:white;display:inline-block;text-decoration:none;font-weight:600;margin:.25rem .8rem .25rem 0}}
.wrap{{overflow-x:auto}}table{{width:100%;border-collapse:collapse;font-size:.92rem;font-variant-numeric:tabular-nums}}td,th{{text-align:left;white-space:nowrap;border-bottom:1px solid #bdccc2;padding:.55em .7em .55em 0}}.track{{display:flex;gap:.3em;align-items:center;min-width:130px}}.track b{{display:inline-block;background:#cf9468;height:.6em}}tr:last-child .track b{{background:#07655b}}aside{{border-left:4px solid #b76932;padding:.75em 1.1em;background:#fffdf6;max-width:72ch}}footer{{margin-top:3em;padding:1.2em 0;border-top:1px solid #a2b6ac}}summary{{cursor:pointer;color:#065c5a;font-weight:600}}
</style><main>
<small>Liam Welsh · RLLLLRRRRR · 26 December 2026</small>
<h1>One turn decides the gate</h1>
<p class="intro">The western target alone shared the frozen home circuit at all six disputed instants. We predicted how the walk would reveal it. An older right turn could have settled it sooner.</p>
<a class="pill" href="examples/index.html">Try the gate experiment →</a><a href="README.md">Reproduce the study</a>
<h2>What did the ant do?</h2>
<p>The unresolved question concerned a 348-move trip starting at 35,581,028,190,820. At six states of that trip, the path alone still allowed three different answers at the 37-trillion cut. Two gates control the difference. A frozen circuit follows the current turns without updating any colours.</p>
<div class="wrap"><table><tr><th>Gate read</th><th>First distinguishing position</th><th>Position</th><th>Histories left</th></tr>
<tr><td>(45, 1) · 1</td><td>{int(gate[0]['position_clock']):,}</td><td>(46, 1)</td><td>2</td></tr>
<tr><td>(45, −2) · 1</td><td>{int(gate[1]['position_clock']):,}</td><td>(45, −3)</td><td>1</td></tr></table></div>
<p>Each gate turned left. With equal reflected digits at home the first position alone suffices. <a href="notes/inference.md">Read the argument</a> or check <a href="data/projection38.csv">all 101 fields</a>.</p>
<h2>How much history matters?</h2>
<p>At either gate five digits fit the first two observed turns after 34 trillion. The three most recent right turns before the cut still allow 8 and 9. The fourth previous right turn alone selects 9. At the upper gate that was move <b>31,797,232,740,538</b>. The archive supplies the visit ordinal as well as the turn.</p>
<p>The <a href="notes/traffic.md">crossing-count test</a> rules out the earlier eight-cell example. Its proposed count at (44, 0) requires −2 crossings. A four-cell alternative survives that calculation but contradicts an earlier transition forced by reversibility.</p>
<aside>In the bounded search, {inverse['open']} edits passed one billion inverse steps. Excluding all of them by direct turn comparisons in the recent window requires exactly 36 questions. One older gate turn excludes the whole set. The <a href="notes/cover.md">minimum</a> concerns those edits and that window. Passing a finite test does not establish reachability.</aside>
<h2>Why 26 connections broke</h2>
<p>The forecast 44-pose loop first opened at (42, 4) on trip 2,505,308,566 after the cut. The link disappeared after 71 moves. Each of the first 26 connections was lost before the next trip could use it. On the last four-move preparation trip two switches beside home exchanged three poses and kept the large circuit at 388. The very next trip followed it through both gates.</p>
<details open><summary>Fourteen trips that changed the gate circuit</summary><div class="wrap"><table>
<tr><th>Trip</th><th>Start</th><th>First switch</th><th>Joins</th><th>Losses</th><th>Length on return</th></tr>{doors}</table></div></details>
<p><a href="notes/relay.md">How the last trip worked</a> · <a href="examples/switches38.csv">112 turn changes</a> · <a href="data/spans38.csv">Brief connections</a> · <a href="lean/Relay38.lean">Transfer theorem</a></p>
<h2>Growth and the physical clock</h2>
<p>The Ryzen walked every move from 37 to 38 trillion. It completed {rank:,} trips in that interval. The endpoint is ({stop['x']}, {stop['y']}, {'NESW'[int(stop['h'])]}) on side <b>{side}</b>. {limit}</p>
<p>There were {int(q['perimeter_departures']):,} perimeter departures and {int(q['reverse_departures']):,} reverse-path departures. The supplied approach gave the expected trace on {sum(int(r['reads'])==1 and int(r['turns'])==1 for r in trials)} of {len(trials)} fields. Those are conditional tests. The final field registers {sources['ports']} approaches on {sources['loops']} loops.</p>
<p><a href="raw/walk.csv">Physical log</a> · <a href="data/checks.csv">Movement checks</a> · <a href="data/conditional.csv">Conditional approaches</a> · <a href="data/next-bounds.csv">Updated bounds</a></p>
<h2>What was known in advance?</h2>
<div class="wrap"><table><tr><th>Forecast</th><th>Matched fields</th><th>Trip calls</th><th>Sample still behind</th></tr>{timed}</table></div>
<p>Each calculation started at 37 trillion and assumed home reflection and the existing bounds. The final column counts calls followed by a physical log sample whose last checkpoint and last sparse entry were both earlier than the predicted clock. The log may trail the processor. Correctness is checked separately. The inverse tests and the explanation of the 26 intervals are retrospective.</p>
<p><a href="input/protocol.md">Protocol</a> · <a href="forecasts/advance38.jsonl">Target changes</a> · <a href="forecasts/reads38.jsonl">Site forecasts</a> · <a href="data/predictions33.csv">Waiting-time tests</a> · <a href="data/proof.log">Kernel log</a> · <a href="SHA256SUMS">Checksums</a></p>
<footer>Study by Liam Welsh (lcww1). Thanks to Tim McNamara for the <a href="https://github.com/timClicks/turmite-autoresearch">slow-grower census</a>. <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/bypass-37t/">Earlier study</a></footer></main></html>
"""
if __name__=='__main__':
    f=P/'index.html';s=build()
    if '--check'in sys.argv:
        if f.read_text()!=s:raise ValueError('study changed')
    else:f.write_text(s)
