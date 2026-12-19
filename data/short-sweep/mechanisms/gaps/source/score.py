"""Exact integer scoring. Argument one is the pinned Atlas decisions tree."""
import csv
from collections import Counter
import gzip
import hashlib
from pathlib import Path
import sys
if not __debug__:raise SystemExit('Enable assertions')
t,data,out=map(Path,sys.argv[1:])
N=1<<23
END=2*N-1
def rows(file):
    with file.open() as f:
        yield from csv.DictReader(f)
def save(name,records):
    with (out/name).open('w') as dest:
        writer=csv.DictWriter(dest,fieldnames=records[0],lineterminator='\n')
        writer.writeheader()
        writer.writerows(records)
def event(row):
    m,a,b,r,w,X,V,Y,z,F,L,d,e=map(int,row.values())
    assert b-a>m and w<=m and V+z==2*r and V>=abs(z)
    K=(V+abs(z))//2
    assert K==r+max(-z,0)
    H=X+Y+K
    assert L==X+Y+V and F==2*H+d-e
    p=H+2*w
    fee=2*w*p
    assert b-a<=fee
    return dict(area=m,opening=a,closing=b,returns=r,span=w,X=X,K=K,Y=Y,neg=max(-z,0),H=H,P=p,fee=fee)
def score(label,lo,hi):
    entries=[r for r in allrows if lo<=r['area']<=hi]
    count=len(entries)
    n=1<<(lo.bit_length()-1)
    assert hi<2*n
    points=Counter()
    extreme={}
    violations=Counter()
    debts=Counter()
    starts={}
    peaks={}
    for r in entries:
        m,R,X,Y,w,neg=r['area'],r['returns'],r['X'],r['Y'],r['span'],r['neg']
        Z=Y+2*w+neg
        points.update(dict(R=R,X=X,Y=Y,Z=Z,twice_span=2*w,neg=neg,P=r['P'],fee=r['fee'],duration=r['closing']-r['opening']))
        for side,diff in [('east',2*X-3*R),('out',2*Z-3*R)]:
            if not debts[side]:starts[side]=m
            debts[side]=max(0,debts[side]+diff)
            if side not in peaks or debts[side]>peaks[side][0]:
                peaks[side]=(debts[side],starts[side],m)
        for name,diff in [('east',2*X-3*R),('out',2*Z-3*R),('combined',r['P']-4*R),('row',neg)]:
            extreme[name]=max(extreme.get(name,(diff,m)),(diff,m))
            violations[name]+=int(diff>0)
    w=max(r['span'] for r in entries)
    R,X,Z,P,fee=[points[k] for k in ('R','X','Z','P','fee')]
    assert P==R+X+Z
    if lo==n and hi==2*n-1:
        tests={'span_ok':w*w<=4*n,'traffic_ok':64*P**2<=9*n**3,'fee_ok':2*fee<=3*n*n,
               'gate_ok':points['neg']==0,'east_ok':2*X<=3*R,'out_ok':2*Z<=3*R,
               'returns_ok':256*R**2<=n**3,'strong_ok':16*P**2<=n**3,'unit_fee_ok':fee<=n**2}
        if tests['east_ok'] and tests['out_ok'] and tests['returns_ok']:
            assert tests['strong_ok']
            if tests['span_ok']:assert tests['unit_fee_ok']
        if tests['span_ok'] and tests['traffic_ok']:assert tests['fee_ok']
        for k in tests:tests[k]=int(tests[k])
    else: tests={}
    fracs={'span_ratio':w*w/n,'traffic_ratio':P/n**1.5,'fee_ratio':fee/n**2,'return_ratio':R/n**1.5,
           'X_per_R':X/R,'Z_per_R':Z/R,'P_per_R':P/R}
    local={}
    for side,(peak,start,end) in peaks.items():
        # Verify the chosen worst interval against sums on the original rows.
        interval=[r for r in entries if start<=r['area']<=end]
        def amt(r):
            return r['X'] if side=='east' else r['Y']+2*r['span']+r['neg']
        assert peak==max(0,sum(2*amt(r)-3*r['returns'] for r in interval))
        local[side+'_debt']=peak
        local[side+'_debt_start']=start
        local[side+'_debt_end']=end
        local[side+'_ok_rolling']=int(peak<=n)

    for k in extreme:
        local[k+'_exceptions']=violations[k]
        if extreme[k][0]>0:
            worst.append(dict(group=label,comparison=k,difference=extreme[k][0],**table[extreme[k][1]]))
    return dict(group=label,lo=lo,hi=hi,long=count,max_span=w,**points,**tests,**local,
                **{k:f'{v:.12f}' for k,v in fracs.items()})
