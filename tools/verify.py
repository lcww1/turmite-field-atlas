"""Check the public atlas tables using only Python's standard library."""
import csv
from itertools import takewhile
from pathlib import Path

DATA=Path(__file__).resolve().parents[1]/'data'
HIGH=DATA/'late-highways'
DIR=((0,1),(1,0),(0,-1),(-1,0))

def rows(path):
    with path.open(newline='') as f:
        return list(csv.DictReader(f))

def require(condition, message):
    if not condition:
        raise ValueError(message)

def shared_tail(a,b,key):
    return len(list(takewhile(lambda z:key(z[0])==key(z[1]),zip(reversed(a),reversed(b)))))

def main():
    survey=rows(DATA/'blank-start-100000.csv')
    require(len({r['rule'] for r in survey})==len(survey)==65535,'survey population')
    v=[r for r in survey if len(r['rule'])==16]
    require(len(v)==32768,'length-16 population')
    plateau=[int(r['visited']) for r in v if r['rule'].startswith('LLRLLR')]
    neighbour=[int(r['visited']) for r in v if r['rule'].startswith('LLRLLL')]
    require(len(plateau)==len(neighbour)==1024 and set(plateau)=={27780},'prefix plateau')
    require((len(set(neighbour)),min(neighbour),max(neighbour))==(861,368,24001),'neighbouring prefix')

    histories=rows(HIGH/'corner-c-visits.csv')
    runs={}
    total=0
    for entry in rows(HIGH/'certified-rules.csv'):
        p=int(entry['least_period']);word=entry['rule']
        packet=rows(HIGH/f'period-{p}.csv')
        require([int(r['phase']) for r in packet]==list(range(p)),'period phases')
        poses=[tuple(int(r[k]) for k in ('x','y','incoming_heading','read')) for r in packet]
        x0,y0,h0,_=poses[0]
        end=(x0+int(entry['dx']),y0+int(entry['dy']),h0)
        for (x,y,h,s),dest in zip(poses,poses[1:]+[end]):
            dh=(h+(1 if word[s]=='R' else -1))%4
            require(dest[:3]==(x+DIR[dh][0],y+DIR[dh][1],dh),'physical step')
        total+=p
        k=max(range(p),key=lambda n:(poses[n][0]-x0)**2+(poses[n][1]-y0)**2)
        ax,ay=poses[k][:2];cx,cy=poses[k+2][:2]
        u=(poses[k+1][0]-ax,poses[k+1][1]-ay)
        v=(poses[k+3][0]-ax,poses[k+3][1]-ay)
        require(u[0]*v[1]-u[1]*v[0]==1,'proper rotation')
        projected=lambda x,y:(x*u[0]+y*u[1],x*v[0]+y*v[1])
        visits=[n for n in range(k+7) if poses[n][:2]==(cx,cy)]
        hist=[r for r in histories if r['rule']==word]
        require(visits==[int(r['period_move']) for r in hist],'visits at C')
        for n,record in zip(visits,hist):
            read=poses[n][3]
            require((read,(read+1)%len(word),word[read])==(int(record['read']),int(record['write']),record['turn']),'C read and write')
        if p in (1888,6244):
            group=[]
            for n in range(visits[1],k-1):
                x,y,h,s=poses[n]
                group.append((n,*projected(x-cx,y-cy),DIR.index(projected(*DIR[h])),s,(s+1)%len(word),word[s],x,y,h))
            runs[p]=group
    a,b=runs[1888],runs[6244]
    require(total==9404 and len(histories)==23,'archived records')
    require(shared_tail(a,b,lambda r:r[1:3])==35,'34 shared edges')
    require(shared_tail(a,b,lambda r:r[1:4])==34,'incoming heading boundary')
    require(shared_tail(a,b,lambda r:r[4:6])==33,'read/write boundary including C')
    ledger=rows(HIGH/'shared-final-34.csv')
    require([int(r['moves_to_C']) for r in ledger]==list(range(38,-1,-1)),'comparison window')
    for row in ledger:
        t=int(row['moves_to_C']);paired=[]
        keys=('period_move','u','v','incoming_registered','read','write','turn','physical_x','physical_y','incoming_physical')
        for p in (1888,6244):
            expected=runs[p][-1-t]
            require(all(row[f'{k}_{p}']==str(v) for k,v in zip(keys,expected)),'paired trace')
            paired.append(expected)
        x,y=paired
        checks=[x[1:3]==y[1:3]]+[x[i]==y[i] for i in range(3,7)]
        require([int(c) for c in checks]==[int(row[k+'_equal']) for k in ('position','heading','read','write','turn')],'comparison flags')
    print('Verified 65,535 survey records, 9,404 physical departures, 23 C visits and the final-34 comparison.')

if __name__=='__main__':main()

