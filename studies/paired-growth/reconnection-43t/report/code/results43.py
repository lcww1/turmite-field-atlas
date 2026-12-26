"""Reconcile all outer trip clocks and labels, report the repair and physical results."""
from collections import Counter, defaultdict
from pathlib import Path
import csv,hashlib,sys
from observe import records,board
from walk21 import digitfield,T0,T1
P=Path('report')
D=P/'data'
F=P/'forecasts'
sys.path.insert(0,str(P/'examples'))
from approach41 import passage,drive
from north43 import check as north
def need(pred,*args):
    if not pred:raise ValueError('results mismatch',*args)
def read(p):
    with p.open()as f:return list(csv.DictReader(f))
def numbers(name):
    return [{k:int(v)for k,v in r.items()}for r in read(D/(name+'.csv'))]
def save(name,rows):
    p=D/(name+'43.csv')
    if '--check' in sys.argv:need(read(p)==[{k:str(v)for k,v in r.items()}for r in rows],p)
    else:
        with p.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n')
            w.writeheader();w.writerows(rows)
def outer():
    first={};events=0;last=T0-1;counts=Counter();east=Counter();far=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            t,x,y,h,c,_,home=map(int,line.split(','))
            need(last<t<T1 and home<=t and max(abs(x),y,-1-y)>=27)
            first.setdefault(home,t);events+=1;last=t
            if x>=35 and y>=0:
                counts[x]+=1;east[x]+=int(h==1)
                if x>=45:far.append(dict(t=t,x=x,y=y,h=h,read=c,home=home))
    frame,=numbers('frame-count')
    need(int(frame['trips'])==len(first) and events==frame['events'],frame,len(first),events)
    need(frame['upper_switches']==len(read(D/'guard-openings.csv')))
    save('east',[dict(x=x,upper_departures=counts[x],eastbound=east[x])for x in range(35,max(48,max(counts,default=35))+1)])
    if far:save('strip',far)
    print('Outer',frame,'furthest upper x',max(counts,default=None),'upper x>=45',len(far))
    return first
