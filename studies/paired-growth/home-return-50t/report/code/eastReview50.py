"""Retrospective eastern connections on every affected trip, regardless of radius."""
from cohort47 import *
from collections import Counter
from inner47 import dataset
def analyse(frames):
    Z=Q['east'];rows=[];episodes=[];active=None;reads=0;seen=[]
    for u,v,k,mask,d in frames:
        if not(mask&8):continue
        b=bytearray(d);p=H;old=ring(d,Z);on=H in old
        check(on==(active is not None))
        if on:check(active['close']==u and active['carried']==1)
        furthest=0;opens=cuts=hit=0;started=len(episodes)
        for t in range(u,v):
            q=p;digit=b[idx(q)]
            furthest=max(furthest,max(abs(q[0]),q[1],-1-q[1]))
            if q==Z:
                check(active is not None and t==u+active['distance'] and active['close']==u)
                active.update(read=t,read_digit=digit);reads+=1;hit+=1;seen.append((u,t,'read'))
            p=step(b,q,True)
            if digit not in (0,4):continue
            circle=ring(b);was=active is not None
            if Z in circle and not was:
                opens+=1;seen.append((u,t,'join'))
                n=circle.index(Z);at=circle.index(p)if p!=H else len(circle)
                check(n<at)
                pref=circle[:n];tail=circle[at:]
                check(len(tail)==v-t-1)
                count=Counter();index={idx(w)for w in pref};clash=[]
                for delay,w in enumerate(tail,1):
                    j=idx(w);d0=(b[j]+count[j])%10;count[j]+=1
                    if j in index:clash.append((delay,w,d0))
                due=next((m for m,w,c in clash if c in (0,4)),0)
                active=dict(home=u,trip=k,opening=t,entry=q,digit=digit,close=v,joined=len(circle),distance=n,
                   remaining=len(tail),shared=len(clash),first_due=due,loss='',cut='',carried=0,read='',read_digit='')
                episodes.append(active)
            elif Z not in circle and was:
                cuts+=1;seen.append((u,t,'cut'))
                active.update(loss=t,cut=q)
                if not active['carried']:check(active['first_due']==t-active['opening'])
                active=None
            elif was and not active['carried']:check(circle[:circle.index(Z)]==pref)
        check(p==H)
        if active is not None:
            check(active['home']==u and not active['first_due'])
            active['carried']=1
        for r in episodes[started:]:r['outer']=int(furthest>=27)
        L=ring(b,Z)
        rows.append(dict(home=u,trip=k,close=v,furthest=furthest,initial=len(old),final=len(L),
             start_link=int(on),end_link=int(H in L),joins=opens,cuts=cuts,read=hit))
    return rows,episodes,seen
def main():
    if '--live'in sys.argv:
        top=A
        for j in range(1,301):
            if not Path('work/five47-run',str(A+gap*j)+'.ok').exists():break
            top=A+gap*j
        _,frames=dataset(Path('work/five47-run'),'report/raw/walk',top)
    else:frames=iter_unpack('<QQQI20064s',decompress((P/'witness/five50.gz').read_bytes()))
    rows,cases,events=analyse(frames)
    if '--live'not in sys.argv:
        truth=[(int(r['home']),int(r['clock']),r['kind'])for r in parse(out/'passage50.csv')if r['name']=='east']
        check(events==truth)
        save('motion',list(rows[0]),rows);save('connections',list(cases[0]),cases)
    print('eastern changes',len(rows),'trips',Counter(k[2]for k in events),'outside, carried',Counter((r['outer'],r['carried'])for r in cases))
    for r in cases:
        if r['carried']:print(r)
if __name__=='__main__':main()
