"""Combine ten systematic samples. The physical check uses all 101 boards."""
import csv,sys,hashlib,struct,gzip
from pathlib import Path
from collections import defaultdict,Counter
P=Path('report');D=P/'data';F=P/'forecasts'
sys.path.insert(0,str(P/'examples'))
import order42 as ex, rejoin42 as rejoin, release42 as release

def need(b):
    if not b:raise ValueError('study mismatch')
def read(p):
    with p.open()as f:return list(csv.DictReader(f))
def save(name,z):
    p=D/(name+'42.csv')
    if '--live' in sys.argv:return
    if '--check' in sys.argv:need(read(p)==[{k:('' if v is None else str(v))for k,v in r.items()}for r in z])
    else:
        with p.open('w',newline='')as f:
            w=csv.DictWriter(f,fieldnames=z[0],lineterminator='\n')
            w.writeheader();w.writerows(z)
def material():
    if '--live' in sys.argv:
        import placement42 as pl
        blocks=[pl.block(j)for j in range(0,100,10)if (pl.folder/str(j)).exists()]
        samples,groups,classes,early=([w for b in blocks for w in b[k]]for k in ('T','R','S','W'))
        need(samples)
    else:
        def numbers(name):
            return [{k:int(v)for k,v in r.items()}for r in read(D/(name+'42.csv'))]
        samples,groups,classes,early=map(numbers,('sample','placement','classes','early'))
        need([q['block']for q in samples]==list(range(0,100,10)))
        ck=read(D/'checks.csv');need(len(ck)==101)
        for r in samples:
            j=r['block'];a,b=ck[j:j+2]
            need((r['start'],r['end'])==(int(a['last_home']),int(b['last_home'])))
            need(r['trips']==int(b['rank'])-int(a['rank']))
    keys='eligible away joined extra ready keep wrongSide pairedOffHome justTwo'.split()
    def sumby(rows,fields):
        return {k:sum(r[k]for r in rows)for k in fields}
    strata=defaultdict(Counter);count=defaultdict(Counter)
    for r in classes:
        s,e,c,w,a,o,b,v=(r[k]for k in 'switches external components away across other block count'.split())
        need(s>=4 and 0<=e<=s-2 and c>=2 and c%2==s%2==e%2==0 and v>0)
        need(o==1 and a==1-w and w==int(c%4!=s%4))
        ready=(c==2 and not w)
        need(ready==(c==2 and s%4==2))
        d=dict(eligible=v,away=w*v,joined=0,extra=int(not w and c>2)*v,ready=int(ready)*v,
               wrongSide=0,pairedOffHome=int(w and c==2)*v,justTwo=int(c==2)*v)
        strata[s,e].update(d);count[b,s].update(d)
    for r in groups:
        need(r['eligible']==sum(r[k]for k in ('away','joined','extra','ready')))
        need(r['keep']<=r['ready']<=r['justTwo'])
        need(r['justTwo']==r['ready']+r['pairedOffHome'] and not r['wrongSide'])
        for k in ('Ready','Away','Extra'):
            need(bool(r['first'+k])==bool(r[k.lower()]))
    bykey=defaultdict(Counter)
    for r in groups:
        bykey[r['block'],r['switches']].update({k:r[k]for k in keys if k!='keep'})
    need(bykey==count)
    lines=[]
    for row in samples:
        j=row['block'];g=[r for r in groups if r['block']==j]
        d=sumby(g,keys)
        need(row['trips']>=row['mid']>=row['paired']>=row['closed']==d.pop('eligible'))
        lines.append(dict(block=j,moves=row['end']-row['start'],**{k:row[k]for k in ('trips','mid','paired','closed')},**d))
    columns=list(lines[0])[1:]
    totals=dict(block='all',**sumby(lines,columns))
    save('totals',lines+[totals])
    out=[dict(switches=s,external=e,**v)for(s,e),v in sorted(strata.items())]
    need(sum(v['eligible']for v in out)==totals['closed'])
    save('byorder',out)
    print('All samples',totals)
    print('Largest switch count',max(s for s,e in strata),'populated rows',len(classes))
    for r in out:
        if r['switches']==6:print('Six switches',r)
    need(len(early)==50000 and all(r['block']==0 for r in early))
    clock={q['home']:q for q in early};need(len(clock)==len(early))
    digits=bytes(c%10 for c,_ in struct.iter_unpack('<QQ',(P/'input/forty-one-trillion.bin').read_bytes()))
    need(digits==ex.initial())
    sample=[]
    for t,d in ex.samples():
        a=ex.analyse(t,d);r=clock[t]
        need(r['switches']==6 and all(r[k]==a[k]for k in ['n','m','y']))
        need(r['components']==len(a['intermediate']) and r['away']==int(not a['home_with_A']))
        need(r['external']==2*sum(q[1][0] for q in a['pairs']))
        sample.append(dict(clock=t,**{k:a[k]for k in ('n','m','y','pairs','matrix','upper_loops','balanced','bit','home_with_A','intermediate','ready','preserved')}))
    save('controls',sample)
    need(rejoin.check(rejoin.board())==(P/'lean/RejoinData42.lean').read_text())

