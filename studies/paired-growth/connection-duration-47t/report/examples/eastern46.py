"""How (48,7,E) became reachable. Python 3.10+, standard library only.
The 23 selected natural trip starts were recovered from a separate full walk.
Only the full archive screens the intervening gaps and proves coverage.
"""
from span44 import *
import csv
Z=(48,7,1)
def radius(loop):
    return min(max(abs(x),y,-1-y)for x,y,h in loop)
def trace(t,rank,d,original):
    p=H;f=bytearray(d);before=ring(d,Z)
    attached=H in before;events=[];start=t;steps=[]
    while True:
        c=f[idx(p)];v=p;steps.append((p,c))
        if p==Z:events.append((t,'read',*p,c))
        p=step(f,p,True)
        if c in (0,4):
            linked=Z in ring(f)
            if linked!=attached:
                events.append((t,'join'if linked else 'cut',*v,c))
            attached=linked
        t+=1
        if p==H:break
        check(t-start<40128)
    after=ring(f,Z)
    check((H in after)==attached)
    m=Counter(r[1]for r in events)
    return dict(home=start,end=t,trip=rank,prior=len(before),after=len(after),
        radius_before=radius(before),radius_after=radius(after),
        original_kept=len(set(after)&original),joins=m['join'],cuts=m['cut'],
        reads=m['read'],connected=int(attached)),events,f,after,steps
def run(frames):
    frames=list(frames);check(len(frames)==23)
    original=set(ring(frames[0][-1],Z));check(len(original)==32)
    events=[];summary=[];previous=None
    for i,(t,k,d)in enumerate(frames):
        if i:
            check(previous==ring(d,Z))
            if t==summary[-1]['end']:check(f==d and k==summary[-1]['trip']+1)
        row,marks,f,previous,steps=trace(t,k,d,original)
        check(marks)
        if i<20:
            check(row['joins']==row['cuts'] and row['connected']==0 and row['original_kept']==32)
            check(row['radius_after']<=row['radius_before'])
        if i==19:
            check((0,0,2)in previous and H not in previous and len(previous)==380)
        if i==20:
            check(steps==[(H,0),((1,0,1),8),((1,-1,2),8),((0,-1,3),0)])
            check(marks==[(45223093019140,'join',*H,0)]and row['connected']==1)
        events+=marks;summary.append(row)
    check(events[0]==(45218309932811,'join',44,3,1,0))
    check(sum(q['joins']for q in summary[:20])==sum(q['cuts']for q in summary[:20])==34)
    check([r for r in events if r[1]=='read']==[(45223093019287,'read',*Z,1),(45223093019655,'read',*Z,3)])
    check(summary[-1]['after']==36 and summary[-1]['radius_after']==44)
    return summary,events
def main():
    p=Path(__file__)
    summary,events=run(iter_unpack('<QQ20064s',decompress(p.with_suffix('.gz').read_bytes())))
    with p.with_suffix('.csv').open()as f:
        check(list(csv.DictReader(f))==[{k:str(v)for k,v in r.items()}for r in summary])
    print('Trip                   size      radius    original kept   joins   cuts  reads')
    for a in summary:
        print(a['home'],str(a['after']).rjust(12),str(a['radius_after']).rjust(10),str(a['original_kept']).rjust(14),
              str(a['joins']).rjust(9),str(a['cuts']).rjust(5),str(a['reads']).rjust(5))
    print('34 failed contacts. Origin joined on a four-step trip. Reads at',*[r[0]for r in events if r[1]=='read'])
if __name__=='__main__':main()
