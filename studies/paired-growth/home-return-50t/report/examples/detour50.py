"""A four-pose insertion, checked without a forecast implementation.
Liam Welsh, lcww1. Python 3.10 or newer. Offsets refer to departures.
"""
import csv,gzip,hashlib,sys
from pathlib import Path
root=Path(__file__).resolve().parent
H=(0,0,0);O=(-36,11,3);Z=(-39,6,3);A=(-35,11,2);B=(-33,12,1)
P=(-33,11,2);C=(-33,12,3);b=(-33,11,0)
D=[(-32,11,1),(-32,12,0)]
start=47000376599820;opening=47000376599939
def check(ok):
    if not ok:raise RuntimeError('witness mismatch')
def site(p):
    x,y,h=p
    check(-55<=x<=76 and -76<=y<=75)
    return 132*(y+76)+x+55
def step(d,p,write=False):
    x,y,h=p;j=site(p);c=d[j]
    if write:d[j]=(c+1)%10
    h=(h+(-1 if c in [1,2,3,4]else 1))%4
    return x+(h==1)-(h==3),y+(h==0)-(h==2),h
def ring(d,p=H):
    path=[];q=p
    while True:
        path.append(q);q=step(d,q)
        if q==p:return path
        check(len(path)<80256)
def initial():
    d=bytearray(gzip.decompress((root/'trip50.gz').read_bytes()))
    check(len(d)==20064 and hashlib.sha256(d).hexdigest()=='0673095314aba5f05726596cf0070b1e5dc594a7d2047a437d598915dbdea909')
    p=H
    for k in range(opening-start):
        check(k==0 or p!=H);p=step(d,p,True)
    check(p==O and d[site(A)]==4 and d[site(B)]==9 and Z not in ring(d))
    return d
def run(x,y):
    d=initial();d[site(A)]=x;d[site(B)]=y
    v=step(d,O,True);f=d.copy();before=ring(d);prefix=before[:before.index(Z)]
    check(len(prefix)==137)
    poses=[];records=[];first=0;lost=0
    for n in range(1,21):
        q=v;c=d[site(q)];poses.append(q);v=step(d,q,True)
        after=ring(d);now=after[:after.index(Z)]if Z in after else []
        records.append([x,y,n,*q,c,'L'if 1<=c<=4 else'R',len(now)])
        if not first and now!=prefix:first=n
        if not lost and not now:lost=n
        if n==11 and x==3:
            check(q==P and c==4 and first==11)
            # These are exactly the old intervals and update equalities
            # used by the two conditional path lemmas in Detour50.lean.
            lead=prefix[:prefix.index(b)];rest=prefix[len(lead)+1:]
            check(step(d,b)==step(f,P) and step(d,P)==step(f,b))
            if y==9:
                tail=before[before.index(P)+1:]
                check(Z not in lead+[b]+tail)
                check(all(step(f,r)==step(d,r)for r in lead+tail))
                check(after==lead+[b]+tail and not now)
            else:
                check(step(f,B)==P and step(d,C)==step(f,B))
                check(before[before.index(P)+1:before.index(C)]==D)
                check(all(step(f,r)==step(d,r)for r in lead+D+rest))
                check(now==lead+[b]+D+[C,P]+rest)
        if n==10 and x==3:
            check(q==B and v==P and now==prefix)
    return first,lost,poses,records
def main():
    rows=[];paths={}
    for x,y,first,loss in [(4,9,7,7),(4,0,7,7),(3,9,11,11),(3,0,11,19)]:
        a,k,p,r=run(x,y);check(a==first and k==loss)
        paths[x,y]=p;rows.extend(r)
        print((x,y),'first route change',a,'first cut',k)
    p=paths[3,9];q=paths[3,0]
    check(p[:14]==q[:14] and p[14]!=q[14])
    print('Matched through offset 14. At 15:',p[14],q[14])
    file=root/'trace50.csv'
    if '--write'in sys.argv:
        with file.open('w',newline='')as dest:
            w=csv.writer(dest,lineterminator='\n')
            w.writerow('A B offset x y h digit turn distance_after'.split());w.writerows(rows)
    with file.open()as f:
        r=csv.reader(f);next(r)
        check(list(r)==[[str(a)for a in row]for row in rows])
if __name__=='__main__':main()
