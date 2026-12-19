"""Independent literal verification of candidate histories and their compulsory turns."""
from search import *
from collections import Counter,defaultdict
import gzip
import target
D=[(0,1),(1,0),(0,-1),(-1,0)]
assert D==list(target.D)
def compatible(w,tape):
    for i,letter in enumerate(tape):
        if w[i%len(w)]!=letter:
            return i
    return None

def replay(n,line):
    mark,word,t,id_,X,Y,H=line.split()
    t,i,X,Y,H=map(int,(t,id_,X,Y,H))
    a,b,c=targets.splits(n)[i]
    m=n-2
    assert mark=='hit' and word not in (word+word)[1:-1] and word.startswith(target.prefix(n))
    u,v=D[H]
    if c==m:
        X+=u-v;Y+=v+u
        t+=28*m+66+8*(a+b+c)
        a,b,c=target.flip(n,(a,b,c))
    x,y,h=-u*X-v*Y,v*X-u*Y,(1-H)%4
    P={'V':(1,-4),'K':(2,-4),'U':(0,-5),'B':(1,-5),'G':(0,-4),'F':(-1,-5),'C':(2,-5)}
    by={cell:s for s,cell in P.items()}
    cnt=Counter()
    tracks=defaultdict(str)
    records=[]
    rankword=[]
    first=[]
    for j in range(t):
        if j==t-12*n+21:
            assert (x,y,h)==(2,-3,0)
            approach=cnt.copy()
            width=len(rankword)
        pos=x,y
        z=cnt[pos]
        letter=word[z%len(word)]
        if z==len(rankword):
            rankword.append(letter)
            first.append((j,x,y))
        assert rankword[z]==letter
        if j<t-12*n+21 and pos in by:
            tag=by[pos]
            tracks[tag]+='NESW'[h]
            records.append((j,tag,h,z,letter))
        cnt[pos]=z+1
        h=(h+(1 if letter=='R' else 3))%4
        x+=D[h][0];y+=D[h][1]
    assert (x,y,h)==(0,0,1)
    protected=Counter({p:b for p,b in cnt.items() if target.zone(*p)})
    assert protected==target.history(n,(a,b,c))
    F,G=tracks['F'].count('W'),tracks['G'].count('W')
    V,K=tracks['V'],tracks['K']
    assert V.count('S')==m+1 and set(V)<=set('NS')
    assert K and set(K)<=set('EW')
    assert sum((h+(1 if letter=='R' else 3))%4==0 for _,tag,h,z,letter in records if tag=='K')==m
    assert records[-1][1]=='K'
    if G==m+3:assert len(V)>=2*m+4 and len(K)>=m+2 and 'W' in K[:m]
    order=min(i,(n-1)*(n-3)*(n-4)-1-i)
    return dict(n=n,order=order,word=word,phase=i,clock=t,rank=len(rankword),width=width,F=F,G=G,
        V=len(V),VN=V.count('N'),K=len(K),U=len(tracks['U']),B=len(tracks['B']),
        patternV=V,patternK=K,patternB=tracks['B'],patternU=tracks['U'],
        patternG=tracks['G'],patternF=tracks['F'],patternC=tracks['C'],
        X=X,Y=Y,H=H),records,rankword,first
def emit(filename,rows):
    with open(filename,'w',newline='') as out:
        w=csv.DictWriter(out,fieldnames=list(rows[0]),lineterminator='\n')
        w.writeheader()
        w.writerows(rows)
if __name__=='__main__':
    rows=[]
    for n in [9,10]:
        for tag in ['control','near']:
            group=[]
            for line in (base/f'{tag}{n}.txt').read_text().splitlines():
                rr,events,tape,first=replay(n,line)
                group.append(dict(group=tag,**rr))
            if n==9 and tag=='control':
                assert sorted(r['F'] for r in group)==[10]*3 and max(r['K']for r in group)==22
            print(n,tag,len(group),'orders',len(set(r['order']for r in group)), 'profiles',Counter((r['F'],r['G'],r['V'],r['K'],r['B']) for r in group))
            rows.extend(group)
    emit('approaches.csv',rows)
    # Collapse an unlimited history down to an 88-letter word, allowing any suffix.
    conflicts=[]
    for r in read(q/'fixed10.csv'):
        if int(r['length'])==88:continue
        d=tuple(map(int,map(r.get,'abc')))
        i=targets.splits(10).index(d)
        line=' '.join(['hit',r['rule'],r['time'],str(i),r['x'],r['y'],r['heading']])
        rr,events,tape,first=replay(10,line)
        idx=compatible(r['rule'][:88],tape)
        assert idx is not None
        aidx=idx%88
        conflicts.append(dict(order=rr['order'],word=r['rule'],first_rank=aidx,first_clock=first[aidx][0],
                              first_x=first[aidx][1],first_y=first[aidx][2],turn=tape[aidx],conflict=idx,
                              bad_clock=first[idx][0],bad_x=first[idx][1],bad_y=first[idx][2],required=tape[idx]))
    emit('conflicts.csv',conflicts)
    print('first-conflicts',Counter(r['conflict']for r in conflicts))
