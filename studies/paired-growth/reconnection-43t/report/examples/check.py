"""Run with Python 3.10 or later, without third-party packages."""
from shield36 import *
import sys
H=(0,0,0)
def sample():
    return [(row['home'],bytearray.fromhex(row['digits'])) for row in json.loads((R/'tile35.json').read_text())]
def state(d):
    a=loop(d,C);b=loop(d,W)
    return [int(H in a),int(H in b),int(W in a),len(a),len(b)]
def physical(d,t,inspect=False):
    z=H;p=[];reads=[];changes=[];last=state(d)if inspect else None
    while True:
        k=cells(z);need(k!=-1 and len(p)<40128)
        c=d[k]
        if k in G:reads.append([t+len(p),*z,c])
        p.append(z);d[k]=(c+1)%10;z=step(z,c)
        if inspect and c in (0,4):
            now=state(d)
            if now[:3]!=last[:3]:changes.append([len(p)-1,*now])
            last=now
        if z==H:break
    return p,reads,changes
def history():
    a=sample()
    need([t for t,d in a]==[34426230198792,34674517095072,34674517095452])
    base=[];real=[];reads=[]
    for n,(t,d)in enumerate(a):
        f=d.copy();p,r,_=physical(f,t);real.append(p);reads+=r;base.append(f)
        need(len(p)==[580,380,380][n])
    need(base[1]==a[2][1])
    need(reads==[[34426230198998,45,1,2,9],[34426230199165,45,-2,1,9],
                 [34674517095638,45,1,2,0],[34674517095645,45,-2,1,0]])
    rows=[];groups={}
    for hi,lo in product(range(5,10),repeat=2):
        for j,(t,f) in enumerate(a):
            d=f.copy()
            for k,w in ((U,hi),(L,lo)):
                need(d[k]==(9+int(j>0))%10)
                d[k]=(w+int(j>0))%10
            p,r,events=physical(d,t,j==2)
            need(p==real[j]and all(d[i]==q or i in G for i,q in enumerate(base[j])))
            if j!=2:continue
            mode=RIGHT[d[U]]+RIGHT[d[L]]
            end=state(d);want=[0,0,1,856,856]if hi!=lo and 9 in (hi,lo)else [0,0,0,12,844]if hi==lo==9 else [0,0,0,28,828]
            need(end==want)
            need([r[0]for r in events]==([186]if hi==9 else [])+([193]if lo==9 else [])+[199])
            need(groups.setdefault(mode,(events,end))==(events,end))
            rows.append(dict(upper=hi,lower=lo,mode=mode,changes=events,final=end))
    return dict(reads=reads,rows=rows)

def digits(v):return bytearray(k%10 for k in v)
def local(t,u):
    a=loadInterval(t);b=loadInterval(u)
    r=report(a,b)
    if (t,u)==(34,35):validate(r)
    return r
def distances(d,a,b):
    free,wide,_=freedom(a,b)
    return shortest(d,free),shortest(d,wide-G)
def scanAll(include=True):
    counts={t:loadInterval(t)for t in ([34,35,36]if include else[34,35])}
    out={}
    for t,d in sample():out[str(t)]=scan(d)
    for t,a in counts.items():out[str(t)]=scan(digits(a))
    for t,u in ((34,35),(35,36),(34,36)):
        if u not in counts:continue
        free,wide,_=freedom(counts[t],counts[u])
        out[f'{t}-{u}']=scan(digits(counts[u]),free)
    return out
def certificates():
    a,b=map(loadInterval,(34,35))
    data={}
    for label,path,n in [('any',False,254),('same_path',True,251)]:
        m=solve(a,b,path)
        need(m['minimum']==n and len(m['one_omitted'])==n)
        data[label]=m
    return data
