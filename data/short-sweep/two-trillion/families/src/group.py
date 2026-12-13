"""Future words interleaved for throughput. Selection and detector settings are unchanged."""
import csv
from pathlib import Path
def rows(name):
    with Path('data',name+'.csv').open() as f:return list(csv.DictReader(f))
anchors={q['word']:q for q in rows('anchors')}
before={q['word']:q for q in rows('before')}
active={'LLLLLLLLRRL','LLLLLRRLLLLL','LLLLRLLRLLLL','LRRLLLLLR'}
idle=[q['word']for q in sorted(rows('panel'),key=lambda r:(int(r['rank']),r['family'])) if q['word']not in active and not before[q['word']]['period']]
small=[w for w in idle if anchors[w]['steps']=='100000000' and max(int(anchors[w][k])for k in ('width','height'))<=1100]
# Separate group members in the original queue so that later launches can skip completed companions.
n=len(small)//3
for triple in zip(small[:n],small[n:2*n],small[2*n:3*n]):
    print(*triple)
