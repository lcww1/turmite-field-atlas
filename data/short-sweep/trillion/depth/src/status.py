from pathlib import Path
from collections import Counter
import time,datetime,sys
live=Path(__file__).resolve().parents[1]/'work/live'
if not (live/'start').exists():sys.exit('Waiting for start')
a={p.stem:p.read_text().split() for p in live.glob('*.progress')}
n=sum(int(v[1]) for v in a.values())
e=time.time()-float((live/'start').read_text())
rate=n/e
print(datetime.datetime.now(datetime.timezone.utc).isoformat(),'UTC')
print('States',dict(Counter(v[0] for v in a.values())), 'queued',95-len(a))
print('Historical checks',sum(min(len(p.read_text().splitlines()),65) for p in live.glob('*.samples')),'of 6175')
print(f'{n:,} / 95,000,000,000,000 moves ({n/95e10:.3f}%) in {e/3600:.3f} h, {rate/1e9:.3f} Gmoves/s')
if n:print(f'At this rate {(95e12-n)/rate/3600:.2f} h left before analysis. Excludes slowdowns, interruptions and early exits.')
if '-v' in sys.argv:
    for w,v in sorted(a.items()):print(w,*v)