def west():
    row=json.loads((R/'west36.json').read_text())
    need(row['home']==35581028190820)
    windows=[(a-row['home'],b-row['home'])for a,b in row['windows']]
    need(windows==[(168,169),(171,173),(176,177),(179,181)])
    old=bytearray.fromhex(row['digits'])
    need(old[U]==old[L]==1)
    baseline=None
    for mode in ('LL','LR','RL','RR'):
        f=old.copy()
        for v,j in zip(mode,(U,L)):f[j]=1 if v=='L'else 9
        p=H;path=[];counts=[0,0]
        for j in range(349):
            h=loop(f,H)
            live=any(x<j<=y for x,y in windows)
            need((C in h,W in h)==(live and mode!='LL',live and mode!='RR'))
            need((W in loop(f,C))==(mode[0]!=mode[1]))
            counts[0]+=C in h;counts[1]+=W in h
            if j==348:break
            k=cells(p);need(k!=-1 and k not in G and p not in (C,W,(48,10,0)))
            c=f[k];path.append((*p,c));p=step(p,c);f[k]=(c+1)%10
            need((p==H)==(j==347))
        if baseline is None:baseline=path
        need(path==baseline)
        print(mode,'states sharing home with centre and west',counts)

def schedules():
    row=json.loads((R/'west36.json').read_text())
    old=bytearray.fromhex(row['digits'])
    # Order of the two shutters follows the physical walk. For the
    # additional windows one pair of switches on each side suffices.
    groups=[[(44,4),(45,2)],[(43,1)],[(43,-2)],[(44,-5),(45,-3)]]
    times=[[162,163],[169,172,173],[177,180,181],[187,188]]
    a=loadInterval(34)
    def codes(k):
        start,edit={116:(6,5),77:(7,8),48:(8,9),39:(9,7)}[a[k]]
        n={116:5,77:3,48:2,39:2}[a[k]]
        need(start==a[k]%10 and old[k]==(start+n)%10)
        need(edit in choices(start,n)[1])
        return (edit+n)%10
    seen=set();proper=None
    for mask in product(range(2),repeat=4):
        selected={x for m,g in zip(mask,times)if m for x in g}
        changed={ix(x,y)for m,g,v in zip(mask,groups,(0,1,1,0))if m!=v for x,y in g}
        for mode in ('LL','LR','RL','RR'):
            f=old.copy()
            for i in changed|{k for k,j in zip((U,L),mode)if j=='R'}:f[i]=codes(i)
            seq=[];p=H;tr=[]
            for j in range(349):
                # Changing a non-boundary digit leaves all frozen paths unchanged.
                if j==0 or last in (0,4):
                    ring=loop(f,H);pair=(C in ring,W in ring)
                need(pair==(j in selected and mode!='LL',j in selected and mode!='RR'))
                if any(pair):seq.append((j,pair))
                if j==348:break
                k=cells(p);need(k!=-1)
                last=f[k];tr.append((*p,last));f[k]=(last+1)%10;p=step(p,last)
                need((p==H)==(j==347))
            if proper is None:proper=tr
            need(tr==proper);seen.add(tuple(seq))
    need(len(seen)==46)
    print('64 literal controls, 46 different target schedules on the same 348 moves')

def main():
    testDigits()
    h=history()
    print('Historical gate reads',h['reads'])
    r=local(34,35)
    need([x[:5]for x in r['gate_assignments']]==[[q['upper'],q['lower'],q['mode'],*q['final'][2:4]]for q in h['rows']])
    print('34 to 35 trillion. Used, flexible, gate counts',r['used'],r['editable'],r['counts'])
    print('Same circuit for',r['connected']*25//r['assignments'],'of 25 gate assignments')
    print('Bypass using untouched sites',r['untouched_only'])
    for k,m in certificates().items():
        print(k,'minimum fixed turns',m['minimum'],'omission witnesses',len(m['one_omitted']))
    end=(R/'counts36.gz').exists()
    if end:
        west()
        schedules()
        for t in (35,34):
            v=local(t,36)
            print(t,'to 36 trillion. Used, flexible, gate counts and protected',v['used'],v['editable'],v['counts'],v['protected']['xor'])
    if '--all' in sys.argv:
        for k,item in scanAll(end).items():print(k,summary(item))
    print('All selected circuit checks passed.')
if __name__=='__main__':main()
