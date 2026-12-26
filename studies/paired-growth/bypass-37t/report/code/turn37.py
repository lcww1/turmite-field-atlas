"""Physical gate bypass and the controlled alternative trips."""
from memory37 import *
import bypass37 as f
import balance37
from read37 import step,cycle,Q,SEEDS
from itertools import product
import gzip

def before(live):
    if live:
        boards={}
        for src in sorted(Path("work/scan").glob('*.ok')):
            if src.read_text().strip().endswith(',0'):continue
            buf=src.with_suffix('.bin').read_bytes()
            for j,z in enumerate(src.with_suffix('.csv').read_text().splitlines()):
                boards[int(z.split(',')[0])]=bytearray(buf[j*q.SIZE:(j+1)*q.SIZE])
    else:
        boards={u:d for u,v,k,d in extract(B,'current')[0]}
    return boards

def controlled(west):
    tr,real=f.literal(west);results=[]
    for choice in q.controls():
        d=west.copy()
        for k,c,n in zip(q.keys,choice,q.visits):
            need(d[k]==1)
            d[k]=(c+n)%10
        p=q.H
        for i,v in enumerate(tr):
            need(v[:3]==p)
            c=d[q.cells(p)]
            if R[c]!=R[v[3]]:break
            d[q.cells(p)]=(c+1)%10;p=step(p,c)
        else:i=-1
        want=206 if choice[0]==5 else 1045 if choice[1]==5 else -1
        need(i==want)
        if i>=0:
            need(c==0 and tr[i][3]==1)
            need(step(p,c)[:2]!=tr[i+1][:2])
        else:
            need(p==q.H)
            tr2,after=f.literal(d)
            need(tr2==f.literal(real)[0])
        results.append(dict(start=''.join(map(str,choice)),timeline='/'.join(q.history(q.bits(choice))),
            first_wrong_read=f.westClock+i if i>=0 else '',different_position=f.westClock+i+1 if i>=0 else ''))
    return results

def proof(prefix,boards,write):
    t,u=f.startClock,f.westClock
    d,w=boards[t],boards[u]
    from guards import cuts,digitfield
    layers=[digitfield(cuts(R,r)[1]) for r in records(prefix) if r['kind']=='A'and r['last']==u]
    need(len(layers)==7 and all(k==w for k in layers))
    tr,e=f.literal(w)
    need(e==boards[u+1252])
    outcomes=f.arms(d,w)
    comparisons=controlled(w)
    # The only writes to these four sites from the cutoff up to the W trip.
    links=read(prefix+'.links')
    actual=[(int(z['t']),int(z['x']),int(z['y']),int(z['read'])) for z in links
            if (int(z['x']),int(z['y'])) in f.points and int(z['t'])<u]
    need(actual==[(t+j,*row[:2],row[3])for j,row in enumerate(f.literal(d)[0])if row[:2]in f.points])
    field={r['t']:board(r) for r in records(prefix) if r['kind']in ('I','C')and r['t']in
            [BEGIN,36450000000000,36570000000000,36580000000000]}
    need(len(field)==4)
    for s in f.points:
        need(field[BEGIN][s]%10==0 and field[36570000000000][s]==field[BEGIN][s]+1)
    v=bytearray(field[36450000000000][x,y]%10 for y in range(-76,76)for x in range(-55,77))
    need(cycle(v,q.T)[:421]==cycle(w,q.T)[:421])
    for j in range(4):
        need(f.offsets(cycle(f.change(v,j,0),q.T))==f.wanted[j])
    # What became of the separate junction loops, including duplicate seeds?
    growth=[]
    for start in (u,u+1252):
        s=boards[start];z,s1=f.literal(s)
        before=[cycle(s,x)for x in SEEDS];after=[cycle(s1,x)for x in SEEDS]
        for i,p in enumerate(SEEDS):
            growth.append(dict(home=start,seed=p,original=len(before[i]),linked_before=int(q.H in before[i]),
              after=len(after[i]),linked_after=int(q.H in after[i]),
              read_at=next((start+j for j,event in enumerate(z) if event[:3]==p),''),
              final_seeds=' '.join(str(j)for j,x in enumerate(SEEDS)if x in after[i])))
        # Check all physical departures recorded in the sparse stream.
        local=[a for a in links if int(a['home'])==start]
        for a in local:
            k=int(a['t'])-start
            need(z[k]==tuple(int(a[j])for j in ('x','y','h','read')))
    print('Arms',outcomes)
    print('History controls',__import__('collections').Counter(x['different_position'] for x in comparisons))
    print('Loops',[(x['original'],x['after'],x['final_seeds'])for x in growth])
    if write:
        packed=P/'examples/trips37.gz'
        if '--check'in sys.argv:need(f.load()==(d,w))
        else:packed.write_bytes(gzip.compress(bytes(d+w),mtime=0))
        ref=q.loadInterval(36)
        tip=board([x for x in records(prefix)if x['kind']=='C'][-1])
        stats=[];counts=q.loadInterval(34)
        for s,m in balance37.delta.items():
            j=q.ix(*s)
            need(tip[s]>=ref[j])
            for i in range(counts[j],tip[s]):
                need(R[i%10]==R[(i+m)%10],s,i)
            for i in range(counts[j],tip[s]+1):
                need((i%10 in (2,4))==((i+m)%10 in (2,4)))
            stats.append(dict(x=s[0],y=s[1],start=counts[j],change=m,cutoff=ref[j],last=tip[s]))
        dump(B,'balanced37',stats)
        dump(P/'examples','balanced37',stats)
        balance37.test()
        dump(B,'arms37',outcomes);dump(B,'elimination37',comparisons);dump(B,'exchange37',growth)
if __name__=='__main__':
    live='--live'in sys.argv
    proof('work/run/walk' if live else 'report/raw/walk',before(live),not live)
