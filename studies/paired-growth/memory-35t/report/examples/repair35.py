"""Expand the square to three columns and classify immediate second chances.
Report move counters immediately before the read/writes. No future input."""
from check import inspect,initial,blank,turn,must,cycle,replay,word,predict,H,C,planar
from itertools import permutations
from links32 import cost
from pathlib import Path
import json
def reflect(p):
    return all(p[(3-v)%5]==(3-i)%5 for i,v in enumerate(p))
def contract(p,j,post):
    # Travel from the four exterior outlets to the next retained inlet.
    out=[];loc=4
    for k,u in enumerate([1,0,4,3] if post else [None,1,2,3]):
        if u is None:out.append('3');continue
        path=[]
        while True:
            must(u not in path);path.append(u)
            if u==j:loc=k
            a=p[u]
            if post:
                if a==1:u=2;continue
                out.append('0-321'[a]);break
            if a>2:u=4 if a==3 else 0;continue
            out.append(str(a));break
    return ''.join(out)+str(loc)
def cases():
    P=list(filter(reflect,filter(planar,permutations(range(5)))))
    must(len(P)==10)
    table={}
    for p in P:
        for j in range(6):
            a=contract(p,j,False)
            if a not in ('32101','31201'):continue
            b=contract(p,j,True)
            must(j==1 and p[1] in (1,2) and b in ('30120','32100','31200'))
            table[''.join(map(str,p))]=a,b
    must(len(table)==6)
    return table
def five(d,s,q):
    # Ports are the first outside pose after exiting the rectangle,
    # then the first pose after returning to its boundary.
    r=1 if s>0 else 3;l=4-r
    outputs=[(-s,1,0),(s,1,0),(2*s,-1,r),(0,-2,2),(-2*s,-1,l)]
    inputs=[(0,0,2),(s,0,l),(s,-1,0),(-s,-1,0),(-s,0,r)]
    pi=[];L=None;weights=[]
    for j,z in enumerate(outputs):
        n=1
        while z not in inputs:
            if z==q:
                must(L is None and j==1);L=n
            z=blank.move(z,initial(d,z));n+=1
            must(n<=80256)
        weights.append(n);pi.append(inputs.index(z))
    must(L is not None and sorted(pi)==list(range(5)))
    return ''.join(map(str,pi)),L,weights[0]
def forecast(d,q):
    key,home,nodes,jump=inspect(d,q)
    s=home[1][0];w=initial(d,(-s,0,0))
    must(key in ('32101','31201') and all(initial(d,v) in (0,4) for v in home))
    if turn(w)!=-s:return None
    g,L,U=five(d,s,q)
    before,after=cases()[g]
    must(before==key and L==jump[nodes[5]][1])
    a=4 if s==1 else 6
    b=cost(w);must(b<=a)
    first=4*b
    success=a==b or after=='30120'
    attach=first+int(b<a) if success else None
    distance=(1+L if a==b else 2+L+U) if success else None
    return dict(source=key,ports=g,after=after,flank=w,outer_wait=a,inner_wait=b,
                L=L,U=U,terminal_square=first,rejoin=attach,distance=distance,
                read=first+4+distance if success else None)
def walk(d):
    p=H;seq=[]
    while True:
        x,y,h=p;c=initial(d,p)
        must(-55<=x<=76 and -76<=y<=75 and len(seq)<80256)
        d[132*(y+76)+x+55]=(c+1)%10
        seq.append(p);p=blank.move(p,c)
        if p==H:return seq
def verify(d,q,physical=True):
    r=forecast(d,q)
    must(r is not None and replay(d,q)[2]=='0110')
    v=d.copy();must(len(walk(v))==4)
    for t in range(4,r['terminal_square']+1,4):
        key,m,z,rr=replay(v,q)
        must(key==r['after'])
        if t<r['terminal_square']:must(z=='0000' and m==0)
        elif r['read'] is None:must(z=='0000')
        else:
            must(z.index('1')+t==r['rejoin'] and z[-1]=='1' and rr[-1]==r['distance'])
        must(len(walk(v))==4)
    # General symmetric test fields need not have the reachable-board labels.
    trip=walk(v) if physical else cycle(v,H)
    if r['read'] is None:must(q not in trip)
    else:must(t+4+trip.index(q)==r['read'])
    return r
def main():
    here=Path(__file__).resolve().parent
    table=cases()
    print('Planar reflected three-column transitions',table)
    bundle=json.loads((here/'repairs35.json').read_text())
    for record in bundle:
        d=bytearray.fromhex(record['digits'])
        must(len(d)==20064 and max(d)<10)
        for name,q in record['targets'].items():
            r=verify(d,tuple(q))
            print(record['home'],name,r['ports'],r['flank'],r['terminal_square'],r['rejoin'],r['read'])
    from check import field
    boards=json.loads((here/'flanks35.json').read_text())
    must(set(boards)=={f"{s}:{g}"for g in table for s in (-1,1)});n=0
    for label,(s,cells) in boards.items():
        g=label.split(":")[1];must(label==f"{s}:{g}")
        for w in range(10):
            if turn(w)!=-s:continue
            d=field(cells,s,15)
            for y in (0,-1):d[132*(y+76)+55-s]=w
            must(verify(d,C,physical=False)['ports']==g);n+=1
    must(n==60);print('Flank tests',n)
if __name__=='__main__':main()
