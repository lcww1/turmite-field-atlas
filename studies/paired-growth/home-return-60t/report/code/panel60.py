"""Panel selected before the run. Carry forward all unresolved targets and add one per new circuit."""
from score60 import *
from predict60 import whole,undo,MID
import ast,subprocess
folder=Path('work/panel')
def select(d):
    counts=Counter(ast.literal_eval(r['target'])for r in parse(P/'reference/quarter55.csv'))
    prior={r['id']:list(ast.literal_eval(r['target']))for r in parse(P/'reference/panelTargets55.csv')if r['connected']=='0'}
    check(len(prior)==32)
    taken={min(ring(d,tuple(p))) for p in prior.values()}
    groups=defaultdict(list)
    for z,n in counts.items():
        L=ring(d,z)
        if H in L or radi(L)<27 or min(L)in taken:continue
        groups[min(L)].append((n,z))
    keep=sorted(max(g)[1]for g in groups.values())
    check(len(keep)>0)
    return prior|{str(i+209):list(z)for i,z in enumerate(keep)}
def mask(loops):
    m=bytearray(MID)
    for loop in loops.values():
        for x,y,h in loop:m[max(y,~y)*132+x+55]=1
    return m
def classify(d,home,r,k,targets):
    b=bytearray(d);path=ring(b);s=H
    check(len(path)==r-home)
    loops={i:ring(d,z)for i,z in targets.items()}
    info={i:[]for i in loops}
    for j in range(len(path)):
        v=s;c=b[idx(v)]
        check(v==path[j]);s=step(b,v,True)
        if c not in (0,4):continue
        for i,q in loops.items():
            if v not in q and opposite(v)not in q:continue
            n=ring(b,targets[i])
            info[i].append([home+j,list(v),c,len(q),len(n),radi(q),radi(n),int(H in q),int(H in n)])
            loops[i]=n
    check(s==H)
    rows=[];inner=int(not any(outer(q)for q in path))
    for i,q in loops.items():
        changes=info[i];check(changes and not changes[0][7])
        z=targets[i];end=int(H in q)
        when=[v[0] for v in changes if v[7:]==[0,1]]
        arrival=ring(b).index(z) if end else 0
        rows.append(dict(id=int(i),target=list(z),home=home,trip=k,close=r,duration=r-home,inner=inner,
             start=changes[0][3],finish=len(q),before=changes[0][5],after=radi(q),joins=len(when),
             connected=end,win=when[-1] if end else '',offset=arrival,read=r+arrival if end else '',changes=changes))
    return b,rows
def stepblock(j,ids,a,b):
    begin,prev=cuts(R,a);stop,final=cuts(R,b)
    d=digitfield(prev);e=digitfield(final)
    u=begin;k=rank(a)
    queue={i:tuple(p)for i,p in ids.items()}
    loops={i:ring(d,z)for i,z in queue.items()}
    check(all(H not in L for L in loops.values()))
    live={}
    for i,L in loops.items():
        if any(final[q[:2]]-prev[q[:2]]>min((-prev[q[:2]])%10,(4-prev[q[:2]])%10) for q in L): live[i]=L
        else:check(L==ring(e,queue[i]))
    rows=[];spans=[];mode=len(live)
    if live:
        while u<stop:
            out=subprocess.check_output(['work/extra47',str(stop-u)],input=d[MID:]+mask(live))
            header,buf=out.split(b'\n',1)
            hit,moves,n,_,span=map(int,header.split())
            check(moves>0 and n>0)
            v=u+moves;k+=n;f=whole(buf)
            if v>stop:
                while v>stop:f,m=undo(f);v-=m;k-=1
                check(v==stop);hit=0
            if hit:
                pre,m=undo(f);check(m==span)
                frozen=ring(pre)
                # A doubled site can switch on the second visit. Inspect
                # actual reads rather than inferring them from a heading.
                z=bytearray(pre);changes=set()
                for p in frozen:
                    if z[idx(p)]in(0,4):changes.add(p[:2])
                    step(z,p,True)
                check(z==f)
                touched={i:queue[i] for i,q in live.items()if any(v[:2]in changes for v in q)}
                check(touched)
                for i,p in touched.items():check(live[i]==ring(pre,p))
                after,found=classify(pre,v-m,v,k,touched)
                check(after==f)
                rows.extend(found)
                spans.append((v-m,k,pre))
                for r in found:
                    i=str(r['id'])
                    if r['connected']:del live[i];del queue[i]
                    else:live[i]=ring(f,queue[i])
            u=v;d=f
        check(d==e and u==stop and k==rank(b),j)
    for i,q in live.items():check(q==ring(e,queue[i]))
    return dict(block=j,lo=begin,hi=stop,affected=mode,remaining=queue,rows=rows),spans
def run():
    folder.mkdir(exist_ok=True)
    total=good=0
    for j in range(1,501):
        dest=folder/(str(j)+'.json')
        if dest.exists():data=json.loads(dest.read_text())
        else:
            cap=A+j*gap
            while True:
                points=[r for r in records('report/raw/walk')if r['kind']in('I','C')and r['t']in (cap-gap,cap)]
                if len(points)==2:break
                if Path('work/flags/side-153').exists():return
                time.sleep(5)
            if j==1:
                ids=select(digitfield(cuts(R,points[0])[1]))
                (P/'reference/roster60.json').write_text(json.dumps(ids))
            data,spans=stepblock(j,ids,*points)
            blob=b''.join(struct.pack('<QQ20064s',*q)for q in spans)
            dest.with_suffix('.gz').write_bytes(gzip.compress(blob,compresslevel=2,mtime=0))
            tmp=dest.with_suffix('.part');tmp.write_text(json.dumps(data));tmp.rename(dest)
        ids=data['remaining'];n=sum(q['connected']for q in data['rows'])
        good+=n;total+=len(data['rows'])
        print(j,total,good,len(ids),data['affected'],flush=True)
if __name__=='__main__':run()
