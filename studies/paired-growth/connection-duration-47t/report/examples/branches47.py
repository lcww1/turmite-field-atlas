"""A dynamic prefix test. Only follow a new branch at a change on the current path to Z.
The CSV from the full-cycle experiment is consulted after all calls have been generated.
"""
from hybrids47 import *
from collections import defaultdict
ROOT=Path(__file__).parent

def predict(board,u=U,check_full=False):
    d=bytearray(board);p=H
    for t in range(u,JOIN):p=step(d,p,True)
    check(p==O)
    p=step(d,p,True)
    return update(d,p,Z,check_full,395)

def update(d,p,Z,check_full=False,length=None):
    path=[];v=H
    while v!=Z:
        path.append(v);v=step(d,v)
        check(v!=H and len(path)<=80256)
    if length is not None:check(len(path)==length)
    locations={q:i for i,q in enumerate(path)}
    def at(q):return locations.get(q,len(path))
    calls=[];flips=0
    for dt in range(1,40129):
        if p==H:return 0,None,None,flips,calls
        check(p!=Z)
        c=d[idx(p)];a=opposite(p)
        if c in (0,4):flips+=1
        # Only two incoming headings are possible on this parity class.
        if c in (0,4) and (p in locations or a in locations):
            b,q=(p,a) if at(p)<at(a) else (a,p)
            k=at(b);m=at(q);n=len(path)
            if m<n:
                kind='shorten'
                path=path[:k+1]+path[m+1:]
            else:
                v=step(d,q);tail=[]
                while v not in (q,H):
                    check(v!=Z and v not in locations and len(tail)<80256)
                    tail.append(v);v=step(d,v)
                if v==H:
                    kind='cut'
                    if check_full:
                        step(d,p,True)
                        check(Z not in ring(d))
                    calls.append((dt,p,c,k,kind,n,0,len(tail)))
                    return dt,p,c,flips,calls
                check(q!=Z)
                kind='insert'
                path=path[:k+1]+tail+[q]+path[k+1:]
            calls.append((dt,p,c,k,kind,n,len(path),abs(len(path)-n)))
            locations={q:i for i,q in enumerate(path)}
            check(len(locations)==len(path))
        p=step(d,p,True)
        if check_full and c in (0,4):
            full=ring(d);check(path==full[:full.index(Z)])
    raise ValueError('no cut')

def generate():
    f,g=two();js=[j for j in range(len(f))if f[j]!=g[j]]
    check(len(js)==13)
    rows=[];counts=Counter()
    for m in range(8192):
        d=f.copy()
        for i,j in enumerate(js):
            if m>>i&1:d[j]=g[j]
        k,p,c,flips,marks=predict(d,check_full=m in (0,8191,2823,2855,2830,2831))
        kinds=' '.join(z[4]for z in marks)
        rows.append(dict(mask=m,first=marks[0][0],duration=k,pose=p,digit=c,changes=flips,queries=len(marks),actions=kinds))
        counts[kinds]+=1
        if m in (0,8191,2823,2855,2830,2831):print(m,marks,flush=True)
    return rows,counts

def main():
    rows,counts=generate()
    with (ROOT/'hybrids47.csv').open()as f:
        for a,b in zip(rows,csv.DictReader(f),strict=True):
            check([a['mask'],a['duration'],*a['pose'],a['digit']]==[int(b[k])for k in ('mask','cut','x','y','h','digit')])
    file=ROOT/'branches47.csv'
    if '--write'in sys.argv:
        with file.open('w',newline='')as dest:
            w=csv.DictWriter(dest,list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
    with file.open()as f:check(list(csv.DictReader(f))==[{k:str(v)for k,v in a.items()}for a in rows])
    print('exact',len(rows),'turn changes',sum(a['changes']for a in rows),'queries',sum(a['queries']for a in rows),
          'longest deferral',max(a['duration']-a['first']for a in rows),counts.most_common(10))
if __name__=='__main__':main()
