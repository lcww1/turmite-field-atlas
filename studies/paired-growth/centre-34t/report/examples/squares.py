"""How the last failed centre join differs from the first surviving one."""
from centre34 import Path,json,H,W,C,step,site,cycle,check,replay
from links32 import compress,opposite
from hashlib import sha256
GRAPHS=[
 [(1,1),(2,1),(3,1),(0,1),(7,3),(8,259),(5,3),(4,41),(6,270)],
 [(1,1),(2,1),(3,1),(0,1),(8,260),(5,4),(6,4),(4,41),(7,271)]]
def field(q):return bytearray(map(int,''.join(q['digits'])))
def table(d,e):
    vs=cycle(d,H)
    check(len(vs)==4)
    nodes=vs+list(map(opposite,vs))+[C]
    graph=compress(d,set(nodes))
    g=[(nodes.index(graph[p][0]),graph[p][1])for p in nodes]
    check(g==GRAPHS[e])
    for m in range(16):
        f=d.copy();a,b,c,h=bits=[(m>>j)&1 for j in range(4)]
        for p,v in zip(vs,bits):
            k=site(p)
            check(d[k]==(0 if e else 4))
            f[k]+=v
        u=cycle(f,H)
        length=len(u);first=u.index(C) if C in u else 0
        at=distance=hit=0
        for _ in range(9):
            j=(at^4) if at<8 and bits[at%4] else at
            at,n=g[j];distance+=n
            if not at:break
            if at==8 and not hit:hit=distance
        check(at==0 and (length,first)==(distance,hit))
        want=(a or h) if e else (b or c) and not (a and h)
        check(bool(first)==bool(want))
        if e and a:check(first==260 and (not h or length==532))
        yield (e,m,a,b,c,h,length,first)
def bridge():
    packets=json.loads(Path(__file__).with_name('centre34.json').read_text())
    v=packets[1]
    d=field(v)
    t=v['call']['home']
    for digit in (4,5,6,7,8,9,0):
        p=H
        if digit==0:check(d==field(packets[2]))
        for i in range(4):
            k=site(p)
            check(d[k]==digit)
            d[k]=(digit+1)%10
            p=step(p,(p[2]+(3 if digit==4 else 1))%4);t+=1
            check((p==H)==(i==3))
            if digit in (5,6,7,8,9):check(C not in cycle(d,H))
        if digit==4:check(sha256(d).hexdigest()==v['call']['after'])
    check(t==packets[-1]['call']['home'] and sha256(d).hexdigest()==packets[-1]['call']['before'])
    return list(table(field(v),0))+list(table(field(packets[2]),1))
if __name__=='__main__':
    for s in replay():print(s)
    for e,m,a,b,c,h,n,j in bridge():
        if m in (0,1,3,7,15):print(('failed','successful')[e],str(a)+str(b)+str(c)+str(h),n,j or 'detached')
