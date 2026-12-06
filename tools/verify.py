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

def check_paired_row(row, a, b):
    keys=('period_move','u','v','incoming_registered','read','write','turn','physical_x','physical_y','incoming_physical')
    for p,expected in ((1888,a),(6244,b)):
        require(all(row[f'{k}_{p}']==str(v) for k,v in zip(keys,expected)), 'registered and physical trace')
    equal = [a[1:3]==b[1:3]] + [a[i]==b[i] for i in range(3,7)]
    flags = ('position_equal','heading_equal','read_equal','write_equal','turn_equal')
    require([int(v) for v in equal] == [int(row[k]) for k in flags], 'comparison flags')


def verify_forward(paths):
    a,b = paths[1888],paths[6244]
    ledger = rows(HIGH/'forward-from-c.csv')
    require([int(row['moves_from_C']) for row in ledger]==list(range(42)), 'forward window')
    for offset,row in enumerate(ledger):
        check_paired_row(row,a[offset],b[offset])
    def first_difference(start,stop):
        return next(i for i,(x,y) in enumerate(zip(a,b)) if x[start:stop]!=y[start:stop])
    require([first_difference(lo,hi) for lo,hi in ((4,5),(5,6),(6,7),(1,3),(3,4))]
            == [30,30,34,35,35], 'first different read, write, turn, cell and heading')
    for path in (a,b):
        require(path[30][1:4] == path[34][1:4] == (-1,3,0), 'return to P facing up')
        require(all(row[6]=='L' for row in path[30:34]), 'four left turns')
        require(all(row[1:3]!=(-1,3) for row in path[31:34]), 'no intervening visit to P')
        require(path[30][5]==path[34][4], 'earlier write becomes the later read')
    require(a[38][1:3]==b[38][1:3] and a[38][3]!=b[38][3], 'reunion at +38')
    require(a[39][1:4]==b[39][1:4] and a[40][6]!=b[40][6], 'second fork')


def verify_p_ledger(forward, certificates):
    ledger = rows(HIGH/'p-history.csv')
    expected = []
    for period, path in sorted(forward.items()):
        target = path[30]
        last_phase = target[0]
        x,y = target[7:9]
        packet = rows(HIGH/f'period-{period}.csv')
        phase_c = path[0][0]
        word = certificates[period]['rule']
        entrance = int(certificates[period]['certified_from'])
        for r in packet[:last_phase+1]:
            if (int(r['x']),int(r['y'])) != (x,y):
                continue
            phase,heading,symbol = (int(r[k]) for k in ('phase','incoming_heading','read'))
            write = '' if phase==last_phase else str((symbol+1)%len(word))
            expected.append([str(v) for v in (period,entrance+phase,phase,phase-phase_c,x,y,heading,symbol,write)])
    keys = ('period','absolute_move','period_move','offset_from_C','x','y','incoming_heading','read','write')
    require([[r[k] for k in keys] for r in ledger]==expected, 'P visits against certified period prefixes')
    require([(r['offset_from_C'],r['read'],r['write']) for r in ledger]
            == [('30','0',''),('-110','0','1'),('30','1','')], 'P symbols and 140-move return')


def verify_road_to_p(forward, certificates):
    ledger = rows(HIGH/'road-to-p.csv')
    offsets = [int(r['offset_from_C']) for r in ledger]
    require(offsets == list(range(-123,-109)), 'road to P window')
    paths = {}
    for p,path in forward.items():
        phase,_,_,heading,_,_,_,cx,cy,physical = path[0]
        rotation = (heading-physical)%4
        word = certificates[p]['rule']
        packet = rows(HIGH/f'period-{p}.csv')
        poses = []
        for t in offsets:
            n = phase+t
            x,y,h,s = (int(packet[n][k]) for k in ('x','y','incoming_heading','read'))
            u,v = x-cx,y-cy
            for _ in range(rotation):
                u,v = v,-u
            poses.append((n,u,v,(h+rotation)%4,s,(s+1)%len(word),word[s],x,y,h))
        paths[p] = poses
    matches = []
    for t,r,a,b in zip(offsets,ledger,paths[1888],paths[6244]):
        check_paired_row(r,a,b)
        if a[1:4]==b[1:4]:
            matches.append(t)
    require(matches==list(range(-121,-116)), 'last common pose run before C-110')
    for path in paths.values():
        require(all(path[t-offsets[0]][6]=='L' for t in range(-121,-117)), 'shared left-turn square')
        require(path[2][5]==path[6][4], 'write on entry becomes read at fork')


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
    forward={}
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
            c_phase=k-2
            for n in range(visits[1],c_phase+42):
                x,y,h,s=poses[n]
                group.append((n,*projected(x-cx,y-cy),DIR.index(projected(*DIR[h])),s,(s+1)%len(word),word[s],x,y,h))
            pivot=c_phase-visits[1]
            runs[p]=group[:pivot+1]
            forward[p]=group[pivot:]
    a,b=runs[1888],runs[6244]
    require(total==9404 and len(histories)==23,'archived records')
    require(shared_tail(a,b,lambda r:r[1:3])==35,'34 shared edges')
    require(shared_tail(a,b,lambda r:r[1:4])==34,'incoming heading boundary')
    require(shared_tail(a,b,lambda r:r[4:6])==33,'read/write boundary including C')
    ledger=rows(HIGH/'shared-final-34.csv')
    require([int(r['moves_to_C']) for r in ledger]==list(range(38,-1,-1)),'comparison window')
    for row in ledger:
        t=int(row['moves_to_C'])
        check_paired_row(row,a[-1-t],b[-1-t])
    verify_forward(forward)
    certificates = {int(row['least_period']):row for row in rows(HIGH/'certified-rules.csv')}
    verify_p_ledger(forward,certificates)
    verify_road_to_p(forward,certificates)
    print('Verified 65,535 survey records, 9,404 physical departures, 23 C visits and the comparisons at C and P.')

if __name__=='__main__':main()

