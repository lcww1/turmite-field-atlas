"""Independent finite checks, including records that were preempted elsewhere."""
import argparse
from bisect import bisect_right
from collections import Counter, defaultdict
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parent
W = '225522542225422352666306331044203331443143'
F = '2225422461255266630633104420333144314402554'
P = '225522422254322'
R = '1236'
U, V = '111111222', '222221111'
core = re.compile('[1236][045]24[045]554').fullmatch
keep = re.compile('[1236][12]22222[12][1236]').fullmatch
last = re.compile('[1236][12]222[12][12][1236][1236]').fullmatch
def turns(word):
    return ''.join('LRRRLLR'[int(c)] for c in word)

def rows(name):
    with subprocess.Popen(['zstd','-qdc',ROOT/'data'/(name+'.zst')],
                          stdout=subprocess.PIPE,text=True) as job:
        for line in job.stdout:
            yield line.split()
        if job.wait():
            raise RuntimeError(name)

def forecast(s):
    for j in range(0,len(s),9):
        a = s[j:j+9]
        if not keep(a):
            return j//9 + int(bool(last(a))), a
    raise AssertionError('short strip')

def runs():
    counts = {w:int(n) for n,w in rows('words')}
    assert all(turns(w)==turns(W) for w in counts)
    A = {}
    for t,x,y,h,n,l,r,c in rows('turns'):
        assert l in counts and r in counts
        A[int(t)] = tuple(map(int,[x,y,h,n,c]))
    assert sum(a[3] for a in A.values())==sum(counts.values())==10794145
    assert sum(a[4] for a in A.values())==counts[W]==10539314
    print(len(counts),'old words,',len(A),'runs,',sum(a[3]>=1000 for a in A.values()),'at least 1000')
    print('Maximum',max((a[3],t,*a[:3]) for t,a in A.items()))
    direct = F+'3551000246'+'522542225422352666306331054203331443142'
    X = [(A[int(t)][3],int(t)) for t,w in rows('history') if w==direct]
    assert len(X)==526 and max(X)==(5155,57753276094)
    print('Literal 92',len(X),'distinct lengths',len(set(n for n,t in X)),min(X),max(X))
    return A

def trials(A):
    trials, contacts = {}, {}
    for name in ['watch.tsv','late.tsv']:
        for mode,t,*w in rows(name):
            t = int(t)
            if mode=='S':
                x,y,h,f,p,n,b = w
                assert t not in trials and turns(f)==turns(F)
                trials[t] = (int(x),int(y),int(h),f,p,int(n),b)
            else:
                r,z,h,p,m,b = w
                assert t in trials and t not in contacts and trials[t][4]==p
                assert t+43<=int(r)<10**11
                contacts[t] = int(r),int(z),int(h),int(m),b
    print(len(trials),'43-turn preparations,',len(trials)-len(contacts),'censored')
    pos, gains = {}, {}
    for exact in [True,False]:
        counts = Counter()
        for t,(x,y,h,f,p,n,b) in trials.items():
            if p!=P or (exact and f!=F):
                continue
            counts['ready']+=1
            if t not in contacts:
                counts['censored']+=1
                continue
            r,z,q,m,l = contacts[t]
            if (z,q)!=(2,1):
                continue
            counts['port']+=1
            assert A.get(r+39,(0,0,0,0))[3]==m
            if m:
                assert A[r+39][:3]==(x,y,h) and n
                counts['positive']+=1
                pos[r+39] = t,n,m,b,l
                counts['copies']+=m
            counts['same' if n==m else 'loss' if n>m else 'gain']+=1
            if n<m:
                assert b in (U,V)
                gains[t] = x,y,h,n,r,m,b,l
        print('Literal' if exact else 'Stencil',dict(counts))
    assert len(pos)==34336 and len(gains)==364
    return pos,gains

