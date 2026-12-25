"""Walk from an empty lattice. Classify the two upper digits at every
four-step home trip and record the earliest occurrence of each type."""
from itertools import product
from collections import Counter
D=((0,1),(1,0),(0,-1),(-1,0))
H=(0,0,0)
def must(test):
    if not test:raise ValueError("invalid square")
def turn(c):return -1 if 1<=c<=4 else 1
def move(p,c):
    x,y,h=p;h=(h+turn(c))%4;dx,dy=D[h]
    return x+dx,y+dy,h
def projection(f,s):
    b=((0,0,2),(s,0,2+s),(s,-1,0),(0,-1,2-s))
    out=[]
    for p in b:
        while True:
            p=move(p,f.get(p[:2],0))
            if p in b:break
        out.append(b.index(p))
    return ''.join(map(str,out))
def allowed(g,u,v,phase):
    a=(u+phase)%2
    b=(v+phase)%2
    return {'0123':True,'0213':b==1,'1032':a==b,'3012':a==b==1,
            '3120':a==1,'3210':a==b==1}[g]
def catalogue():
    return {(s,g,u,v,p)for s in (-1,1)for g in ('0123','0213','1032','3012','3120','3210')
            for u,v,p in product(range(10),range(10),range(2))
            if turn(u)==s==turn(v) and allowed(g,u,v,p)}
def run(stop=3_088_076):
    expected=catalogue()
    first={};f={};p=H;start=0;rank=0
    for t in range(stop+1):
        if p==H:
            if t:
                must((t-start)%8==4);rank+=1
            start=t;must(rank%2==(t//4)%2)
            u=f.get((0,0),0);s=turn(u);v=f.get((s,0),0)
            if turn(v)==s:
                must(f.get((0,-1),0)==u and f.get((s,-1),0)==v)
                g=projection(f,s);key=s,g,u,v,rank%2
                must(key in expected)
                first.setdefault(key,t)
                if len(first)==len(expected):break
        c=f.get(p[:2],0);f[p[:2]]=(c+1)%10;p=move(p,c)
    return first
if __name__=='__main__':
    a=run()
    print(len(a),len(catalogue()),max(a.values()),Counter(z[1] for z in a))
    must(set(a)==catalogue() and len(a)==312 and max(a.values())==3_088_076)
