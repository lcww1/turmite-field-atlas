"""Run inside a copy of the result directory, Python 3.10+, no dependencies.
The old census (earlier and shells) is taken from the previously released study."""
import csv, gzip, itertools, collections, os, sys
from pathlib import Path
from fractions import Fraction
if not __debug__:
    raise RuntimeError("Keep assertions enabled")
pr = Path(sys.argv[1]) / 'output'
dest = Path(sys.argv[2]) if len(sys.argv)>2 else Path('work')
dest.mkdir(exist_ok=True,parents=True)
data = Path('data')
older,cutoff,stop=129999622123,180000000000,250000000000
def table(fp):
    with (gzip.open if fp.suffix=='.gz' else open)(fp,'rt') as f:
        for row in csv.DictReader(f):
            yield {k:int(v) for k,v in row.items()}
def store(name,rows):
    if not rows:return
    with (dest/name).open('w',newline='') as f:
        z=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n')
        z.writeheader()
        z.writerows(rows)
def scan(name):
    with gzip.open(name,'rt') as f:
        assert next(f).strip()=='area,opening,closing,returns,sites,sites32,O,quota0,retreat64'
        for s in f:
            yield tuple(map(int,s.split(',')))
stats={}
maxima={}
escapes=[]
def condition(group,label,m,num,den):
    assert den>0
    d=stats.setdefault(group,collections.Counter())
    d[label]+=int(num>den)
    old=maxima.get((group,label))
    if old is None or num*old[1]>den*old[0]:maxima[group,label]=(num,den,m)
    if num>den:escapes.append(dict(sample=group,test=label,area=m,left=num,right=den))
focus=[]
details=iter(table(data/'audit.csv'))
diags={}
totals=collections.defaultdict(collections.Counter)
def inspect(group,m,a,b,r,s,l,o,q,d):
    z=totals[group]
    z['complete']+=1
    z['with_returns']+=r>0
    z['with_overflow']+=o>0
    z['outward_units']+=o
    assert m>=s>=l>=0 and s<=b-a and r>=0
    if o:
        assert r and s and l and (d<0)==(64*o>l) and (d==0)==(q>=64)
        condition(group,'light square',m,o*o,40*l)
        condition(group,'all square',m,o*o,40*s)
        condition(group,'linear',m,64*o,s)
        condition(group,'light linear',m,64*o,l)
        condition(group,'radial at retreat 12',m,d if d>=0 else 10**9,12)
        z['needing_retreat']+=d>0
        if d!=0 or o*o>40*l or 64*o>l:
            focus.append(dict(sample=group,area=m,opening=a,closing=b,returns=r,sites=s,sites32=l,O=o,quota0=q,retreat64=d))
    else:
        assert d==q==0
    if b-a<=m:return
    t=next(details)
    diags[m]=t
    assert tuple(t.values())[:9]==(m,a,b,r,s,l,o,q,d)
    z['n>m']+=1
    z['n>2m+1']+=b-a>2*m+1
    u=m-s
    assert u>0
    U,Q,B,E,J,T,Z,A,I,D,H,absT,negZ=[t[k] for k in 'U Q B E J T Z A I D rho T_abs Z_neg'.split()]
    assert r%2==0 and B==r//2-t['gate_south']//2
    assert U==Q+t['orphans']==r//2-t['empty']+t['extra']
    assert A==2*t['east0']+t['vertical']
    assert 2*(I-o)==A+H-t['rho_end']-T-2*Z and E==I+D and 0<=D<=o
    assert abs(T)<=absT and -Z<=negZ and 8*J+t['gate_sites']<=s
    assert t['gate_width']<=max(Q,B) and t['other_width']<=E+2*J
    assert t['C']==t['gate_width']+t['other_width']
    assert 2*(B+E)<=r+A+H+4*o+absT+2*negZ
    z['negative_T']+=T<0
    z['negative_Z']+=Z<0
    stats.setdefault(group,collections.Counter())['terminal sign']+=T+2*Z<0
    if T+2*Z<0:escapes.append(dict(sample=group,test='terminal sign',area=m,left=-T-2*Z,right=0))
    condition(group,'touched',m,s,4*u)
    condition(group,'long linear',m,64*o,s)
    condition(group,'central',m,4*(A+H+r),7*u)
    condition(group,'reflected contact',m,U,B)
    condition(group,'contact less orphans',m,Q,B)
    condition(group,'actual gate and overflow',m,B+E,u)
    condition(group,'conservative',m,r+A+H+4*o+absT+2*negZ,2*u)
    condition(group,'aggregate bound',m,max(B,U)+E+2*J,2*u)
    condition(group,'C',m,t['C'],2*u)
    condition(group,'central and clipped outward',m,t['east0']+t['vertical']+2*o,m)
    condition(group,'terminal upper certificate',m,t['east0']+t['vertical']+2*D+absT+2*negZ,m)

