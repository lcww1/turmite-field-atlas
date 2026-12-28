"""Relate the two standalone replays and the physical 14-step diagnostic to the run."""
from score60 import *
def main():
    expected={56435459718080,56515251402312,56515251402644}
    by={u:d for u,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())) if u in expected}
    check(len(by)==3)
    d=bytearray(by[56435459718080]);t=56435459718080
    for p in ring(d):step(d,p,True);t+=1
    check(t==56435459718596)
    q=Q['gate'];z=Q['entry'];L=ring(d,q)
    check(len(L)==108 and L.index(z)==14)
    path=L[:14];places={p[:2]for p in path}
    check(all(outer(v)for v in path))
    u=56515251402312
    check(by[u]==decompress((P/'examples/link60/home.gz').read_bytes()))
    check(ring(by[u],q)[:15]==L[:15])
    m=55031730760820
    check(next(d for a,k,d in iter_unpack('<QQ20064s',decompress((P/'witness/panel60.gz').read_bytes()))if a==m)==decompress((P/'examples/three60/home.gz').read_bytes()))
    first=56515251402903;sites=[];observed={'link60':[],'three60':[]}
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            x=int(line.split(',',1)[0])
            if x>=u+1056:break
            if x<m or m+696<=x<t:continue
            a=tuple(map(int,line.split(',')))
            if m<=x<m+696:observed['three60'].append(a[:5])
            if u<=x<u+1056:observed['link60'].append(a[:5])
            if t<=x<=first+14 and a[1:3]in places:sites.append(a)
    check([v[:5]for v in sites if v[0]<first]==[(first-1,45,5,2,3)])
    check([v[1:4]for v in sites if v[0]>=first]==L[:15])
    for name,rows in observed.items():
        with (P/f'examples/{name}/outer.csv').open()as f:
            next(f)
            check(rows==[tuple(map(int,v))for v in csv.reader(f)])
    keys='clock x y h digit previous home'.split()
    save('arc',keys,[dict(zip(keys,v))for v in sites])
    print('Pair from',t,'to',first,'spacing 14, one earlier contact preserving turn. Witnesses matched.')
if __name__=='__main__':main()
