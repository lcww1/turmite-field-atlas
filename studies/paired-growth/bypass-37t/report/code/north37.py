"""When is a separate ring larger at the next home?
Compare initial and final successors of every pose on the original ring."""
from ast import literal_eval
from observe import read,need,board,records
from read37 import SEEDS,groups,seed,H,initial,step,cycle,BEGIN,END
from outer32 import sources
from race29 import dump
from pathlib import Path
import sys,zlib
from collections import Counter
from itertools import chain
A=Path('report/reference');B=Path('report/data')
EXAMPLE=35090775948060
def prior():
    buf=zlib.decompress((A/'opening-prior.zlib').read_bytes())
    r=read(A/'opening-prior.csv')
    need(len(buf)==len(r)*20064 and sum(int(a['rows'])for a in read(A/'opening-sources.csv'))==len(r))
    for j,k in enumerate(r):yield k,bytearray(buf[20064*j:20064*(j+1)])
def shapes():
    # A changed successor of s now enters a different circuit. With no
    # further altered source on the original cycle, the inserted path
    # ends at the opposite heading on the same site. Enumerate only
    # eight-turn words, using a consistent frozen turn per cell.
    from itertools import product
    valid=[]
    for word in product('LR',repeat=8):
        turn={};p=(0,0,3);seen={p}
        for v in word:
            if turn.setdefault(p[:2],v)!=v:break
            p=step(p,int(v=='L'))
            if p in seen:break
            seen.add(p)
        else:
            if p==(0,0,1):valid.append(''.join(word))
    need(len(valid)==6)
    return valid
def replay(r,d):
    u=int(r['home']);t=int(r['clock']);v=int(r['next_home']);s=literal_eval(r['partner'])
    a=cycle(d,s);base=set(a);n=len(a);p=H
    need(H not in base and n==int(r['cycle']) and n%4==0)
    actual=cycle(d,H)
    need(len(actual)==v-u and not (base&set(actual)))
    need(actual[t-u]==literal_eval(r['pose']))
    f=bytearray(d);changes=[];links=[];w=a;on=False
    sites=set(z[:2]for z in w)
    for clock,z in enumerate(actual,u):
        need(z==p)
        x,y,h=z;idx=(y+76)*132+x+55
        c=f[idx]
        if clock==t:need(c in (0,4) and c==int(r['read']))
        p=step(z,c);f[idx]=(c+1)%10
        if c not in (0,4) or (x,y)not in sites:continue
        w=cycle(f,s);sites=set(k[:2]for k in w)
        now=H in w
        changes.append((clock,z,c,len(w),int(now)))
        if on!=now:links.append((clock,now))
        on=now
    need(p==H and links[0]==(t,True))
    need(int(on)==int(r['at_next_home']))
    need((str(links[1][0])if len(links)>1 else '')==r['first_loss'])
    b=cycle(f,s)
    need(b==w)
    diff=[i for i,z in enumerate(a) if step(z,initial(f,z))!=a[(i+1)%n]]
    # For each rerouted original pose, the original opposite heading
    # was on the home trip. The new edge must therefore leave the old ring.
    path=set(actual)
    for i in diff:
        x,y,h=a[i]
        need((x,y,h^2)in path and step(a[i],initial(f,a[i]))not in base)
    left=base.copy();sizes=[]
    while left:
        seg=cycle(f,min(left));left.difference_update(seg);sizes.append(len(seg))
    extra=[]
    if len(diff)==1:
        j=diff[0];order=a[j+1:]+a[:j+1]
        dest=cycle(f,order[0]);extra=dest[n:]
        need(dest[:n]==order and len(sizes)==1 and len(extra)>=4 and len(extra)%4==0)
    need(len(b)%4==0)
    label='home' if on else 'split' if len(sizes)>1 else 'longer' if len(b)>n else 'same'
    need(label!='same' or b==a)
    if u==EXAMPLE:
        need(d==(A/'north36.bin').read_bytes())
        need(SEEDS[-1]in a and cycle(f,SEEDS[-1])==groups(seed())[-1])
        need([z[3]for z in changes]==[668,664,20]and n==12 and len(extra)==8)
    def relative(seq):
        x,y,_=s
        return '|'.join(f'{i-x},{j-y},{h}'for i,j,h in seq)
    signature=relative(extra)if len(extra)==8 else ''
    word=''
    if len(extra)==8:
        source,=[a[j] for j in diff]
        need(source==s and extra[-1]==(*s[:2],s[2]^2))
        word=''.join('L'if 1<=initial(f,z)<=4 else 'R'for z in [s]+extra[:-1])
    origin=relative(a)if n==12 else ''
    return dict(end=r.get('end',37),home=u,clock=t,partner=s,original=n,changed=len(diff),
         eight_turns=word,detour_relative=signature,original_relative=origin,
         detached=int(not on),first_cut=r['first_loss'],flips=len(links),parts=len(sizes),
         held=len(base&set(b)),final=len(b),added=len(b)-n,label=label,
         ports=' '.join(str(a[i])for i in diff),detour=' '.join(map(str,extra))if len(extra)<=32 else '',
         sizes=' '.join(map(str,sorted(sizes))),sequence=' '.join(str(z[3])for z in changes))
