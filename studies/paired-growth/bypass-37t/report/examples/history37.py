"""Ten earlier histories. Standard library only. Digits start at 34 trillion.
Observation masks say which sites have since been read after 36 trillion.
No claim that each mask occurs in a physical run."""
from gates36 import *
H=(0,0,0)
sites=((43,1),(43,-2),(45,1),(45,-2))
keys=[ix(*s) for s in sites]
letters='NSUL'
start=(6,6,9,9)
visits=(5,5,2,2)
times=((169,172,173),(177,180,181))
T=(43,1,2)
small=((42,0),(43,0),(45,0),(46,0),(43,1),(44,1),(44,2),(45,2))
turns='RLRLLLRR'
def history(v):
    a,b,u,l=map(int,v)
    tag='W' if u and l else 'CW' if u or l else 'C'
    return (tag if a else '-',tag if b else '-')
def expected(bits):
    s=bits[:2].count('0');g=bits[2:].count('0')
    e=int(s==2)
    return (2**s-e)*(1+g)+e
def observed(m):
    return ''.join(str(m>>i&1)for i in range(4))
def bits(d):return ''.join(str(int(u==r))for u,r in zip(d,start))
def compatible(v,m):return all((not x)or y=='1' for x,y in zip(map(int,m),v))
def controls():
    counts=[loadInterval(i)for i in (34,35,36)]
    a,b,c=counts
    limits=[]
    for k,s,n in zip(keys,start,visits):
        need(a[k]%10==s and c[k]-a[k]==n and c[k]%10==1 and a[k]<=b[k]<=c[k])
        limits.append(options(s,n))
        need(options(s,n+1)==[s])
    return list(product(*limits))
def earlier():
    old=json.loads((R/'west36.json').read_text())
    need(old['home']==35581028190820)
    d=bytearray.fromhex(old['digits'])
    need(all(d[j]==1 for j in keys))
    paths={};trace=None;rows=[]
    for digits in controls():
        v=bits(digits)
        # Two edits giving the same final turn still get independent replays.
        f=d.copy()
        for j,u,n in zip(keys,digits,visits):f[j]=(u+n)%10
        p=H;seq=[];events=[]
        for k in range(349):
            if k==0 or c in (0,4):
                z=loop(f,H)
                tag=('C' if C in z else '')+('W' if W in z else '') or '-'
            seq.append(tag)
            if k==348:break
            j=cells(p);need(j!=-1 and j not in keys)
            c=f[j];events.append((*p,c));f[j]=(c+1)%10;p=step(p,c)
            need((p==H)==(k==347))
        if trace is None:trace=events
        need(trace==events)
        h=history(v)
        want=['-']*349
        for label,group in zip(h,times):
            for k in group:want[k]=label
        need(seq==want)
        paths[digits]=tuple(seq)
        rows.append(dict(start=''.join(map(str,digits)),bits=v,first=h[0],second=h[1]))
    need(len(paths)==100 and len(set(paths.values()))==10)
    return rows,paths
def table(paths):
    result={}
    for n in range(16):
        m=observed(n)
        valid=[d for d in paths if all(
            all(RIGHT[(j+k)%10]==RIGHT[(s+k)%10]for k in range(r+int(o)))
            for j,s,r,o in zip(d,start,visits,m))]
        need(valid==[d for d in paths if compatible(bits(d),m)])
        seq=set(paths[d]for d in valid)
        tags=sorted(set('/'.join(history(bits(d))) for d in valid))
        need(len(seq)==len(tags)==expected(m))
        result[m]=dict(observed=m,assignments=len(valid),histories=len(seq),survivors=' '.join(tags))
    for n in range(16):
        for i in range(4):
            if not n>>i&1:
                need(result[observed(n|1<<i)]['histories']<result[observed(n)]['histories'])
    return result
def initialArc():
    d=bytearray(x%10 for x in loadInterval(36))
    need(''.join(RIGHT[d[ix(*s)]]for s in small)==turns)
    a=loop(d,T)
    need(len(a)==860 and H not in a and a[4]==(45,1,2) and a[315]==W and a[416]==(-43,-1,2))
    need([(i,z)for i,z in enumerate(a[:832])if z[:2] in sites]==
        [(0,T),(4,(45,1,2)),(827,(45,-2,3)),(831,(43,-2,3))])
    # Standalone segment with writes, on the initial field, outside chronology.
    p=T
    for i in range(832):
        need(p==a[i]);k=cells(p);p=step(p,d[k]);d[k]=(d[k]+1)%10
    return a
if __name__=='__main__':
    rows,paths=earlier();r=table(paths);initialArc()
    print('100 assignments, 349 states each, 10 distinct histories. All 16 observation masks passed.')
    print('Mask order NSUL. 1 means read since 36 trillion.')
    for m in ('0000','1000','1010','1011','1111'):
        print(m,r[m]['assignments'],'digit choices,',r[m]['histories'],'histories')
    print('Separate 860-pose loop. Conditional departure offsets 0, 4, 827, 831.')
