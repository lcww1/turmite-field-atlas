"""Score locked ranks without re-estimation. Run from selection/."""
from pathlib import Path
from collections import Counter,defaultdict
from statistics import mean
from hashlib import sha256
import csv,sys,math,subprocess as sp
sys.path.insert(0,'graph')
import routes
assert __debug__
sys.setrecursionlimit(20000)
full='--partial' not in sys.argv
if full:
    for f in ['initial','locked']:
        sp.run(['shasum','-a','256','-c','plans/'+f+'.sha256'],stdout=sp.DEVNULL,check=True)
def rows(name):
    with open(name+'.csv') as f:return list(csv.DictReader(f))
def write(name,rr):
    if full and rr:
        with open('analysis/'+name+'.csv','w',newline='') as f:
            t=csv.DictWriter(f,fieldnames=list(rr[0]),lineterminator='\n')
            t.writeheader(); t.writerows(rr)
cases=rows('plans/cases')
pred=defaultdict(dict)
for r in rows('plans/forecasts'):
    pred[r['word'],int(r['time'])][r['key']]=r
prop={r['key']:r for r in rows('plans/properties')}
seen={r['id']:r['order'] for r in rows('inputs/turns')}
scored=[];G=routes.Routes('base')
def memory(w,s,rx,h0,dx,dy):
    p=len(s);xx=yy=0;h=h0
    classes=defaultdict(list)
    for t,left in enumerate(s):
        q=xx//dx if dx else yy//dy
        classes[xx-q*dx,yy-q*dy].append((t-q*p,t))
        h=(h+(1 if left=='R' else -1))%4
        xx+=(0,1,0,-1)[h];yy+=(1,0,-1,0)[h]
    assert (xx,yy,h)==(dx,dy,h0)
    age=0
    for v in classes.values():
        v.sort()
        for j,(u,t) in enumerate(v):
            assert rx[t]==j%len(w) and w[rx[t]]==s[t]
            if rx[t]:age=max(age,u-v[j-1][0])
    return max(map(len,classes.values())),age
for case in cases:
    w=case['word']
    f=Path('records')/(w+'.log')
    if not full and not f.exists():continue
    snap,last=f.read_text().strip().splitlines()[-2:]
    snap=snap.split()
    _,stop,z,guard,*outcome=last.split()
    proved=outcome!=['none']
    d=dict(word=w,group=case['group'],prefix=case['prefix'],stop=int(stop),area=int(snap[2]),guard=int(guard),
           result='highway' if proved else ('guard' if int(guard) else 'finite'),period='',dx='',dy='',onset='',pose='',reads='',
           order='',K='',lag='',graph='',rank='',cut='',known='')
    if not proved:
        assert int(z)>2097152 and (int(guard) or int(stop)==4_000_000_000)
    else:
        proof=f.with_suffix('.proof')
        if not full and not proof.exists():continue
        head,info,s,rd,novel=proof.read_text().splitlines()
        assert head.split()==[w,stop,*outcome,snap[2],*snap[5:]]
        p,dx,dy=map(int,outcome)
        onset,pose,old,first,count=map(int,info.split())
        assert 0<=onset<=pose<=old<=first<=int(stop) and count>0
        assert p==len(s)==len(rd)==len(novel)
        rx=[int(v,36) for v in rd]
        k,lag=memory(w,s,rx,int(snap[7]),dx,dy)
        # The cyclic turn comparison never reflects, reverses or phase-shifts the rule.
        ts=min(s[i:]+s[:i] for i in range(p))
        key=sha256(ts.encode()).hexdigest()
        assert seen.setdefault(key,ts)==ts
        assert (key in prop)==(key in pred[w,4096])
        if key in prop:
            assert int(prop[key]['lag'])==lag
        match=routes.compare(G,w,s,rx) if abs(dx)==abs(dy)==2 else None
        d.update(period=p,dx=dx,dy=dy,onset=onset,pose=pose,reads=old,order=key,K=k,lag=lag,graph=int(bool(match)),known=int(key in prop))
        if match:d.update(cut=match[0],rank=match[1])
    scored.append(d)