def register():
    a=seed();bs=groups(a);universe={z[:2]for g in bs for z in g}
    need(len(universe)==31)
    ends=[r for r in records('report/raw/walk')if r['kind']in ('I','C')]
    f=board(ends[0]);g=board(ends[-1])
    count=Counter()
    with open('report/raw/walk.outer')as stream:
        next(stream)
        for row in stream:
            t,x,y,rest=row.split(',',3);z=int(x),int(y)
            if z in universe:count[z]+=1
    need(all(count[z]==g[z]-f[z]for z in universe))
    # An unchanged edge set follows from no visits. Also check the four
    # endpoint cycles by following the actual final digits.
    b=bytearray(g[x,y]%10 for y in range(-76,76)for x in range(-55,77))
    rows=[]
    for k,s,l,m in zip(('upper','lower','square','north'),SEEDS,bs,groups(b)):
        seen=sum(count[z]for z in {p[:2]for p in l})
        if not seen:need(l==m)
        rows.append(dict(name=k,seed=s,before=len(l),after=len(m),identical=int(l==m),visits=seen))
    print('Distinct-site departures on original four loops',sum(count.values()))
    return rows
def main():
    old='--prior'in sys.argv
    orig=prior()
    rows=[replay(*v) for v in (orig if old else chain(orig,sources(False)))]
    need(len({v['clock'] for v in rows})==len(rows))
    ref,=[z for z in rows if z['home']==EXAMPLE]
    need(ref['detour_relative'] and ref['original_relative'])
    legal=shapes()
    print('Eight-turn words',Counter(r['eight_turns'] for r in rows if r['eight_turns']))
    for r in rows:
        need(not r['eight_turns'] or r['eight_turns'] in legal)
        r['translated_insert']=int(r['detour_relative']==ref['detour_relative'])
        r['translated_base']=int(r['original_relative']==ref['original_relative'])
        if r['translated_insert']:print('Same insertion',r['home'],r['original'],r['final'],r['translated_base'])
    for label,sel in [('old',[v for v in rows if int(v['end'])<37]),('new',[v for v in rows if int(v['end'])==37])]:
        print(label,len(sel),len(set(x['home'] for x in sel)),Counter((v['changed'],v['label']) for v in sel))
        print('Single-edge detours on detached loops',Counter(v['added']for v in sel if v['changed']==1 and v['detached']))
        print('12→20',[z['home'] for z in sel if (z['original'],z['final'],z['label'])==(12,20,'longer')])
    if not old:
        dump(B,'detour37',rows)
        dump(B,'north37',register())
if __name__=='__main__':main()
