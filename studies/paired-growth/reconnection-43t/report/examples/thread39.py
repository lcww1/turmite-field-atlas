"""Four actual trips, starting immediately before each departure from home."""
from swap39 import *
from struct import iter_unpack
upper=(43,1,2);lower=(43,-2,1)
def cases():
    return list(iter_unpack('<QQ20064s',decompress(Path(__file__).with_name('thread39.gz').read_bytes())))
def grid(g):
    return {(j%132-55,j//132-76):v for j,v in enumerate(g)}
def arcs(d):
    return [follow(z,d)for z in (upper,lower)]
def apply(u,rank,g):
    d=grid(g)
    paths=arcs(d)
    home=follow(H,d)
    log=[];read=[]
    for n,z in enumerate(home):
        x,y,h=z;c=d[x,y]
        if z in (upper,lower):read.append((u+n,x,y,h,c))
        d[x,y]=(c+1)%10
        if c in (0,4) and any((x,y)==v[:2]for path in paths for v in path):
            nxt=arcs(d)
            for j in range(2):
                a,b=paths[j],nxt[j]
                if a!=b:
                    log.append(dict(home=u,trip=rank+1,t=u+n,x=x,y=y,h=h,c=c,
                        arm=j,before=len(a),after=len(b),connected=int(H in b),
                        retained=len(set(a)&set(b))))
            paths=nxt
    copy=grid(g)
    need(home==follow(H,copy,True) and copy==d)
    return paths,log,read
def main():
    sizes=[4,8,20,32]
    for i,(u,r,g)in enumerate(cases()):
        p,v,w=apply(u,r,g)
        need(all(len(q)==sizes[i]and H not in q for q in p))
        need(not set(p[0])&set(p[1]))
        need(w==([(u+214,43,1,2,9),(u+221,43,-2,1,9)]if not i else []))
        print(u,r+1,'reads',w,'closing lengths',list(map(len,p)))
        if i:
            joins=[[],[]];durations=[]
            for e in v:
                arm=joins[e['arm']]
                if e['connected'] and not arm:arm.append(e['t'])
                if not e['connected'] and arm:durations.append(e['t']-arm.pop())
            need(joins==[[],[]]and durations==[[],[2,2],[8,4],[1,3,9]][i])
            print('Durations in states',durations)
if __name__=='__main__':main()
