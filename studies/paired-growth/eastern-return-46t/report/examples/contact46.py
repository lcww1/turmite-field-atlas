"""Run locally with Python 3.10+ and span44.py. Add --full for the C++20 replay."""
from span44 import *
from struct import unpack
import os,sys,subprocess,tempfile
p=Path(__file__).resolve()
T=45053984503368
U=45065628085636
W=45065628085775
ANCHOR=(36,7,1)
def quota(c):
    return next(k for k in range(1,11) if (1<=c<=4)!=(1<=(c+k)%10<=4))
def verify(full):
    buf=decompress(p.with_suffix('.gz').read_bytes())
    t,f,u,g=unpack('<Q20064sQ20064s',buf)
    check((t,u)==(T,U))
    original=ring(f,ANCHOR);sites={idx(z)for z in original}
    check(H not in original and len(original)==24 and ring(g,ANCHOR)==original)
    with p.with_suffix('.csv').open() as inp:
        next(inp)
        records=[tuple(map(int,s.split(',')))for s in inp]
    check([a[0]for a in records]==[45062295734321,45064202891071,45064202891074,W])
    d=bytearray(f);hits=Counter();edits={}
    for clock,x,y,h,c in records:
        v=x,y,h;i=idx(v)
        check(opposite(v)in original and v not in original and d[i]==c)
        if clock==W:
            check(all(g[j]==d[j] for j in sites))
            a=bytearray(g);q=H
            for _ in range(W-U):q=step(a,q,True)
            check(q==v and a[i]==c)
            check(not set(original)&set(ring(a)))
            step(a,v,True);check(set(original)<=set(ring(a)))
        hits[i]+=1
        for name,amount in [('natural',quota(f[i])),('one',max(1,quota(f[i])-1)),('ready',1)]:
            if hits[i]==amount and name not in edits:edits[name]=clock
        check((c in (0,4))==(clock==W))
        d[i]=(c+1)%10
    check(edits==dict(natural=W,one=45064202891071,ready=45062295734321))
    for mode in ['natural','one','ready']:print(mode,edits[mode],'wait',edits[mode]-T)
    if full:
        with tempfile.TemporaryDirectory()as tmp:
            cmd=Path(tmp)/'contact46'
            subprocess.run([os.getenv('CXX','c++'),'-O3','-std=c++20',str(p.with_suffix('.cpp')),'-o',cmd],check=True)
            mask=bytes(int(i in sites)for i in range(20064))
            for mode in ['natural','one','ready','suppressed']:
                v=subprocess.run([cmd,mode],input=f+mask+g,capture_output=True,check=True)
                got=[tuple(map(int,s.split()))for s in v.stdout.decode().splitlines()]
                stop=edits.get(mode,W)
                want=[row for row in records if row[0]<=stop]
                check([s[:4]for s in got]==[s[:4]for s in want])
                if mode=='natural':check(got==want)
                for (_,x,y,h,c),(_,_,_,_,base)in zip(got,want,strict=True):
                    check((1<=c<=4)==(1<=base<=4))
                if mode=='suppressed':
                    check(all(c==f[idx((x,y,h))]for _,x,y,h,c in got))
                else:check(got[-1][-1]in (0,4))
                print('Full replay',mode,'through',stop,'passed',flush=True)
if __name__=='__main__':verify('--full'in sys.argv)
