"""Bounded analysis of the saved RLLLLRRRRR states, using no stored home times.
Run with Python 3.11+ from a fresh output directory. The argument points at
the extracted evidence folder. No writes to that folder.
"""
import csv, struct, sys, hashlib
from pathlib import Path
from collections import Counter
from statistics import median

src=Path(sys.argv[1]).resolve()
out=Path.cwd()
word='RLLLLRRRRR'
H=(0,0,0)
vec=((0,1),(1,0),(0,-1),(-1,0))
def verify(test,why):
    if not test:raise ValueError(why)
sha={n.strip().removeprefix('./'):h for h,n in (line.split(maxsplit=1) for line in (src/'SHA256SUMS').read_text().splitlines())}
def load(p):
    data=p.read_bytes()
    verify(hashlib.sha256(data).hexdigest()==sha[p.relative_to(src).as_posix()],p)
    return data
def read(p):
    return [{k:int(v) for k,v in row.items()} for row in csv.DictReader(load(p).decode().splitlines())]
def save(name,data):
    with (out/name).open('x',newline='') as fp:
        w=csv.DictWriter(fp,fieldnames=data[0].keys(),lineterminator='\n')
        w.writeheader();w.writerows(data)
def point(r):return r['x'],r['y'],r['heading']
def state(p,r):
    a=r['offset'];b=a+r['bytes'];buf=load(p/'counts.bin')[a:b]
    width=r['east']-r['west']+1
    verify(len(buf)==16*width*(r['north']-r['south']+1),'size')
    f={(r['west']+i%width,r['south']+i//width):n for i,(n,t) in enumerate(struct.iter_unpack('<QQ',buf)) if n}
    verify(sum(f.values())==r['t'] and len(set(f)|{point(r)[:2]})==r['visited'],'snapshot')
    return f
def move(z,f):
    x,y,h=z;k=f.get((x,y),0);f[x,y]=k+1
    step=1 if word[k%10]=='R' else -1
    h=(h+step)%4;dx,dy=vec[h]
    return x+dx,y+dy,h
def undo(z,f):
    x,y,h=z;dx,dy=vec[h];x-=dx;y-=dy
    k=f[x,y]-1
    if k:f[x,y]=k
    else:del f[x,y]
    h=(h+(1 if word[k%10]=='L' else -1))%4
    return x,y,h
def check_home(f):
    verify(all(f.get((x,-1-y))==v for (x,y),v in f.items()),'count reflection at home')
def closest(r,field,reverse=False):
    f=field.copy();z=point(r);steps=0
    while z!=H:
        verify(steps<20000,'cap on local search')
        z=(undo if reverse else move)(z,f)
        steps+=1
    check_home(f)
    # Verify every inverse segment with a forward replay and vice versa.
    back=f.copy()
    for i in range(steps):
        if i:verify(z!=H,'closer home')
        z=(move if reverse else undo)(z,back)
    verify(z==point(r) and back==field,'round trip')
    return r['t']+(-steps if reverse else steps),f
def changed(a,b):
    delta={p:k-a.get(p,0) for p,k in b.items() if k!=a.get(p,0)}
    verify(a.keys()<=b.keys() and all(k>0 for k in delta.values()),'monotonicity')
    return delta
def static_tour(f,limit=20000):
    z=H;path=[]
    while True:
        verify(len(path)<limit,'contour bound')
        path.append(z);x,y,h=z
        h=(h+(1 if word[f.get((x,y),0)%10]=='R' else -1))%4
        dx,dy=vec[h];z=(x+dx,y+dy,h)
        if z==H:break
    return path
def verify_tour(t0,f,t1,g,markings):
    # Compute the principal contour from a frozen field, then dynamically
    # check every step, first return, both first landings and all counts.
    path=static_tour(f)
    verify(len(path)==t1-t0,'contour length')
    z=H;work=f.copy()
    reached=[]
    for j,expected in enumerate(path):
        verify(z==expected,'frozen turn vs actual')
        t=t0+j
        if t in markings:
            row,raw=markings[t]
            verify(z==point(row) and raw==work,'event')
            reached.append(t)
        z=move(z,work)
    verify(z==H and work==g and set(reached)==set(markings),'home state')
    touched=Counter(p[:2] for p in path)
    verify(max(touched.values())<=2 and all(touched[x,y]==touched[x,-y-1] for x,y in touched),'contour multiplicities')
    return len(path),len(touched)
def northward(delta):
    # For a closed segment, across y-1/2 the totals in the two directions
    # agree. Vertical arrivals on row y equal U_y + U_(y+1).
    rows=Counter()
    for (x,y),n in delta.items():
        if (x+y)%2==0:rows[y]+=n
    above=sum(n if y%2==0 else -n for y,n in rows.items() if y>=0)
    below=sum(n if y%2==1 else -n for y,n in rows.items() if y<0)
    verify(above==below and above>=0,'axis flux')
    return above
def direct(a,g,n,up):
    f=a.copy();z=H;count=0
    for _ in range(n):
        z=move(z,f)
        if z[1:]==(0,0):
            count+=1;verify(z==H,'northward off home')
    verify(z==H and f==g and count==up,'direct northward count')
    return count
def run():
    p=src/'input'
    ev={r['side']:(p,r) for r in read(p/'events.csv') if r['side']>=2}
    chunks=sorted((src/'raw/chunks').glob('b[0-9][0-9][0-9][0-9]'))
    for part in chunks:
        for r in read(part/'events.csv'):
            verify(r['side']==max(ev)+1,'missing side')
            ev[r['side']]=(part,r)
    end=read(chunks[-1]/'samples.csv')[-1]
    verify(max(ev)==152 and end['t']==10**12,'horizon')
    waits=[];cross=[];prior=None
    for e in range(2,153,2):
        p,r=ev[e];even=state(p,r)
        full=e!=152
        q,b=ev[e+1] if full else (chunks[-1],end)
        later=state(q,b)
        left,f=closest(r,even)
        right,g=closest(b,later,True)
        verify(r['t']<left<=right<b['t'],'ordered visits')
        middle=changed(f,g);total=changed(even,later)
        verify(sum(middle.values())==right-left and sum(total.values())==b['t']-r['t'],'clock totals')
        if left==right:verify(f==g,'single home')
        else:verify(middle.get((0,0),0)>0,'positive home tours')
        up=northward(middle)
        d=right-left
        observed=direct(f,g,d,up) if 0<d<=250000 else None
        verify(bool(up)==bool(d),'nonempty middle')
        waits.append(dict(even=e,residue=e%4,closed=int(full),start=r['t'],stop=b['t'],elapsed=b['t']-r['t'],
                    first_home=left,last_home=right,to_first=left-r['t'],between_homes=right-left,
                    after_last=b['t']-right,origin_departures=total.get((0,0),0),max_at_any_site=max(total.values()),
                    middle_origin_departures=middle.get((0,0),0),middle_distinct=len(middle),
                    northbound_crossings=up,moves_per_northbound=round(d/up,8) if up else None,
                    directly_counted=observed,
                    first_home_colour=f[0,0]%10,last_home_colour=g[0,0]%10))
        if prior:
            t0,initial,odd,at_odd=prior
            steps,cells=verify_tour(t0,initial,left,f,{odd['t']:(odd,at_odd),r['t']:(r,even)})
            verify(northward(changed(initial,f))==1,'crossing contour axis')
            cross.append(dict(odd=e-1,from_home=t0,entry=odd['t'],landing=r['t'],until_home=left,
                         approach=odd['t']-t0,crossing=r['t']-odd['t'],after=left-r['t'],
                         tour=steps,distinct_cells=cells,home_colour=initial[0,0]%10))
        prior=right,g,b,later
    for w in waits:
        verify((w['between_homes']==0)==(w['residue']==2),'observed class')
    print('closed from 2',Counter(w['residue'] for w in waits if w['closed']))
    print('60-crossing subset starting at 32 follows')
    save('home-waits.csv',waits);save('crossing-tours.csv',cross)
    for residue in [0,2]:
        group=[w for w in waits if w['even']>=32 and w['closed'] and w['residue']==residue]
        print('residue',residue,'n',len(group))
        for key in ['elapsed','origin_departures','max_at_any_site','between_homes','to_first','after_last']:
            a=[w[key] for w in group]
            print(key,min(a),median(a),max(a))
    print(len(cross),'validated frozen tours')
    print('closed middle total',sum(w['between_homes'] for w in waits if 32<=w['even']<=150))
    print('closed elapsed total',sum(w['elapsed'] for w in waits if 32<=w['even']<=150))
    print('directly tested middles',sum(w['directly_counted'] is not None for w in waits),sum(w['directly_counted'] or 0 for w in waits))
    print('latest',waits[-3:])
if __name__=='__main__':run()