def digest_gzip(path):
    with gzip.open(path,'rb') as f:return hashlib.sha256(f.read()).hexdigest()
assert digest_gzip(data/'open.bin.gz')=='b2d9dcaaf4e80f9314ea3d6e69050bab2a056261f18dc4547797b5140321fd65'
anchors=list(rows(data/'anchors.csv'))
assert int(anchors[-1]['area'])==END and digest_gzip(data/'final.bin.gz')==anchors[-1]['sha256']
prior=[event(r) for r in rows(t/'gaps/data/raw.csv')]
assert len(prior)==12223
for r,c in zip(prior,rows(t/'gaps/data/costs.csv'),strict=True):
    assert all(r[key]==int(c[key]) for key in ('area','closing','span','H','fee'))
later=[event(r) for r in rows(data/'long.csv')]
allrows=prior+later
table={r['area']:r for r in allrows}
assert len(table)==len(allrows)
assert all(x['area']<y['area'] and x['closing']<y['opening'] for x,y in zip(allrows,allrows[1:]))
assert later[0]['area']==9780368 and later[-1]['area']<=END
assert later[0]['opening']==249918631096 and later[-1]['closing']<=int(anchors[-1]['time'])
assert sum(r['fee'] for r in allrows if r['area']<=127)==7442
worst=[]
bands=[score(str(2**k),2**k,2**(k+1)-1) for k in range(7,24)]
parts=[score('known_to_250B',N,9780367),score('new_terminal',9780368,END),
       score('overlap_to_300B',9780368,10877627),score('later_than_300B',10877628,END),
       score('overlap_to_350B',10877628,11909107),score('later_than_350B',11909108,END),
       score('secondary_suffix',12500001,END)]
for key in ('P','fee','X','Z','R','long','duration'):
    assert parts[0][key]+parts[1][key]==bands[-1][key]
    assert parts[2][key]+parts[3][key]==parts[1][key]
    assert parts[4][key]+parts[5][key]==parts[3][key]
save('bands.csv',bands)
save('parts.csv',parts)
save('exceptions.csv',worst)
fee=P=R=0
first={}
for r in allrows:
    m=r['area']
    if m<N:continue
    fee+=r['fee'];P+=r['P'];R+=r['returns']
    for name,ok in [('span',r['span']**2<=4*N),('traffic',64*P**2<=9*N**3),('fee',2*fee<=3*N**2),('returns',256*R**2<=N**3)]:
        if not ok and name not in first:first[name]=(m,fee,P,R)
for r in bands:print(r['group'],r['long'],r['span_ratio'],r['traffic_ratio'],r['fee_ratio'],r['X_per_R'],r['Z_per_R'],r['return_ratio'])
print('First failures of monotone tests in final band',first)
print('Primary passes',sum(all(r[k] for k in ('span_ok','traffic_ok','fee_ok')) for r in bands),'of',len(bands))
print('Secondary passes',sum(all(r[k] for k in ('gate_ok','east_ok','out_ok','returns_ok')) for r in bands[4:]),'of',len(bands)-4)
print('New long gaps',len(later),'all',len(allrows))
print('First, last new long gap',later[0],later[-1])
print('Cumulative fee at M',sum(r['fee'] for r in allrows),END)
print('Final',anchors[-1])
print('Final band',bands[-1])
print('Secondary suffix',parts[-1])
