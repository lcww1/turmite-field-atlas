"""A 28-move trip opens a remote route. Run python3 -I return50.py."""
from pathlib import Path
from hashlib import sha256
import gzip,csv
base=Path(__file__).resolve().parent
start=47882000247932;opening=start+5;read=start+303
H=(0,0,0);E=(48,7,1);G=(46,5,1);A=(2,1,1);B=(2,-2,1)
dirs=((0,1),(1,0),(0,-1),(-1,0))
def need(ok,*why):
    if not ok:raise ValueError(why)
def key(p):
    x,y,h=p
    need(-55<=x<=76 and -76<=y<=75)
    return (y+76)*132+x+55
def left(c):return 1<=c<=4
def step(d,p,write=False):
    x,y,h=p;j=key(p);c=d[j]
    if write:d[j]=(c+1)%10
    h=(h+(-1 if left(c)else 1))%4
    return x+dirs[h][0],y+dirs[h][1],h
def circuit(d,p=H):
    q=p;L=[]
    while True:
        L.append(q);q=step(d,q)
        if q==p:return L
        need(len(L)<=40128)
def recover():
    d=bytearray(gzip.decompress((base/'image.gz').read_bytes()))
    # Recorded just before the gate departure, 296 steps after the start.
    p=(46,4,2);need(len(d)==20064 and d[key(p)]==4)
    for t in range(296):
        x,y,h=p;x-=dirs[h][0];y-=dirs[h][1]
        j=key((x,y,h));d[j]=(d[j]-1)%10
        p=(x,y,(h+(1 if left(d[j])else -1))%4)
    need(p==H)
    need(sha256(d).hexdigest()==(base/'replay.txt').read_text().strip())
    return d
def trial(source,a,b):
    d=source.copy();d[key(A)]=a;d[key(B)]=b
    need(circuit(d)==circuit(source) and len(circuit(d))==28)
    need(len(circuit(d,E))==740 and H not in circuit(d,E))
    v=H;tr=[];changes=[];heads=[];visit=[];gates=[];links=[];outer=[];last=0
    for j in range(1400):
        t=start+j;p=v;c=d[key(p)]
        if j<28:heads.append((p,left(c)))
        if p==E:visit.append((t,c))
        if p==G:gates.append((t,c))
        if max(abs(p[0]),p[1],-1-p[1])>=27:
            outer.append([t,*p,c])
        v=step(d,p,True)
        if j<28:
            L=circuit(d);n=L.index(E)if E in L else 0
            if n!=last:changes.append((j,n));last=n
            tr.append([a,b,j,*p,c,"L" if left(c) else "R",n])
            if j==5:
                need(p==(3,2,1)and c==0 and n==275 and len(L)==776)
                tail=L[L.index(v):];pref=L[:n]
                need(len(tail)==22 and L.index(v)>n)
                overlap=[(k,q) for k,q in enumerate(tail,1)if key(q)in set(map(key,pref))]
                need(overlap==[(2,(2,1,3))])
                need(d[key(A)]==a+1)
            if j>5 and a==1:need(E in L and L[:L.index(E)]==pref)
        if v==H:
            L=circuit(d);links.append((j+1,len(L),L.index(E)if E in L else 0))
            if len(links)==2:break
    need(links[0][0]==28 and len(links)==2)
    if (a,b)==(1,1):
        need(visit==[(read,5)] and gates==[(read-8,7)]and len(circuit(d,E))==4)
        with (base/'outer.csv').open()as f:
            r=csv.reader(f);next(r)
            need(outer==[list(map(int,q))for q in r])
    return heads,changes,links[0][1:],links[1][0]-28,[t-start-28 for t,c in visit],tr
def main():
    source=recover();need(source[key(A)]==source[key(B)]==1)
    need(all(source[k]==source[(151-k//132)*132+k%132]for k in range(20064)))
    rows=[];initial=None
    for a,b,L,n,reads in [(1,1,684,275,[275]),(1,3,776,275,[275]),(3,1,776,367,[367]),(3,3,28,0,[])]:
        head,changes,state,elapsed,visit,obs=trial(source,a,b)
        if initial is None:initial=head
        need(head==initial and state==(L,n) and elapsed==L and visit==reads)
        want=[(5,275)]
        if a==3:want+=[(7,0),(22,367)]
        if a==b==3:want.append((24,0))
        need(changes==want)
        rows.extend(obs)
        print((a,b),'changes',changes,'next trip length',L,'read offsets',visit)
    with (base/'trace.csv').open()as f:
        r=csv.reader(f);next(r)
        need(list(r)==[[str(q)for q in row]for row in rows])
    print('All four first trips have identical poses and turns. Only 1/1 was observed.')
if __name__=="__main__":main()