def census(first):
    blocks=numbers('routeBlocks43')
    cases=numbers('routes43')
    need([r['block']for r in blocks]==list(range(100)))
    actual=Counter((t-T0)//10**10 for t in first.values())
    labels=Counter();multi=Counter();hist=defaultdict(Counter)
    last=last_rank=-1
    for q in cases:
        u,r,j=q['clock'],q['rank'],q['block']
        need(last<u and last_rank<r and T0<=u<first[u]<u+q['n']<=T1)
        need(q['first_outer']==first[u] and j==(first[u]-T0)//10**10)
        need((u-(T0-8))%8==4*(r%2) and q['n']%8==4)
        last,last_rank=u,r
        m,k,w,c,b,a,o=(q[key]for key in ('distance','k','ways','critical','forced','alternatives','opp_distance'))
        need(0<=c<=b<=m<=a<=k and w>=1 and (w==1)==(m==b)==(m==a))
        need((o==-1)==bool(q['paired'])==(q['opp_ways']==0) and -1<=o<=k)
        need(not q['opp_too'] or 0<=o<=m)
        need(q['tested']==(2**k if k<=9 else 0))
        z=dict(trips=1,multi=int(q['old']>=3),paired=q['paired'],opposite_possible=int(o>=0),
            opposite_already=int(o==0),opposite_in_witness=q['opp_too'],multiple=int(w>1),
            gap=int(c<m),none_indispensable=int(c==0<m),only_at_minimum=int(c<b),
            all_indispensable=int(c==m and m>0),checked=int(q['tested']>0),assignments=q['tested'])
        labels[j]+=1;multi[j]+=z['multi']
        for key in (m,'all'):hist[key].update(z)
    for q in blocks:
        j=q['block']
        need(q['trips']+q['partial']==actual[j] and q['eligible']==labels[j] and q['multi']==multi[j],q,actual[j])
    rows=[dict(distance=k,**hist[k])for k in sorted(x for x in hist if x!='all')]+[dict(distance='all',**hist['all'])]
    save('bydistance',rows)
    print('Selection',dict((k,sum(q[k]for q in blocks))for k in blocks[0]if k!='block'))
    print('Eligible',hist['all'],'already',hist[0]['trips'])
    for key in ('old','distance','k','ways','gap'):
        def score(q):return q['distance']-q['critical'] if key=='gap'else q[key]
        v=max(cases,key=score)
        print('Max',key,score(v),'at',v['clock'],'ties',sum(score(q)==score(v)for q in cases))
def approach():
    run=list(records(P/'raw/walk'))
    trials=[];best=[]
    for q in (run[0],run[-1]):
        d=digitfield(board(q))
        options=drive(d,tuple(range(0,20,2)),3)[0]
        if q['t']==T0:need(options==[((4,)*3,(48,7,1)),((10,)*3,(48,9,1))])
        skip4=drive(d,tuple(x for x in range(0,20,2)if x!=4),3)[0]
        if q['t']==T1:
            need(options==[((4,),(48,7,1))] and skip4==[((10,10),(48,9,1))])
        best.append(dict(clock=q['t'],shortest_to_depth_3=options,excluding_row4=skip4))
        for y,n in [(4,3),(6,4),(10,3)]:
            f=d.copy()
            for j in range(n):
                p,log=passage(f,y)
                trials.append(dict(clock=q['t'],row=y,entry=j+1,end=p,moves=len(log),reads=''.join(str(s[-1])for s in log)))
                if p[0]==48:break
            if q['t']==T0:need(j==n-1 and p==(48,7 if y==4 else 9,1))
            else:need(j+1=={4:1,6:4,10:2}[y] and p==(48,7 if y==4 else 9,1))
        print('Conditional strip',q['t'],options,'excluding row 4',skip4)
    save('drives',trials);save('shortest',best)
def physics():
    checks=read(D/'checks.csv');conditional=read(D/'conditional.csv')
    need(len(checks)==len(conditional)==101)
    for i,(c,v) in enumerate(zip(checks,conditional)):
        need(int(c['clock'])==int(v['clock'])==T0+i*10**10)
        need(int(c['arc_steps'])==570 and int(c['arc_same']) and not int(c['perimeter_departures']) and not int(c['reverse_departures']))
        need(all(int(v[k])==1 for k in ['entry','finish','approach','reads','turns']) and int(v['writes_since_42T'])==0)
    need(not read(P/'raw/walk.events'))
    gate=[r for r in read(P/'raw/walk.focus')if r['tag']=='gate'and int(r['departure'])]
    need(len(gate)==int(checks[-1]['gates_departures']))
    gates={(int(q['x']),int(q['y'])):int(q['h'])for q in read(P/'input/gates.csv')}
    need(len(gates)==352)
    for q in gate:
        h=gates[int(q['x']),int(q['y'])]
        need(h==int(q['gate_h']) and int(q['exit'])==int(h==int(q['h']) and 1<=int(q['read'])<=4))
        need(q['turn']=='RLLLLRRRRR'[int(q['read'])])
    observed={tuple(int(q[k]) for k in 't x y h read'.split()) for q in gate}
    need(set(north())<=observed)
    print('Gates',len(gate),'sites',len({(r['x'],r['y'])for r in gate}),'exits',sum(int(q['exit']) for q in gate))
    save('gates',gate)
    approach()
def timings():
    for name,flag,calls in [('timing43','ahead_in_sample','advance43'),('readtiming43','ahead','reads43')]:
        v=read(D/(name+'.csv'));p=F/(calls+'.jsonl')
        pre=(F/(calls+'.jsonl.prior')).read_bytes()
        need(p.read_bytes().startswith(pre))
        need(hashlib.sha256(pre).hexdigest()+'  work/'+calls+'.jsonl.prior' in (F/'prestart.txt').read_text())
        need(len(v)==len(p.read_bytes().splitlines()))
        print(name,'total',len(v),'held before launch',len(pre.splitlines()),'ahead of sample',sum(int(r[flag])for r in v),
            'early kinds',Counter(r['kind']for r in v if int(r[flag])))
if __name__=='__main__':
    physics();timings();census(outer())
