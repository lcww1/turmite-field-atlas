"""Test the three square constructions with an independent rectangular-grid walker."""
import csv
import collections
from pathlib import Path
import sys

if not __debug__:
    sys.exit("Run with assertions enabled")
RULE = 'LRRRLRRRRRRRRRR'

def lift(v, a):
    if v < 0: return [v-2*a]
    if v >= 4: return [v+2*a]
    return range(v-2*a, v+2*a+1, 4)

def reduce(v, a):
    if v < -2*a: return v+2*a, None
    if v > 3+2*a: return v-2*a, None
    k,z = divmod(v+2*a,4)
    return z,k

def stress(data, a, b, num, rule=RULE):
    second=rule.startswith("LLL")
    length,sites=(16316,2052) if second else (16196,2056)
    support = {}
    for row in csv.reader((data/'support.csv').open()):
        x,y,h = map(int,row)
        support[x,y] = h
    trace = collections.defaultdict(list)
    rows=list(csv.DictReader((data/'trace.csv').open()))
    x0,y0,h0=(int(rows[0][k]) for k in ('x','y','h'))
    def entrance(a,b):
        return x0+(-2 if x0<0 else 2)*a,y0+(-2 if y0<0 else 2)*b,h0
    for row in rows[:-1]:
        trace[row['region']].append(tuple(int(row[c]) for c in 'x y h raw fresh'.split()))
    board = {(X,Y):v for (x,y),v in support.items() if v for X in lift(x,a) for Y in lift(y,b)}
    total = len(board)
    x,y,h = entrance(a,b)
    i = 0
    for j in range(num):
        pos = collections.Counter()
        assert (x,y,h) == entrance(a,b)
        assert all(board.get((X,Y),0) == v
                   for (u,vv),v in support.items() for X in lift(u,a) for Y in lift(vv,b))
        for k in range(length+128*(a+b)):
            X,copyx = reduce(x,a)
            Y,copyy = reduce(y,b)
            signature = ('corner',0)
            if copyx is not None:
                assert copyy is None
                signature = ('north' if Y>0 else 'south',copyx)
            if copyy is not None:
                signature = ('east' if X>0 else 'west',copyy)
            q = board.get((x,y),0)
            assert trace[signature[0]][pos[signature]] == (X,Y,h,q,int(q==0 and k!=0))
            pos[signature] += 1
            board[x,y] = q+1
            h = (h + {'L':-1,'R':1}[rule[q%len(rule)]]) % 4
            x += (h==1)-(h==3)
            y += (h==0)-(h==2)
            i += 1
        assert len(board)-total == sites+16*(a+b)
        assert len(pos) == 5+2*(a+b)
        assert all(v==len(trace[s]) for (s,_),v in pos.items())
        total = len(board)
        a+=1
        b+=1
        assert board.get((x,y),0)==0 and (x,y,h)==entrance(a,b)
    return i,total

if __name__ == '__main__':
    folder = Path(sys.argv[1])
    print("rule,a,b,blocks,checked_moves,nonzero_raw_final")
    main={"14":"LLLRLLLLLLLLLR","15-K11":"LLLRLLLLLLLLLLR","15":RULE}[sys.argv[2] if len(sys.argv)>2 else "15"]
    for a,b in ((0,0),(1,0),(0,1),(1,1),(3,7),(8,3),(22,17)):
        for rule in (main,main[:9 if main.startswith("LLL") else 11]):
            print(rule,a,b,5,*stress(folder,a,b,5,rule),sep=",")