def colours():
    if '--live' in sys.argv:
        rows=[]
        for f in sorted(Path('work/colours').glob('[0-9]*')):
            for line in f.read_bytes().split(b'END\n',1)[0].splitlines():
                if line.startswith(b'B '):
                    keys='same opposite links rank away closed ready keep'.split()
                    rows.append(dict(block=int(f.name),**dict(zip(keys,map(int,line.split()[1:]),strict=True))))
        if not rows:return
    else:
        rows=[{k:int(v)for k,v in r.items()}for r in read(D/'colour42.csv')]
    byblock=defaultdict(Counter);bysize=defaultdict(Counter);pred=Counter()
    for row in rows:
        j,x,y,e,r,w,n,a,b=(row[k]for k in 'block same opposite links rank away closed ready keep'.split())
        k=x+y;p=k-2*r-w
        need(x>=e>=0 and min(x,y)>=r and p>=0 and n>0 and w in (0,1))
        need(a==(n if x==y==r else 0)and 0<=b<=a)
        need(w==int(p+k & 1) and (not w or e>0))
        z=dict(closed=n,odd=n*(k%2),unequal_even=n*(k%2==0 and x!=y),
            balanced=n*(x==y),singular=n*(x==y and r<x),ready=a,keep=b)
        byblock[j].update(z);bysize[k].update(z)
        pred[j,2+2*k,2*e,2+2*p,w]+=n
    totals=sum(byblock.values(),Counter())
    need(totals['closed']==totals['odd']+totals['unequal_even']+totals['balanced'])
    need(totals['balanced']==totals['singular']+totals['ready'])
    if '--live' not in sys.argv:
        expected=Counter()
        for q in read(D/'classes42.csv'):
            key=tuple(int(q[k])for k in ('block','switches','external','components','away'))
            expected[key]+=int(q['count'])
        need(expected==pred)
        for q in read(D/'totals42.csv'):
            v=totals if q['block']=='all'else byblock[int(q['block'])]
            need(all(v[k]==int(q[k])for k in ['closed','ready','keep']))
        save('balance',[dict(upper=k,**v)for k,v in sorted(bysize.items())]+[dict(upper='all',**totals)])
    print('Colour totals',len(byblock),dict(totals))
    print('Largest ready',max(k for k,v in bysize.items()if v['ready']),'largest preservation',max(k for k,v in bysize.items()if v['keep']))