last=older
area=6679851
for group,stream in [('old',itertools.chain(scan(pr/'earlier.csv.gz'),scan(pr/'shells.csv.gz'))),
                     ('new',scan(data/'fresh.csv.gz'))]:
    for items in stream:
        m,a,b,*_=items
        assert area+1==m and last+1==a and a<=b<=stop
        assert (group=='old')==(b<=cutoff)
        if m==8077184:assert a<=cutoff<b
        inspect(group,*items)
        last=b;area=m
    print(group,dict(totals[group]),'through',area,last)
assert totals['old']['complete']==1397332 and totals['old']['n>m']==1257
assert next(details,None) is None
print('Next gap',area+1,'opens',last+1,'observed old departures',stop-last-1)
assert last<stop
state=(data/'audit-state.txt').read_text().splitlines()
assert list(map(int,state[0].split()[1:4]))==[area+1,last+1,stop]
assert state[1].split()[:3]==['state',str(stop),str(area+1)]
assert list(map(int,state[2].split()[1::2]))==[area-6679851,len(diags)]
print('longest gap',max((t['closing']-t['opening'],m) for m,t in diags.items()))
print('Smallest T + 2Z by interval')
for g in ('old','new'):
    print(g, min((t['T']+2*t['Z'],m) for m,t in diags.items() if (t['closing']<=cutoff)==(g=='old')))
store('exceptions.csv',focus)

