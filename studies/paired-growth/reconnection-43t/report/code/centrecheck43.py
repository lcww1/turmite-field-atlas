"""Check two physical centre arrivals and the registered opening."""
from pathlib import Path
from results43 import read,save,P
import subprocess,sys,json
from observe import records,pose,board
from walk21 import digitfield,ix
from centre43 import STARTS,boards,trip,need,idx,step,C,check
def main():
    events,loop=check()
    snapshots=boards()
    spans=[]
    for u,n,d in zip(STARTS,(1,2,2),snapshots,strict=True):
        s=u;expected=[]
        for _ in range(n):
            poses,f,sw=trip(d)
            for v in poses:
                if max(abs(v[0]),v[1],-1-v[1])>=27:expected.append((s,*v,d[idx(v)],u))
                s+=1;step(d,v,True)
            need(d==f);u=s
        spans.append(expected)
    raw=P/'raw/walk'
    if '--forward'in sys.argv:
        total=0
        for u,d in zip(STARTS,boards(),strict=True):
            q=max((r for r in records(raw)if r['t']<u),key=lambda r:r['t'])
            total+=u-q['t']
            v=(str(u-q['t'])+' '+str(ix(pose(q)))+' '+str(q['h'])+'\n').encode()+digitfield(board(q))
            need(subprocess.check_output(['work/front43'],input=v)==d)
        print('Replayed',total,'moves to recover three centre boards.')
    evidence=[];first=[];middle=[];arrivals=[]
    with raw.with_suffix('.outer').open()as file:
        next(file)
        for line in file:
            t,x,y,h,c,_,u=map(int,line.split(','))
            if (x,y,h)==C:arrivals.append((t,c))
            if t<STARTS[0]+242 and (x,y)==(43,1):first.append((t,h,c))
            if events[1][0]<t<events[2][0] and (x,y) in {p[:2]for p in loop}:middle.append((t,x,y,h,c))
            if any(e[0][0]<=t<=e[-1][0]for e in spans):
                evidence.append((t,x,y,h,c,u))
    need(evidence==sum(spans,[]))
    need(first==[(42384074790530,2,8),(42384229625238,2,9)])
    need(arrivals==[(42699116085528,6),(42741737212364,7)])
    need([q[-1]for q in middle]==[6,5,7,8])
    need(all(q[-1] not in (0,4)for q in middle))
    times=read(P/'data/timing43.csv')
    matched={}
    for i,line in enumerate((P/'forecasts/advance43.jsonl').read_text().splitlines()):
        a=json.loads(line)
        for name,t,event,v,c in a['call'].get('events',[]):
            if name=='centre':matched[t,event,tuple(v),c]=int(times[i]['ahead_in_sample'])
    need(all(q in matched for q in events))
    save('centreEvents',[dict(t=t,kind=kind,pose=p,read=c,ahead=matched[t,kind,p,c])for t,kind,p,c in events])
    save('loopTouches',[dict(t=t,pose=(x,y,h),read=c)for t,x,y,h,c in middle])
    print('Centre trajectory',len(evidence),'outer departures matched. Selected events ahead',sum(matched[q]for q in events),'of',len(events))
if __name__=='__main__':main()
