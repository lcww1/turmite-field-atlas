"""Recover silent squares when a tracked circuit was already at home.
The pre-25T extract tracks the centre and marker only. Test the western
heading in the marker example separately from the census."""
from named33 import extract,A,B,chain
from race29 import dump
import sys,csv,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
from repair35 import verify as verify_repair,walk
from check import C,initial,H,must,cycle,replay,turn,inspect
from blank35 import catalogue
def data(with_current):
    f=(A/'early35.bin').read_bytes()
    records=list(csv.reader((A/'early35.csv').open()))
    must(len(f)==len(records)*20064)
    first=[(*map(int,r),bytearray(f[i*20064:(i+1)*20064])) for i,r in enumerate(records)]
    return first+extract(A,'prior')[0]+(extract(B,'current')[0] if with_current else [])
def near(path):
    return any(abs(x)<=1 and y in (-1,0) for x,y,h in path)
def recover(items,name,q,mask):
    last=0;end=None
    zero=bytearray(20064);seen=cycle(zero,q) if name!='western' else None
    observed=[];gaps=[]
    for t,v,k,d in items:
        if (t<25*10**12 and name=='western') or not k&mask:continue
        ring=cycle(d,q)
        must(last<=t and (seen is None or seen==ring))
        if near(ring):
            must(end is not None)
            a=last;f=end.copy()
            gaps.append(dict(target=name,begin=a,reached=t,moves=t-a))
            while a<=t:
                must(cycle(f,q)==ring)
                if a==t:must(f==d)
                b=f.copy();path=walk(f);n=len(path)
                must(path==cycle(b,H) and (a==t and a+n==v or a<t and a+n<=t))
                if n==4:
                    key,m,w,dist=replay(b,q)
                    if key[4]!='4':
                        u=initial(b,H);s=turn(u);c=initial(b,(s,0,0))
                        phase=(a//4)%2
                        must((s,key[:4],u,c,phase) in catalogue())
                        if q==C:
                            digit=u if int(key[4]) in (0,3) else c
                            must((digit+phase-initial(b,q))%2==0)
                        next_trip=walk(f.copy())
                        must(next_trip==cycle(f,H) and (q in next_trip)==(w[3]=='1'))
                        arrival=a+4+dist[-1] if dist[-1] else None
                        if arrival:must(a+4+next_trip.index(q)==arrival)
                        observed.append(dict(target=name,home=a,from_gap=int(a<t),layout=key,
                           u=u,v=c,s=s,phase=phase,target_digit=initial(b,q),mask=m,
                           attached=w,first_read=arrival))
                a+=n
        end=d.copy();must(len(walk(end))==v-t)
        seen=cycle(end,q);last=v
    must(not near(seen))
    return observed,gaps
def run(with_current):
    items=data(with_current);tables=[];intervals=[]
    for name,q,m in chain.TARGETS:
        rows,gaps=recover(items,name,q,m);tables+=rows;intervals+=gaps
        print(name,'on exterior',len(rows),'changes',sum('1' in r['attached'] for r in rows),
           'visits',sum(bool(r['first_read']) for r in rows),'gap moves',sum(r['moves']for r in gaps))
    bundle=json.loads(Path('report/examples/repairs35.json').read_text())
    boards={t:d for t,v,k,d in items}
    repairs=[]
    for case in bundle:
        t=case['home'];d=boards[t]
        must(d.hex()==case['digits'])
        for name,q in case['targets'].items():
            result=verify_repair(d,tuple(q))
            # Cross-check the saved subsequent home fields, not just the opening.
            f=d.copy();a=t
            while a<=t+result['terminal_square']+4:
                if a in boards:must(f==boards[a])
                a+=len(walk(f))
            must(t+result['terminal_square'] in boards and t+result['terminal_square']+4 in boards)
            repairs.append(dict(home=t,target=name,**result,read_clock=t+result['read']))
    if with_current:
        for tag,rows in [('near35',tables),('gaps35',intervals),('repairs35',repairs)]:dump(B,tag,rows)
    return tables
if __name__=='__main__':run('--prior' not in sys.argv)