def sides(A, gains):
    views = {}
    times = [[(0,0)] for i in range(4)]
    for row in rows('views'):
        t,d,n,z,r,x,y,c = map(int,row)
        views[d,n] = (t,z,r,x,y,c)
        times[d].append((t,n))
    for v in times:
        v.sort()
    def cap(t,x,y,h):
        def limit(a):
            v = times[(1-a)%4]
            return v[bisect_right(v,(t,10**6))-1][1]-[y,x,-y,-x][a%4]
        return min(limit(h),limit(h+1)-4)
    equal = 0
    for t,(x,y,h,n,r,m,b,l) in gains.items():
        change = cap(r,x,y,h)-cap(t+43,x,y,h)
        assert change>0
        equal += change==m-n
    print('Equal changes of the nearer limit and the forecast',equal)
    clocks = list(A)
    assert clocks==sorted(clocks)
    targets = {}
    for row in rows('cuts'):
        t,d,n,z,r,_,_,_,_,_,T,u,v,h = map(int,row)
        st = clocks[bisect_right(clocks,T)-1]
        x,y,g,q,_ = A[st]
        j,i = divmod(T-st,42)
        if j>=q or i or (d+g)%4!=1:
            continue
        X = [x,y,-x,-y]
        assert (X[d]-n+j,X[(d+1)%4]-z-j)==(u,v)
        p = (r-v)//2
        assert u==-r and h==1 and v==r-2*p and q-j==r-2
        targets[T] = d,n,z,r,p,st
    assert len(targets)==56
    return targets,views

