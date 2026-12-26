"""Recover the northern connection, test every full assignment, match physical logs."""
from pathlib import Path
import csv,sys,struct,subprocess,hashlib,os
sys.path.insert(0,'report/examples')
import north43 as w
from north43 import T,need
live='--live' in sys.argv
base=Path('work/run'if live else 'report/raw')
def read(f):
    with f.open() as data:return list(csv.DictReader(data))
def rewind():
    row=next(q for q in read(base/'walk.csv')if q['kind']=='C' and int(q['t'])>T)
    t,x,y,h,o,n=(int(row[k])for k in 't x y h off len'.split())
    with (base/'walk.bin').open('rb')as f:
        f.seek(o);raw=f.read(n)
    counts=[a for a,b in struct.iter_unpack('<QQ',raw)]
    need(sum(counts)==t==42080000000000)
    msg=struct.pack('<20068Q',t,T,w.idx((x,y,h)),h,*counts)
    v=subprocess.check_output(['work/rewind39'],input=msg)
    j,h,*digits=struct.unpack('<20066Q',v)
    need(j==w.idx(w.H) and h==0 and sum(digits)==T and w.board()==bytes(z%10 for z in digits))
    print('Recovered northern board by reversing',t-T,'physical moves.')
def exhaustive():
    d=w.board();P,f,sw,tags=w.arrangements(d)
    keys=list(tags.values())
    msg=d+f+struct.pack('<21i',*(w.idx(P[j])for j in keys))
    bits=subprocess.check_output(['work/gate43'],input=msg)
    pos=[keys.index(j)for j in w.LABELS]
    need(pos==[4,5,9,16,17])
    # Build the expected 2^21 truth table from the five-variable rule.
    expected=bytearray([0])
    for i in range(21):
        if i not in pos:expected+=expected.copy()
        else:expected+=bytearray(v+(1<<pos.index(i))for v in expected)
    lookup=bytes(int(w.criterion({j for k,j in enumerate(w.LABELS)if m>>k&1}))for m in range(32))
    need(bits==expected.translate(lookup+bytes(224)))
    need(sum(bits)==851968)
    for k in range(5):
        need(any(lookup[i]!=lookup[i^(1<<k)] for i in range(32)))
    print('All',len(bits),'assignments matched. Connected',sum(bits),'sha256',hashlib.sha256(bits).hexdigest())
def later_gates():
    from results43 import digitfield,board,records,P,save,defaultdict
    from routes43 import cycle,idx,step
    d=digitfield(board(list(records(P/'raw/walk'))[-1]))
    visits=defaultdict(list)
    for r in read(P/'raw/walk.focus'):
        if r['tag']=='gate' and int(r['departure']):
            visits[(int(r['x']),int(r['y']),int(r['h']))].append(r)
    rows=[]
    for p in [(-6,46,0),(-5,46,1),(-6,-47,3),(-5,-47,2)]:
        batch=visits[p]
        need([int(v['read']) for v in batch]==[8,9,0])
        need(all(v['gate_h']==v['h'] and v['exit']=='0'for v in batch))
        L=cycle(d,p)
        need(len(L)==12 and d[idx(p)]==1)
        g=d.copy();q=p;log=[]
        while q[1]>=46 or q[1]<=-47:
            need(len(log)<50)
            log.append((*q,g[idx(q)]));q=step(g,q,True)
        need(len(log)==(10 if p[2]%2==0 else 5))
        need(max(max(y,-1-y)for x,y,h,c in log)==47)
        rows.append(dict(pose=p,clocks=' '.join(v['t']for v in batch),digits='8 9 0',last_digit=1,
            loop=len(L),steps=len(log),return_pose=q,path=log))
    save('laterGates',rows)
def main():
    need(w.lean(w.board())==Path('report/lean/GateData43.lean').read_text())
    events=w.check()
    if not live:
        later_gates()
        originals=[q for q in read(base/'walk.focus')if q['tag']=='gate'and int(q['home'])==T+212]
        need([tuple(int(r[k])for k in 't x y h read'.split())for r in originals]==events)
        need(all(r['turn']=='R'and r['exit']=='0'and r['gate_h']==r['h']for r in originals))
        d=w.board();closest=99*10**12;expected=[]
        for t in (T,T+212):
            P,end,_=w.trip(d)
            for j,u in enumerate(P):
                if max(abs(u[0]),u[1],-1-u[1])>=27:expected.append((t+j,*u,d[w.idx(u)],t))
                w.step(d,u,True)
            need(d==end)
        actual=[]
        with (base/'walk.outer').open()as f:
            next(f)
            for l in f:
                t,x,y,h,c,old,u=map(int,l.split(','))
                if t>=T+212+836:break
                if t>=T:actual.append((t,x,y,h,c,u))
        need(actual==expected)
        ages=[int(r['t'])-int(r['previous'])for r in originals]
        print('All',len(actual),'outer reads matched. Gate waits',min(ages),max(ages))
    if '--rewind'in sys.argv:rewind()
    if '--all'in sys.argv:exhaustive()
if __name__=='__main__':main()
