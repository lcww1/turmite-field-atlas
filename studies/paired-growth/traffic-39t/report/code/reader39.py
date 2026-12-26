"""Render the reproducible report from the saved evidence."""
from pathlib import Path
from html import escape
from observe import read,need
import sys,csv
P=Path('report')
def data(k):return read(P/'data'/(k+'.csv'))
def write(p,body):
    f=P/p
    if '--check'in sys.argv:need(f.read_text()==body,p)
    else:f.write_text(body)
def add(rows,k):return sum(int(r[k])for r in rows)
def main():
    z=data('checks');s=data('guard-score');d=data('compare39');win=data('windows39')
    ex=data('exchanges39');fam=data('transfer39')[-1];a=data('current-blocks33')
    y=data('readtiming39');t=data('timing39');u=data('projection39')[-1]
    n=add(ex,'trips');moves=add(ex,'transfers')
    checked=sum(q['direct']=='transition'for q in d)
    poses=sum(int(q['seen'])>0 for q in s)
    branches=add(s,'first')
    ords=add(y,'ahead');direct=add(t,'ahead_in_sample')
    seen=[q for q in read(P/'raw/walk.links') if (int(q['x']),int(q['y'])) in [(45,1),(45,-2)]]
    snap=z[-1];end=int(snap['clock']);pose=snap['pose']
    need(len(z)==101 and end==39*10**12 and len(ex)==100 and len(d)==103)
    need(len(data('windows39'))==7 and int(fam['transfers'])==moves)
    need(len(read(P/'reference/next-ports.csv'))==198)
    need((P/'data/proof.log').read_text().rstrip().endswith('Kernel check passed.'))
    names=(P/'lean/modules').read_text().split()
    ports=', '.join(q['pose'] for q in s if int(q['seen'])>0)
    lines=[f"""# Three counts rule out 103 alternative histories

Liam Welsh (lcww1) · 26 December 2026 · RLLLLRRRRR · 39 trillion moves

**Three measurements of directional traffic outside the edited cells exclude every remaining eight-cell alternative from the 38-trillion study.** The last fails after move 1,232,797,594,214. This uses the recorded earlier walk. It does not establish a general uniqueness theorem for arbitrary count fields.

## What changed

- [Prefix traffic](notes/traffic.md) uses three cumulative inequalities. A second west-to-south turn at (−37,0), 1,104 moves after the first, exceeds the last alternative’s budget. The two earlier witnesses are a north-to-east turn at (−42,−2) and a west-to-south turn at (47,−12).
- [Ordered turn comparisons](notes/optimisation.md) give a different minimum for each starting window and required redundancy. Two disjoint sets of 36 recent questions tolerate one erasure. One earlier gate read alone suffices when it is in range.
- [Reverse the edited trajectory](notes/undo.md) without requiring an earlier measured turn at a gate. The ten-billion-move tests expose {checked} contradictions. They agree with the corresponding boundary replays. The latter find 91 contradictions in all. Twelve lose alignment at both cuts. The exclusions overlap.
- [Three-pose transfers](notes/transfer.md) recur {moves:,} times in the tested local family, including {int(fam['count388']):,} transfers of length 388. Of these, {int(fam['exact388']):,} have the same four readings 8,0,0,8 as the earlier case.

## Seven connections without a return visit

On trip 62,021,552,085 both (43,1) and (43,−2) read 9 and advanced to 0. The turn remained right, but another read would switch it. The two headings ended the trip in separate four-cycles. [Three later trips](data/trips39.csv) enlarged the circuits to 8, then 20, then 32 poses. They joined the frozen home circuit [seven times](data/spans39.csv) for 2, 2, 8, 4, 1, 3 and 9 states. None of those joins survived the return home. The full outer log excludes intervening switches on the two circuits. Neither cell was read again.

At the last home, including those two 32-pose circuits raises the registered set to nine loops and [204 possible approaches](data/next-bounds.csv). The lowest two strengthened bounds concern (37,1,S) and (38,2,S). Each starts at 9 and would need two departures, reading 9 then 0. Earliest permitted switch rank 28 is a lower bound from that home, not a forecast of the waiting time.

## Physical walk

The Ryzen started at 38 trillion at (2,0,S). Complete trips are counted from the preceding home at 37,999,999,999,992. The first eight moves of that trip were already complete. At {end:,} moves the pose is {pose}, headings numbered north, east, south, west from zero. The last home is {int(snap['last_home']):,}. There were {n:,} complete trips between the two home cuts.

Side 152 remained unchanged. The perimeter and reverse route recorded no departures. One trip met four of the 352 gate headings, at (46,9), (46,8), (46,−9) and (46,−10). All four turned right on digits 6, 8, 8 and 6. None exited outward. The conditional 570-move route passed all 101 snapshot checks on copies. A natural arrival at side 153 and the interval from there to side 154 remain unobserved.

The seven registered loops comprise one 804-pose circuit and six four-cycles. Of 198 registered approaches, {poses} were seen by the first switch or cutoff. These were two reads at (43,0,E) and three at (43,1,S). There were {branches} first switches. The two old disputed gate cells recorded {len(seen)} departures. The three tracked headings recorded {sum(add(a,k+'_visits')for k in ('centre','western','marker'))} physical visits.

The primary forecast recorded {direct}/{len(t)} entries while the later sampled physical logs were still behind. The 298-site forecast recorded {ords}/{len(y)} on the same criterion. All 100 primary endpoint forecasts matched. Four were not ahead by the later-sample criterion. These are sampling-order checks. At the physical endpoint {int(u['reads']):,} watched departures were reconciled against the raw register, outer stream and 101 fields. Applied afresh at 38 trillion, {u['distinguished']} of the 103 offsets would have changed a turn, leaving {103-int(u['distinguished'])} indistinguishable on this new interval alone. This last test concerns diagnostic perturbations at 38 trillion, not continuations of the old histories.

## Reproduce

Open [the illustrated report](index.html) or [the small examples](examples/index.html). Use Python 3.10 or later for the portable examples. The full checks were run with Python 3.13 and a C++20 compiler. From the directory containing report, run `sh report/verify.sh`. It checks the manifests, examples, endpoint, score tables and boundary replays. It writes scratch under work. Use fresh scratch for an independent run.

| Option | Additional work |
|---|---|
| `--deep` | Replay up to ten billion inverse moves per edit and the full prefix crossing block. |
| `--inner` | Regenerate all 127 lower-radius reference blocks from their home fields. |
| `--exchange` | Repeat the complete trip census and verify the per-block digests. |
| `--forecast` | Regenerate both forecast streams without supplying later fields. |
| `--ledger` | Regenerate the independent selection of physical trips. |
| `--waits --vector --search` | Repeat the waiting-time, vector and translated-control tests. |
| `--lean` | Build all {len(names)} Lean modules and run leanchecker with Lean 4.35.0. |

[The protocol](input/protocol.md) predates the physical extension. [The kernel log](data/proof.log) covers the historical and new conditional results. Lean does not certify the raw simulations, the empirical table inputs or the wall-clock ordering.

[The 38-trillion release](https://github.com/lcww1/turmite-field-atlas/releases/tag/r10-gate-38t-20261226) contains the discovery set and the original switch example. Credit to Tim McNamara for the slow-grower census and the motivating [turmite-autoresearch](https://github.com/timClicks/turmite-autoresearch) work. The follow-up calculations and interpretation are Liam Welsh’s.
"""]
    write('README.md',''.join(lines))
    rows=''.join('<tr><td>'+format(int(q['least_start']),',')+'</td><td>'+format(int(q['last_start']),',')+'</td>'+''.join('<td>'+q['k'+str(k)].replace('-','—')+'</td>' for k in range(1,7))+'</tr>'for q in win)
    body=f"""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Three counts settle 103 histories · RLLLLRRRRR</title>
<link rel="stylesheet" href="reader.css"><main>
<header><p class="tag">FIELD ATLAS &nbsp; / &nbsp; RLLLLRRRRR &nbsp; / &nbsp; 39 TRILLION</p>
<h1>Three counts settle<br>103 alternative histories</h1>
<p class="lead">The decisive evidence came from a cell none of the edits changed. At (−37, 0), a second west-to-south turn spent a transition the last alternative could only afford once.</p>
<p>Liam Welsh · 26 December 2026 &nbsp; <a href="README.md">Methods and reproduction</a> · <a href="examples/index.html">Small examples</a></p></header>
<h2>Four departures, three comparisons</h2>
<p>Each candidate is a proposed visit-count field at 34 trillion. It fixes how often each direction and turn could have occurred. Every earlier occurrence must fit that total. The exclusions in these three rows overlap.</p>
<div class="scroll"><table><thead><tr><th>Cell</th><th>Motion</th><th>Pre-read clock</th><th>Excluded</th></tr></thead>
<tbody><tr><td>(47, −12)</td><td>W → S</td><td>7,989,449</td><td>2</td></tr>
<tr><td>(−42, −2)</td><td>N → E</td><td>460,487,117,516</td><td>100</td></tr>
<tr><td>(−37, 0)</td><td>W → S twice</td><td>1,232,797,593,109<br>1,232,797,594,213</td><td>4</td></tr></tbody></table></div>
<p>All 103 are ruled out after <b>1,232,797,594,214 moves</b>. No one of the 80,256 possible transition counts distinguishes two of edits 1, 10 and 11 together. Three is the minimum for this test. <a href="notes/traffic.md">How traffic is recovered</a> · <a href="data/prefix39.csv">Witnesses</a> · <a href="lean/Prefix39.lean">Lean</a></p>
<h2>How many individual turns?</h2>
<p>Now restrict the evidence to a turn indexed by site and visit depth. Read each row as a possible start of the archive, with its end fixed just before 34 trillion. Column <i>k</i> asks for at least <i>k</i> disagreements against every one of the original 103 edits. A dash means impossible.</p>
<div class="scroll"><table><thead><tr><th>Earliest start</th><th>Latest start</th><th>1</th><th>2</th><th>3</th><th>4</th><th>5</th><th>6</th></tr></thead><tbody>{rows}</tbody></table></div>
<p>For the recent window, 36 questions suffice. A second set of 36 protects against a single missing comparison. Looking back far enough makes four universal gate questions available. <a href="notes/optimisation.md">Derivation</a> · <a href="data/questions39.csv">All 540 questions</a> · <a href="lean/Windows39.lean">Lean</a></p>
<h2>How far does reversal alone get?</h2>
<div class="bar" aria-label="91 contradictions and 12 unaligned"><b>91</b><span>12</span></div>
<p>The boundary replays exhaust a candidate’s own transition budget in <b>91</b> cases. In the other twelve the inner paths stop agreeing. A smaller boundary lets us go further, but the twelve remain unresolved by this method. The ten-billion-step direct tests reproduce {checked} of the failures. <a href="notes/undo.md">Clock shifts and limits</a> · <a href="data/compare39.csv">Every case</a> · <a href="lean/Shell39.lean">Lean</a></p>
<h2>Seven connections without a return visit</h2>
<p>Two reads of 9 left (43,1) and (43,−2) one visit from a turn change. Their headings broke away from home, then occupied larger and larger circuits. None of the seven temporary connections survived to a home boundary.</p>
<div class="scroll"><table><tr><th>Home clock</th><th>Closing lengths</th><th>Connection durations</th></tr>
<tr><td>38,846,683,606,696</td><td>4 + 4</td><td>Initial separation</td></tr>
<tr><td>38,860,736,695,064</td><td>8 + 8</td><td>2, 2</td></tr>
<tr><td>38,941,274,601,000</td><td>20 + 20</td><td>8, 4</td></tr>
<tr><td>38,941,871,821,064</td><td>32 + 32</td><td>1, 3, 9</td></tr></table></div>
<p>Those connections account for 29 states, with zero physical rereads. The endpoint has nine monitored loops and 204 candidate approaches. The two lowest strengthened bounds belong to (37,1,S) and (38,2,S). <a href="data/spans39.csv">Seven intervals</a> · <a href="data/next-bounds.csv">Next bounds</a> · <a href="examples/thread39.py">Replay</a></p>
<h2>What recurred on the new trillion?</h2>
<p>Across {n:,} complete trips we counted {moves:,} paired transfers in the tested family. A circuit of length 388 changed hands {int(fam['count388']):,} times. The exact read pattern 8,0,0,8 occurred {int(fam['exact388']):,} times among those. The first at 38,000,243,087,956 retained 385 poses. <a href="notes/transfer.md">Three-pose exchange</a> · <a href="data/transfer39.csv">Counts</a></p>
<p>At 39 trillion moves the natural walk remained on <b>side 152</b>. All 101 copied fields reproduce the 570-move route from a supplied approach. The actual side 153 to 154 interval is still untested. Of 198 registered approaches, {poses} were seen before a switch or the endpoint. The old disputed pair was read {len(seen)} times. Four of the 352 outer gate headings were reached on one trip. <a href="data/gate39.csv">All four stayed inside</a>.</p>
<p>Both reduced forecasts were checked against the physical run. The separate site forecast matched {int(u['reads']):,} watched departures. Fresh edits at 38 trillion would have been distinguishable in {u['distinguished']} of 103 cases. <a href="data/guard-score.csv">Approaches</a> · <a href="data/projection39.csv">Controls</a> · <a href="data/checks.csv">Physical checks</a></p>
<footer>Based on the census by <a href="https://github.com/timClicks/turmite-autoresearch">Tim McNamara</a>. See also the <a href="https://lcww1.github.io/turmite-field-atlas/studies/paired-growth/gate-38t/">38-trillion study</a>.</footer>
</main></html>"""
    write('index.html',body)
    import re
    for href in re.findall('href="([^"]+)"',body):
        if not href.startswith('https://'):need((P/href).exists(),href)
    print('Report checked',end,n,moves,checked,poses,branches,ports[:100])
if __name__=='__main__':main()
