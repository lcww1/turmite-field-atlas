"""Generate prospective calls from the 47-trillion checkpoint alone.
The reduced walker skips trips without a visit to the sampled upper region.
Calls use the field *before* the candidate write. No physical ledger is read.
"""
from advance47 import BEGIN,END,BLOCK,A,whole,seed,undo,digest
from pathlib import Path
import os,sys,json,subprocess,hashlib,struct
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'examples'))
from span44 import H,opposite,step,idx,ring,check,eligible
from corner44 import square
from strictPrefix47 import duration
from branch50 import plan

def classify(d,p):
    """Return None if this change does not splice a detached circuit."""
    q=opposite(p);Q=ring(d,q)
    if H in Q:return None
    L=ring(d);i=L.index(p);check(i+2<len(L))
    y,b=L[i+1:i+3];k=opposite(b)
    flip=d[idx(y)] in (0,4)
    other=ring(d,opposite(y)) if flip else []
    match=k in L[:i] and d[idx(b)]in (0,4) and (not flip or (H not in other and q not in other))
    detour=len(other) if match else 0
    distance=i-L.index(k) if match else 0
    gain=distance+2+detour if match else 0
    small,_,_=square(d,p)
    return dict(span=duration(d,L,i,Q),pose=list(p),digit=d[idx(p)],n=len(Q),square=int(small),
        delay=2 if match else 0,dist=distance,extra=detour,gain=gain,new=len(Q)+gain if match else 0)

def calls(t,start,stop):
    d=start.copy();p=H;out=[]
    for k in range(t,stop):
        if eligible(p)and d[idx(p)]in(0,4):
            r=classify(d,p)
            if r is not None:out.append(dict(home=t,opening=k,branch=plan(d,p,k),**r))
        p=step(d,p,True)
    check(p==H)
    return out,d

def blocks():
    d=seed();watch=bytes(int(max(abs(i%132-55),i//132)>=35)for i in range(A))
    u=BEGIN;rank=0
    for cap in range(BEGIN+BLOCK,END+1,BLOCK):
        rows=[]
        while u<cap:
            out=subprocess.check_output(['work/extra47',str(cap-u)],input=d[A:]+watch)
            line,buf=out.split(b'\n',1)
            hit,moves,n,_,span=map(int,line.split())
            check(moves>0 and n>0)
            e=whole(buf);v=u+moves;rank+=n
            if hit:
                start,z=undo(e);check(z==span)
                pred,close=calls(v-span,start,v)
                check(close==e)
                rows.extend(r for r in pred if r['opening']<END)
            d=e;u=v
        t=u;b=d;i=rank
        while t>cap:
            b,j=undo(b);t-=j;i-=1
        yield dict(cap=cap,home=t,rank=i,board=digest(b),rows=rows)

def encode(block):
    return (json.dumps(block,separators=(',',':'))+'\n').encode()
folder=Path('report/forecasts/growth')
if __name__=='__main__':
    for item in blocks():
        cap=item['cap'];path=folder/f'{cap}.json';data=encode(item)
        if '--replay'in sys.argv:check(path.read_bytes()==data)
        else:
            check(not path.exists())
            temp=path.with_suffix('.tmp')
            with temp.open('xb')as out:
                out.write(data);out.flush();os.fsync(out.fileno())
            temp.rename(path)
            import time
            dest=Path('report/raw/predictions')/path.name
            tmp=dest.with_suffix('.part')
            with tmp.open("xb")as g:
                g.write(data);g.flush();os.fsync(g.fileno())
            check(hashlib.sha256(tmp.read_bytes()).digest()==hashlib.sha256(data).digest())
            tmp.rename(dest)
            with (folder.parent/'deposited.txt').open('a')as g:
                print(cap,digest(data),time.time_ns(),file=g,flush=True)
                os.fsync(g.fileno())
        print(cap,len(item['rows']),sum(r['delay']==2 for r in item['rows']),digest(data),flush=True)
