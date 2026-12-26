"""Independently decompose visit costs by the last entrance.
The paid edge opposite the cut leads into the enlarged cycle. All
other paths to the target are priced with only that edge forbidden.
"""
from barrier45 import *
import price45
def analyze(choices,paired):
    rows=[]
    for r in paired:
        (q,d,_,old,new,f,_),g=choices[r['opening']]
        cost=price45.tolls(f,old,r['cut'])
        c=r['visits_control'];a=r['visits_actual']
        check(a==min(cost['via'],cost['bypass']))
        gate=cost['gate']
        check(step(f,opposite(gate)) in new)
        side='cut'if cost['via']<cost['bypass']else 'other'if cost['via']>cost['bypass']else 'tie'
        reduced=min(cost['approach']+1,cost['bypass'])
        check(reduced<=c)
        rows.append(dict(opening=r['opening'],home=r['home'],control=c,actual=a,change=a-c,**cost,
            cheapest=side,one_at_cut=reduced,increment=a-reduced))
    print('Entrance prices',Counter((q['change']>0,q['cheapest'])for q in rows),
          'would increase at unit cut price',sum(q['one_at_cut']>q['control']for q in rows))
    return rows
def examples(boards,paired,rows):
    index={r['opening']:r for r in paired}
    take=[rows[0],min(rows,key=lambda r:r['change']),max(rows,key=lambda r:r['change'])]
    for kind in ('cut','other','tie'):
        more=[q for q in rows if q['change']>0 and q['cheapest']==kind]
        if more:take.append(max(more,key=lambda r:r['change']))
    lower=[q for q in rows if index[q['opening']]['turns_change']<0]
    if lower:take.append(min(lower,key=lambda r:index[r['opening']]['turns_change']))
    data=bytearray();result=[]
    for u,c in sorted({r['opening']:r for r in take}.items()):
        t=c['home'];start=boards[t]
        data+=struct.pack('<QQ20064s',t,u,start)
        r=price45.run(t,u,start);s=index[u]
        for k in ('opening','home','pose','cut','original','closing','turns_control','turns_actual','visits_control','visits_actual'):
            check(r[k]==s[k])
        for k in ('gate','approach','price','via','bypass'):check(r[k]==c[k])
        result.append(r)
    stem=P/'examples/price45'
    if '--write'in sys.argv:
        stem.with_suffix('.gz').write_bytes(gzip.compress(data,mtime=0))
        with stem.with_suffix('.csv').open('w',newline='')as f:
            w=csv.DictWriter(f,list(result[0]),lineterminator='\n');w.writeheader();w.writerows(result)
    check(decompress(stem.with_suffix('.gz').read_bytes())==data)
    check(parse(stem.with_suffix('.csv'))==[{k:str(v)for k,v in r.items()}for r in result])
    print(len(result),'compact replays')
def main(choices,boards):
    paired=[{k:int(v)if k not in ('pose','cut','status')else v for k,v in r.items()}for r in parse(out/'paired45.csv')]
    for r in paired:
        actual=choices[r['opening']][0][0]
        for k in ('pose','cut'):
            check(str(actual[k])==r[k]);r[k]=actual[k]
    rows=analyze(choices,paired)
    save('entrances',list(rows[0]),rows)
    examples(boards,paired,rows)
if __name__=='__main__' and '--preview'in sys.argv:
    frames=[record for p in sorted(Path('work/span').glob('[0-9]*'))for record in iter_unpack('<QQ20064s',p.read_bytes())]
    status,rows,choices=compare(observations(frames)[1]);describe(status,rows)
    result=analyze(choices,rows)
    print(max(result,key=lambda x:x['change']))
    boards={u:d for u,k,d in frames}
    for r in rows[:3]:print(price45.run(r['home'],r['opening'],boards[r['home']]))