def strips(A,pos,gains,targets):
    at = {v[-1]:T for T,v in targets.items()}
    assert len(at)==len(targets)
    saved = {}
    shapes = Counter()
    seen = set()
    for s,c,b in rows('strips'):
        t = int(s)
        assert t not in seen
        seen.add(t)
        n = A[t][3]
        assert core(c) and len(b)==9*(n+1)
        m,stop = forecast(b)
        assert m==n
        if t in pos:
            assert c=='34245554' and stop==pos[t][4]
            if pos[t][0] in gains:
                saved[pos[t][0]] = b
        if t in at:
            T = at[t]
            h = b[9*((T-t)//42):-9]
            assert h==h[:9]*(n-(T-t)//42)
            shapes[h[:9]]+=1
    assert seen==A.keys()
    print('Contact strips',dict(shapes),'from this preparation',len(at.keys()&pos.keys()))
    return saved

def landings(targets,views):
    terminal = '115511541125422352666306221044202231334223524300320021'
    totals = Counter()
    for T,t,q,radius,x,y,c,s in rows('landings'):
        T,t,q,radius,x,y,c = map(int,(T,t,q,radius,x,y,c))
        d,n,z,r,p,st = targets[T]
        assert t-T==42*(r-2)+4*p+50 and q==1 and p>=2
        assert turns(s[:54])==turns(terminal)
        assert s[54:]=='0011'*(p-2)+'0110'
        assert radius==max(2,p-1)
        if p>=3:
            assert (x,y,c)==(-p,-p,3)
        else:
            assert (x,y,c)==(-3,-3,4)
        totals['preempted' if views[d,n+1][0]<t else 'record']+=1
        if views[d,n+1][0]!=t:
            assert (d,n,t)==(2,1750,724086281)
        else:
            assert views[d,n+1][1:3]==(z-1,radius)
        totals['interior' if r>=2*p+4 else 'exterior']+=1
        totals['base' if s[:54]==terminal else 'variant']+=1
    assert sum(totals.values())==3*len(targets)
    print('At the predicted clock',dict(totals))

def unit(axis,j):
    """Layer, slot, incoming heading relative to u, old digit."""
    for b in range(0,10,2):
        for k,h,c in ([(8-b,0,0),(7-b,3,0),(8-b,2,1),(7-b,3,1)] if axis==U else
                      [(9-b,3,1),(8-b,0,1),(9-b,1,0),(8-b,0,0)]):
            i = j+1-c-min(0,5-k) if axis==U else j+5-c-min(k,5)
            yield i,k,h,c

def check_sweeps(gains,saved):
    events = defaultdict(list)
    for line in rows('sweep'):
        t,ix,d,c,h,_ = map(int,line)
        i,k = divmod(ix,11)
        assert t+43<=d<gains[t][4]
        events[t].append((d,i,-1 if k==10 else k,h,c))
    ok = Counter()
    gaps = []
    extras = Counter()
    missing = Counter()
    windows = set()
    exceptions = []
    tails = []
    total = read = 0
    for t,(x,y,h,n,r,m,axis,stop) in gains.items():
        stamps = defaultdict(list)
        observed = []
        for d,i,k,a,c in events[t]:
            if i<m and 0<=k<9:
                observed.append((i,k,a,c))
            if c<2 and ((axis==U and k<=8) or (axis==V and k>=0)):
                j = i+c-1+(min(0,5-k) if axis==U else min(k,5)-4)
                stamps[j].append((d,(i,k,a,c)))
        ideal = []
        prev = t+42
        for j in range(n,m):
            pattern = list(unit(axis,j))
            ideal.extend(w for w in pattern if w[0]<m and 0<=w[1]<9)
            seq = stamps[j]
            starts = [d for a,(d,_) in enumerate(seq) if a+20<=len(seq) and
                      seq[a:a+20]==list(zip(range(d,d+20),pattern))]
            if not starts:
                gaps.append((t,m-j))
            else:
                assert len(starts)==1 and starts[0]>prev and starts[0] not in windows
                prev = starts[0]+19
                windows.add(starts[0])
                ok[axis]+=1
        total+=len(ideal)
        read+=len(observed)
        # Recover initial digits from the independent launch strip.
        tape = [int(z) for z in saved[t][:9*m]]
        for i,k,a,c in reversed(observed):
            assert tape[9*i+k]==(c+1)%7
            tape[9*i+k]=c
        assert forecast(''.join(map(str,tape)))==(n,axis)
        # Test a counterfactual with just the projected unit sweeps.
        for i,k,a,c in ideal:
            assert tape[9*i+k]==c
            tape[9*i+k]=c+1
        test = ''.join(map(str,tape))
        assert all(keep(test[j:j+9]) for j in range(0,9*m-9,9))
        assert last(test[-9:])
        # The common ordered subtrace and every exceptional departure.
        I,O = set(ideal),set(observed)
        assert len(I)==len(ideal) and len(O)==len(observed)
        assert [z for z in ideal if z in O]==[z for z in observed if z in I]
        for i,k,a,c in O-I:
            if c==2:
                assert 0<=i<=6 and k in [0,8]
                extras[k]+=1
            else:
                assert t==11113252572 and i==m-1 and k>=5 and c==1
                extras['tip']+=1
        for i,k,a,c in I-O:
            assert axis==U and (i,k,a,c)==(m-1,5,3,1)
            missing[t]+=1
            tails.append([(j+min(0,5-l)-m,j+min(5,l)-m,h,q) for j,l,h,q in observed
                          if j+min(0,5-l)>=m-3])
        if [z for z in observed if z[3]<2]!=ideal:
            exceptions.append(t)
    assert len(tails)==2 and tails[0]==tails[1] and len(tails[0])==41
    assert sorted(gaps)==sorted((t,i) for t in [556424020,58888473465] for i in (1,2,3))
    assert len(windows)==32105
    print('Added blocks',sum(g[5]-g[3] for g in gains.values()),'full sweeps',dict(ok))
    print('Projected',total,'observed',read,'extra',dict(extras),'missing',dict(missing))
    print('Ordered 0/1 exceptions',sorted(exceptions))

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--lists',type=Path,help='write the two replay inputs and stop')
    args = parser.parse_args()
    assert __debug__
    A = runs()
    pos,gains = trials(A)
    targets,views = sides(A,gains)
    if args.lists:
        with (args.lists/'targets').open('w') as f:
            for T in sorted(targets):
                print(T,*targets[T],file=f)
        with (args.lists/'gains').open('w') as f:
            for t in sorted(gains):
                print(t,*gains[t][:6],file=f)
        return
    saved = strips(A,pos,gains,targets)
    landings(targets,views)
    check_sweeps(gains,saved)
    print('All finite checks passed')

if __name__=='__main__':
    main()