def physics():
    checks=read(D/'checks.csv');conditional=read(D/'conditional.csv')
    need(len(checks)==len(conditional)==101)
    for i,(c,v) in enumerate(zip(checks,conditional)):
        need(int(c['clock'])==int(v['clock'])==41*10**12+i*10**10)
        need(int(c['arc_steps'])==570 and int(c['arc_same'])and not int(c['perimeter_departures'])and not int(c['reverse_departures']))
        need(all(int(v[k])==1 for k in ['entry','finish','approach','reads','turns']) and int(v['writes_since_41T'])==0)
    need(not read(P/'raw/walk.events'))
    gate=[r for r in read(P/'raw/walk.focus')if r['tag']=='gate'and int(r['departure'])]
    need(len(gate)==int(checks[-1]['gates_departures'])==16)
    gates={(int(q['x']),int(q['y'])):int(q['h'])for q in read(P/'input/gates.csv')}
    need(len(gates)==352)
    for q in gate:
        h=gates[int(q['x']),int(q['y'])]
        need(h==int(q['gate_h']) and int(q['exit'])==int(h==int(q['h']) and 1<=int(q['read'])<=4))
    exits=[int(q['t'])for q in gate if int(q['exit'])]
    need(exits==[41443403397425,41443403397430])
    d,_=release.boards();pose=ex.H;path={}
    for t in range(release.L,exits[-1]+6):
        if t>=exits[0]:path[t]=(*pose,d[ex.idx(pose)])
        pose=ex.step(d,pose,True)
    need(list(path.values())==[(45,0,1,1),(45,1,0,7),(46,1,1,8),(46,0,2,6),(45,0,3,2),
        (45,-1,2,1),(46,-1,1,6),(46,-2,2,8),(45,-2,3,7),(45,-1,0,2),(44,-1,3,4)])
    save('gates',gate)
    save('crossing',[dict(t=t,x=x,y=y,h=h,colour=c,exit=int(t in exits))for t,(x,y,h,c)in path.items()])
    print('Gates',len(gate),len({(r['x'],r['y'])for r in gate}))
    opening=read(D/'guard-openings.csv')[0]
    need(int(opening['clock'])==rejoin.T+137 and opening['pose']==str(rejoin.E)and opening['predicted_phase']==opening['actual_phase']=='4')
    need(int(opening['first_loss'])==rejoin.T+138 and int(opening['at_next_home'])==0)
    need(int(opening['completed'])==10942193618)
    file=(P/'witness/guard-boards.bin').read_bytes()
    need(int((P/'witness/guard-clocks.txt').read_text().splitlines()[0])==rejoin.T and file[:20064]==rejoin.board())
    counts=Counter();east=Counter();visits=[];far=0;rows=[];four=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            t,x,y,h,c,_,home=map(int,line.split(','))
            if t in path:need(path.pop(t)==(x,y,h,c))
            if (x,y) in {(41,0),(41,-1),(42,0),(42,-1)} and rejoin.T+137<=t<=41443602555947:
                four.append(dict(clock=t,x=x,y=y,h=h,read=c,home=home))
            if x<35 or y<0:continue
            far=max(far,x);counts[x]+=1;east[x]+=h==1
            if (x,y,h)==rejoin.E:visits.append((t,c))
            if x>=45:rows.append(dict(t=t,home=home,x=x,y=y,h=h,colour=c))
    need(not path)
    need(visits[:2]==[(41149376640449,9),(rejoin.T+137,0)])
    print('Monitored pose',len(visits),visits[:8],'furthest upper departure',far,'east events',len(rows))
    save('strip',rows)
    a,b,c,d,e,tests=release.check()
    first=[(q['clock'],q['read']) for q in four if (q['x'],q['y'],q['h'])==release.Z]
    need(first==[(d,1),(e,2)] and d-a==199158213 and d-c==181)
    need([(q['clock'],q['read'])for q in four if q['read']in (0,4)]==[
        (rejoin.T+137,0),(rejoin.T+138,0),(a,4),(a+27,4)])
    need([(q['t'],q['y'])for q in rows if q['x']>=46][0]==(b,1))
    save('loop',four)
    save('return',[dict(mask=m,at0=m&1,at4=(m>>1)&1,at7=(m>>2)&1,at11=m>>3,home_length=l,connected=int(hit)) for m,l,hit in tests])
    import json
    obs=[json.loads(l) for l in (F/'reads42.jsonl').read_text().splitlines()]
    stamp=read(D/'readtiming42.csv')
    for clock in (a,b,d,e):
        i,=[i for i,r in enumerate(obs) if any(v[0]==clock for v in r['call'].get('events',[]))]
        need(int(stamp[i]['index'])==i and int(stamp[i]['ahead'])and int(stamp[i]['last_checkpoint'])==41210000000000)
    save('east',[dict(x=x,upper_departures=counts[x],eastbound=east[x])for x in range(35,max(48,far)+1)])
def timings():
    for name,flag,calls in [('timing42','ahead_in_sample','advance42'),('readtiming42','ahead','reads42')]:
        v=read(D/(name+'.csv'));p=F/(calls+'.jsonl')
        pre=(F/(calls+'.jsonl.prior')).read_bytes()
        need(p.read_bytes().startswith(pre))
        need(hashlib.sha256(pre).hexdigest()+'  work/'+calls+'.jsonl.prior' in (F/'prestart.txt').read_text())
        need(len(v)==len(p.read_bytes().splitlines()))
        print(name,'total',len(v),'held before launch',len(pre.splitlines()),'ahead of sample',sum(int(r[flag])for r in v),
            'early kinds',Counter(r['kind']for r in v if int(r[flag])))
if __name__=='__main__':
    material();colours()
    if '--live' not in sys.argv:physics();timings()
