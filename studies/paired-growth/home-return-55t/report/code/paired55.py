"""Check the observed two-step link against all physical reads, independent frames and closures."""
from score55 import *
def main():
    t=52503311909077;u=52662474169525
    a=Q['entry'];b=Q['gate'];mid=(45,5,0)
    ledger=[]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            s,x,y,h,c,prev,home=map(int,line.split(','))
            if s<t-3:continue
            if s>u+2:break
            if (x,y)in(a[:2],mid[:2],b[:2]):
                ledger.append((s,x,y,h,c,prev,home))
    links=[q for q in ledger if q[1:3]!=b[:2]]
    check([q[:5]for q in links]==[(t-3,45,5,2,8),(t,45,4,1,0),(u,45,4,1,1),(u+1,45,5,0,9)])
    check(links[2][5]==t and links[3][5]==t-3)
    check(ledger[-1][:5]==(u+2,*b,3))
    with (P/'examples/link55/ledger.csv').open()as f:
        ref=f.readlines()[1:]
    with (P/'raw/walk.outer').open()as f:
        next(f)
        phys=[s for s in f if '52503311909074'<=s<'53919633804318' and tuple(map(int,s.split(',')[1:3]))in (a[:2],b[:2],mid[:2])]
    check(ref==phys)
    scans=dict(iter_unpack('<Q20064s',decompress((P/'examples/link55/home.gz').read_bytes())))
    records=[]
    for start,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five55.gz').read_bytes())):
        if start in scans:check(scans.pop(start)==d)
        if start<links[1][-1]or start>links[2][-1]:continue
        L=ring(d,a);M=ring(d,b)
        if start==links[1][-1]:check(b not in L and H in L)
        else:check(L[1:3]==[mid,b])
        cur=bytearray(d);p=H
        for j in range(start,v):
            if j==t:check(p==a and (cur[idx(a)],cur[idx(mid)])==(0,9) and step(cur,a)!=mid)
            if u<=j<=u+2:check(p==[a,mid,b][j-u])
            p=step(cur,p,True)
            if j==t:check(step(cur,a)==mid and step(cur,mid)==b)
        new=ring(cur,a)
        check(p==H and new[1:3]==[mid,b])
        records.append(dict(home=start,close=v,trip=k,old=len(L),new=len(new),before=radi(L),after=radi(new),distance=new.index(b),
                 linked=int(H in new),digit_a=cur[idx(a)],digit_mid=cur[idx(mid)]))
    check(not scans)
    check(records[0]['home']==links[1][-1] and records[-1]['home']==links[2][-1])
    check([r['close']for r in records if r['linked']]==[links[2][-1]])
    save('pairedHistory',list(records[0]),records)
    keys='t x y h digit previous home'.split();save('pairedReads',keys,[dict(zip(keys,q))for q in ledger])
    print('Stable two-step link',u-t-1,'intervening clocks,',records[-1]['trip']-records[0]['trip']-1,'strictly intervening trips,',len(records)-2,'selected intervening trips')
if __name__=='__main__':main()