# Nonempty threshold bins determine the Hall constraints. Quantify the
# limiting request at the last unsuccessful and first successful retreat.
expected={t['area']:t for t in focus if t['sample']=='new'}
bottlenecks=[]
for m,it in itertools.groupby(table(data/'profiles.csv.gz'),lambda t:t['area']):
    t=expected.pop(m)
    rows=list(it)
    stock=claims=0
    pool=[0]*(rows[0]['radius']+1)
    prev=len(pool)
    for r in rows:
        assert 0<=r['radius']<prev
        prev=r['radius']
        stock+=r['light'];claims+=r['clips']
        assert claims==r['requests_above'] and stock==r['pool_above']
        pool[prev]=r['light']
    assert stock==t['sites32'] and claims==t['O']
    for i in range(len(pool)-2,-1,-1):pool[i]+=pool[i+1]
    def strictest(d):
        return min((Fraction(pool[max(0,r['radius']-d)],r['requests_above']),r['radius'],r['requests_above'],pool[max(0,r['radius']-d)]) for r in rows if r['clips'])
    d=t['retreat64']
    assert strictest(0)[0]//1==t['quota0']
    if d>0:assert strictest(d-1)[0]<64<=strictest(d)[0]
    if d<0:assert stock<64*claims
    for borrow in sorted({0,max(d-1,0),max(0,d),12}):
        v,j,n,k=strictest(borrow)
        bottlenecks.append(dict(area=m,retreat=borrow,quota=v//1,radius=j,requests=n,sites=k,slack=k-64*n))
assert not expected
store('radial.csv',bottlenecks)

catch=set()
raw_total=0
cumulative=0
charged_time=0
last_m=0
width_charge=east_charge=return_charge=surplus_charge=0
fee_details=[]
bands=collections.defaultdict(collections.Counter)
milestones=[]
thresholds=[4,16,34,64,94,100,127,1000,10000,100000,1000000,4254537,6679851,8077183,area]
def record(i):
    milestones.append(dict(M=i,long_count=raw_total,long_time=charged_time,fee_sum=cumulative,allowance=2*i*i,width_part=width_charge,east_part=east_charge,return_part=return_charge,surplus_part=surplus_charge,ratio=f'{cumulative/(i*i):.12f}',fraction=f'{cumulative/(2*i*i):.12f}'))
for v in table(data/'raw.csv'):
    m,a,b,r,w,x,y,u,z,R,c,i,j=v.values()
    assert b-a>m and 0<w<=m and c==x+y+u and c<=b-a
    assert R==2*x+y+i-j+2*u+abs(z)
    twice=2*x+y+abs(z)+2*u
    assert twice%2==0 and twice<=2*c
    assert b-a<=w*(2*m+twice)
    while thresholds and thresholds[0]<m:
        record(thresholds.pop(0))
    assert m>last_m
    last_m=m
    H=twice//2
    fee=w*(4*w+twice)
    assert b-a<=fee
    cumulative+=fee
    band=bands[1<<(m.bit_length()-1)]
    for key,size in [('long',1),('duration',b-a),('width',4*w*w),('east',2*w*x),('row',w*(y+abs(z))),('outward',2*w*u),('charge',fee)]:
        band[key]+=size
    width_charge+=4*w*w
    east_charge+=2*w*x
    return_charge+=w*(y+abs(z))
    surplus_charge+=2*w*u
    assert cumulative==width_charge+east_charge+return_charge+surplus_charge
    charged_time+=b-a
    # gap m closes immediately before the (m+1)th discovery departure.
    # Therefore b is clock(m) in the cumulative theorem.
    assert 2*b<=m*m+3*m+2*cumulative
    if cumulative<=2*m*m:assert b<=4*m*m
    if w*w<=2*m and H<=m:assert (b-a)**2<=32*m**3
    fee_details.append(dict(area=m,closing=b,span=w,H=H,wH=w*H,fee=fee,running_fee=cumulative,denominator=m*m))
    condition('all long gaps','w squared versus 2m',m,w*w,2*m)
    condition('all long gaps','n squared versus 32m cubed',m,(b-a)**2,32*m**3)
    condition('all long gaps','running charge vs 2M squared',m,cumulative,2*m*m)
    if m>=100000:condition('long M at least 100000','running charge vs 2M squared',m,cumulative,2*m*m)
    if m>=1000000:condition('long M at least 1000000','running charge vs 2M squared',m,cumulative,2*m*m)
    if m>=6679852:condition('long M at least 6679852','running charge vs 2M squared',m,cumulative,2*m*m)
    if m>=8077184:condition('long M at least 8077184','running charge vs 2M squared',m,cumulative,2*m*m)
    raw_total+=1
    subgroup='first 100M' if b<=100000000 else 'later than 100M'
    for group in ['whole blank',subgroup]:
        condition(group,'X+V+Y',m,c,m)
        condition(group,'sharpened',m,twice,2*m)
        condition(group,'weighted',m,w*twice,2*m*m)
        condition(group,'span estimate',m,w*(2*m+twice),4*m*m)
        condition(group,'duration',m,b-a,4*m*m)
    if a>older:
        assert m not in catch
        t=diags[m]
        catch.add(m)
        assert (a,b,r,x,y,i,j)==tuple(t[k] for k in ['opening','closing','returns','east0','vertical','rho','rho_end'])
        assert u<=2*t['D']+t['T_abs']+2*t['Z_neg']
        assert 4*u<=8*t['O']+9*t['sites']
        assert z==2*r-y
    if m in [64,94]:print('Physical witness',v,'sharpened charge',twice//2)
assert catch==set(diags)
while thresholds:record(thresholds.pop(0))
print('Final complete area, fee sum, fee/M², fee/(2M²)',area,cumulative,cumulative/(area*area),cumulative/(2*area*area))
store('milestones.csv',milestones)
dyadic=[]
for k in range(area.bit_length()):
    low=1<<k
    high=min(area,2*low-1)
    band=bands[low]
    d=dict(lower=low,upper=high,complete=int(high==2*low-1))
    for q in ('long','duration','width','east','row','outward','charge'):
        d[q]=band[q]
    assert d['charge']==sum(d[q] for q in ('width','east','row','outward'))
    d['charge_over_lower_squared']=f"{d['charge']/(low*low):.12f}"
    if low>=128 and high==2*low-1:
        condition('complete bands from 128','band charge vs 3N squared over 2',low,2*d['charge'],3*low*low)
    dyadic.append(d)
assert sum(d['charge'] for d in dyadic)==cumulative
store('bands.csv',dyadic)
assert next(d['fee_sum'] for d in milestones if d['M']==127)==7442
store('costs.csv',fee_details)
endstate=(data/'raw-state.txt').read_text().splitlines()
assert endstate[1]==state[1] and endstate[0]==(' '.join(state[0].split()[:4]+state[0].split()[5:]))
assert list(map(int,endstate[2].split()[1::2]))==[area,raw_total,stats['whole blank']['X+V+Y']]
print('From blank through 250 billion',area,'complete.',raw_total,'long,',len(catch),'long in audit')
store('failures.csv',escapes)
extrema=[]
for (g,criterion),(num,den,m) in maxima.items():
    extrema.append(dict(sample=g,test=criterion,violations=stats[g][criterion],area=m,numerator=num,denominator=den,ratio=f'{num/den:.9f}'))
store('worst.csv',extrema)
print('Violations', {k:{n:f for n,f in d.items() if f} for k,d in stats.items()})
print('Complete registered and exploratory summary checks passed')

