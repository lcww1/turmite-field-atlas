"""Compare physical departures, focus records and full counter increments on the west."""
from score60 import *
from prepare import ring as layer
from observe import board
def main():
    records0=[r for r in records('report/raw/walk') if r['kind']in ('I','C')]
    initial=board(records0[0]);end=board(records0[-1])
    start=board(records0[0],True);last=board(records0[-1],True)
    target={(-39,y)for y in range(-26,26)if 22<=max(y,-1-y)<=25}
    layers={p:i for i in range(17) for p in layer(i)}
    check(len(target)==8 and all(initial[p]%10==0 for p in target))
    totals=Counter();changes=Counter();prior={p:start[p][1]-1 for p in layers};first={};details=[]
    focus=[r for r in parse(P/'raw/walk.focus') if (int(r['x']),int(r['y']))in target and r['departure']=='1']
    seq=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            t,x,y,h,c,prev,u=map(int,line.split(','))
            p=x,y
            if p not in layers:continue
            check(c==(initial[p]+totals[p])%10 and prev==prior[p],t,p,prev,prior[p])
            first.setdefault(p,(t,h));totals[p]+=1;changes[p]+=int(c in(0,4));prior[p]=t
            if p in target:seq.append((t,x,y,h,c,prev,u))
            details.append(dict(t=t,home=u,x=x,y=y,h=h,layer=layers[p],digit=c,after=(c+1)%10,
                turn=R[c],future=R[(c+1)%10],watched=int(p in target)))
    check(seq==[tuple(int(q[k])for k in ['t','x','y','h','read','previous','home'])for q in focus])
    for p in layers:check(totals[p]==end[p]-initial[p] and prior[p]==last[p][1]-1,p)
    report=[]
    for p in sorted(target):
        t,h=first.get(p,('',''))
        report.append(dict(x=p[0],y=p[1],initial=initial[p]%10,departures=totals[p],
              first=t,heading=h,turn_changes=changes[p],final=end[p]%10))
    save('western',list(report[0]),report)
    if details:save('edge',list(details[0]),details)
    print('8 western sites',len(set(target)&set(first)),'revisited, total',len(seq),'departures')
    print('Through layer 16',Counter(r['layer']for r in details),'turn changes',sum(changes.values()))
if __name__=='__main__':main()
