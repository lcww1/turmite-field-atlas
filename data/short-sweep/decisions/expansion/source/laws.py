"""Combine the angular integrations into the exact limiting laws."""
from analysis import *
from fractions import Fraction as F
import itertools

def law(sectors):
    mass=defaultdict(F);diff=defaultdict(F)
    for r in sectors:
        assert int(r['min_rank'])==int(r['max_rank'])==4
        def ratio(p):
            def t(k):return F(sum(int(r[k+'_'+d])*int(r[p+d]) for d in 'xy'),int(r[k+'_divisor']))
            return t('earlier')/t('later')
        a,b=sorted([ratio('a'),ratio('b')])
        assert 0<a<=b<=1 and a<1
        freq=F(r['frequency'])
        if a==b:mass[a]+=freq
        else:
            diff[a]+=freq/(b-a)
            diff[b]-=freq/(b-a)
    parts=[(a,a,m) for a,m in sorted(mass.items())]
    d=F(0);k=None
    for a,v in sorted(diff.items()):
        if not v:continue
        if d:
            assert d>0
            parts.append((k,a,d*(a-k)))
        k=a;d+=v
    assert not d
    mass=sum((m for a,b,m in parts),F(0))
    assert mass<1
    parts.append((F(1),F(1),1-mass))
    return tuple(parts)

def fraction(parts,c):
    total=F(0)
    for a,b,w in parts:
        if a==b:
            assert c!=a
            if a<c:total+=w
        else:total+=max(F(0),min(F(1),(c-a)/(b-a)))*w
    return total

def main():
    assert __debug__
    entries=rows('output/waves.csv');groups=defaultdict(list)
    for r in rows('output/sectors.csv'):groups[r['word']].append(r)
    assert len({r['word'] for r in entries})==42
    checks=defaultdict(list);data={};dist={}
    for e in entries:
        w=e['word'];p=law(groups[w])
        for c in (F(19,20),F(9,10),F(4,5),F(3,4),F(3,5)):
            field='lag_over_'+str(1-c*c).replace('/','_')
            assert fraction(p,c)==F(e[field])
        assert 1-p[-1][2]==F(e['positive_mass'])
        key=e['discovery'],e['positive_mass']
        checks[key].append(w)
        assert data.setdefault(key,p)==p
        dist[w]=key
    dedup=[];summaries=[]
    for k in sorted(checks,key=lambda a:tuple(map(F,a))):
        d,m=k
        words=checks[k];entries=data[k]
        for a,b,f in entries:
            dedup.append(dict(discovery=d,positive_mass=m,schedules=len(words),u_lo=a,u_hi=b,weight=f))
        summaries.append(dict(discovery=d,positive_mass=m,schedules=len(words),
            lag_over_19_100=fraction(entries,F(9,10)),lag_over_16_25=fraction(entries,F(3,5)),
            weight_at_three_quarters=sum((w for a,b,w in entries if a==b==F(1,2)),F(0))))
    save('output/laws.csv',dedup)
    save('output/summary.csv',summaries)
    for r in summaries:print(*r.values())
    print('Joint outcomes by prefix')
    core=[(r['prepared_prefix'],dist[r['word']]) for r in rows('output/bounds.csv')]
    extra=[(r['prepared_prefix'],dist[r['source']]) for r in rows('output/forks.csv')]
    catalog=[]
    for group,pairs in [('blank_sources',core),('including_switched',core+extra)]:
        root='LLRLRRLLL'
        assert all(x.startswith(root) for x,_ in pairs)
        assert all(not any(pref(x[:j],len(x))==x for j in range(1,7)) for x,_ in pairs)
        def leaves(x):
            if any(y.startswith(x) and y!=x for y,_ in pairs):
                q=list(leaves(x+'L'))+list(leaves(x+'R'))
                if len(q)==2 and q[0][1]==q[1][1]:
                    yield x,q[0][1]
                else:yield from q
            else:yield x,sorted({k for y,k in pairs if x.startswith(y)},key=lambda a:tuple(map(F,a)))
        total=defaultdict(F)
        for x,seq in leaves(root):
            fraction24=F(1,2**(len(x)-len(root)))
            rates={r for r,m in seq};total[len(rates),len(seq)]+=fraction24
            catalog.append(dict(group=group,prefix=x,rates=len(rates),joint=len(seq),conditional_fraction=fraction24,
                pairs=' '.join(a+'@'+b for a,b in seq)))
        assert sum(total.values())==1
        print(group,dict(total))
        panel=Counter()
        for r in rows('output/panel.csv' if pairs is core else 'output/supplement.csv'):
            w=r['word'];P={k for x,k in pairs if pref(w,len(x))==x}
            assert set(x for x,y in P)==set(r.get('rates',r.get('combined_rates')).split())
            panel[len(set(x for x,y in P)),len(P)]+=1
        print(group,'panel',panel)
    save('output/prefixes.csv',catalog)

if __name__=='__main__':main()