if full:assert len(scored)==len(cases)==304
write('starts',scored)
positive=[r for r in scored if r['order']]
counts=[]
for group in ['all','familiar','transfer']+sorted({r['prefix'] for r in scored}):
    a=[r for r in scored if group in ('all',r['group'],r['prefix'])]
    b=[r for r in a if r['order']]
    z=dict(group=group,starts=len(a),highways=len(b),guard=sum(r['result']=='guard' for r in a),
           finite=sum(r['result']=='finite' for r in a),guard_at_positive=sum(r['guard'] for r in b),
           orders=len({r['order'] for r in b}),known=sum(r['known'] for r in b),
           graph=sum(r['graph'] for r in b),orders_graph=len({r['order'] for r in b if r['graph']}),
           graph_outside_inventory=sum(r['graph'] and not r['known'] for r in b),max_lag=max([0]+[r['lag'] for r in b]))
    counts.append(z)
    if group in ('all','transfer','familiar'):print(z)
write('panels',counts)
orderrows=[]
for k in sorted({r['order'] for r in positive}):
    a=[r for r in positive if r['order']==k]
    assert len({(r['period'],r['lag'],r['K'],r['graph']) for r in a})==1
    r=a[0]
    orderrows.append(dict(order=k,period=r['period'],K=r['K'],lag=r['lag'],known=r['known'],graph=r['graph'],
                     copies=len(a),familiar=sum(r['group']=='familiar' for r in a),turns=seen[k]))
write('orders',orderrows)
arms=['frequency','period','lag','paint','joint','local']
scores=[];details=[];paired=[];matched=[]
for t in (4096,65536):
    for r in positive:
        key,w=r['order'],r['word']
        c=pred[w,t]
        cat='already' if r['onset']<=t else ('short' if r['onset']<=t+1024 else 'eligible')
        ranks={j:int(c[key][j]) if key in c else 0 for j in arms}
        details.append(dict(word=w,t=t,group=r['group'],order=key,onset=r['onset'],lead=r['onset']-t,category=cat,**ranks))
        if cat=='eligible' and key in c:
            keep=[i for i in c if int(prop[i]['K'])==r['K'] and int(prop[i]['period'])==r['period']]
            if len(keep)>1:
                rank={j:1+sum(int(c[i][j])<int(c[key][j]) for i in keep) for j in arms}
                matched.append(dict(word=w,t=t,actual_period=r['period'],K=r['K'],alternatives=len(keep),order=key,**rank))
    for group in ['all','familiar','transfer']:
        sub=[a for a in details if a['t']==t and group in ('all',a['group'])]
        use=[a for a in sub if a['category']=='eligible']
        cnt=Counter(a['order'] for a in use)
        for j in arms:
            def score(n):
                z=[a for a in use if 0<a[j]<=n]
                return len(z),round(sum(1/cnt[a['order']] for a in z)/len(cnt),7) if cnt else ''
            hits,macro=score(1); hits3,macro3=score(3)
            scores.append(dict(t=t,group=group,method=j,highways=len(sub),already=sum(a['category']=='already' for a in sub),
                 short=sum(a['category']=='short' for a in sub),eligible=len(use),orders=len(cnt),outside=sum(not a[j] for a in use),
                 first=hits,three=hits3,orders_first=macro,orders_three=macro3))
            def ok(a,j):return a[j]==1
            wins=sum(ok(a,j) and not ok(a,'frequency') for a in use)
            losses=sum(not ok(a,j) and ok(a,'frequency') for a in use)
            n=wins+losses
            tail=min(1,2*sum(math.comb(n,i) for i in range(min(wins,losses)+1))/2**n)
            paired.append(dict(t=t,group=group,method=j,eligible=len(use),wins=wins,losses=losses,delta=wins-losses,sign_tail=tail))
        if group=='all':
            print(t,'eligible',len(use),[(z['method'],z['first'],z['three']) for z in scores[-6:]])
            u=[a for a in matched if a['t']==t]
            print('same K and P',len(u),[(j,sum(a[j]==1 for a in u)) for j in arms])
for name,table in [('scores',scores),('ranks',details),('paired',paired),('conditional',matched)]:
    write(name,table)
