"""One 212-move trip, two displayed rows of gates, 21 reflected choices.
Standard library only. Offsets count physical departures from the home cut.
"""
from routes43 import *
from itertools import product
T=42075589478292
Z=(-6,46,0)
LABELS=[16,19,35,86,87]
def board():
    g=bytearray(decompress(Path(__file__).with_suffix('.gz').read_bytes()))
    need(len(g)==20064 and same_field(g))
    return g

def criterion(selected):
    a,b,c,d,e=[j in selected for j in LABELS]
    return c and (not d or e or (b and not a))

def arrangements(d):
    P,f,sw=trip(d);tags={P[j][:2]:j for j in sw if P[j][1]>=0}
    need(len(P)==212 and cycle(d)==P and same_field(f))
    need(len(tags)==21 and len(sw)==42 and len(set(P[j][:2]for j in sw))==42)
    need({P[j][:2]for j in sw if P[j][1]<0}=={(x,-y-1)for x,y in tags})
    need(components(d,P,sw)==(18,928))
    return P,f,sw,tags

def certificate(d):
    P,f,sw,tags=arrangements(d)
    # Each pair of adjacent vertices carries a common switch label.
    # The two absorbing endpoints are Z (success) and any downward exit.
    tails=[w for j in tags.values()for w in (P[j],opposite(P[j]))]
    vertices=tails+[Z,None]
    need(len(set(vertices))==44 and tails[0]==H)
    def follow(v,choice):
        p=step(choice,v)
        for _ in range(40128):
            if p[1]<0:return 43
            if p in vertices:return vertices.index(p)
            p=step(d,p)
        raise ValueError('no terminal')
    rows=[(j,follow(v,d),follow(v,f)) for v in tails for j in [tags[v[:2]]]]
    for i,(j,x,y)in enumerate(rows):
        need(rows[i^1]==(j,y,x) and x!=0)
    need(len({x for j,x,y in rows if x<43})==sum(x<43 for j,x,y in rows))
    masks=[0]*44
    for n in range(32):
        chosen={k for i,k in enumerate(LABELS) if n>>i&1}
        reach={0};todo=[0]
        while todo:
            i=todo.pop()
            if i>=42:continue
            j,x,y=rows[i]
            ends=[y if j in chosen else x] if j in LABELS else [x,y]
            for p in ends:
                if p not in reach:reach.add(p);todo.append(p)
        need((42 in reach)==criterion(chosen) and (43 in reach)!=criterion(chosen))
        for i in reach:masks[i]|=1<<n
        # Check one deterministic assignment for each pattern.
        need((Z in cycle(apply(P,f,d,chosen)))==criterion(chosen))
    return rows,masks

def lean(d):
    rows,masks=certificate(d)
    node=lambda v:(v<<32)|masks[v]
    body=',\n  '.join(str((node(i),j,node(x),node(y)))for i,(j,x,y)in enumerate(rows))
    return ('-- Generated from north43.py. Low 32 bits carry reachability.\n'
        'namespace Gate43\nabbrev Row := Nat × Nat × Nat × Nat\n'
        'def graph : List Row := [\n  '+body+']\n'+
        ''.join('def '+k+' : Nat := '+str(node(i))+'\n'for i,k in [(0,'home'),(42,'goal'),(43,'stop')])+
        'end Gate43\n')

def check():
    d=board();P,f,sw,tags=arrangements(d)
    z=from_tags(P,f,d,tags,Z)
    need(z['distance']==1 and z['ways']==1 and z['critical']=={35})
    need(P[35]==(-2,13,1) and len(cycle(d,Z))==304 and Z not in P)
    solo=cycle(apply(P,f,d,[35]))
    need(len(solo)==820 and Z in solo)
    field=d.copy();edits=[];on=False
    for j,v in enumerate(P):
        step(field,v,True)
        if j in sw:
            L=cycle(field);now=Z in L
            if on!=now:edits.append((j,now,len(L)))
            on=now
    need(field==f and edits==[(35,True,536),(86,False,148),(87,True,528)])
    Q,_,_=trip(f)
    need(len(Q)==836 and cycle(f)==Q and Q.index(Z)==224)
    gates=[]
    for j,p in enumerate(Q):
        if p[1]in (46,-47) and -6<=p[0]<=1:
            gates.append((T+212+j,*p,f[idx(p)]))
        step(f,p,True)
    need(len(gates)==16 and len({z[1:3] for z in gates})==16)
    need(all(row[-1]==8 for row in gates))
    certificate(d)
    return gates

if __name__=='__main__':
    a=check()
    print('Connection changes at offsets 35, 86 and 87. Only 35 is indispensable.')
    print('One pair alone gives length 820. All pairs give 836.')
    print('Sixteen gate departures, first and last',a[0],a[-1])
    print('The 32 reachability tests cover all 2,097,152 assignments.')
