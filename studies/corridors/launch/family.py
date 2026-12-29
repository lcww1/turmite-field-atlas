"""Compute the cyclic factors for each finite itinerary and the full passage."""
from collections import defaultdict
from itertools import product
from audit import F,W,turns
D = [(1,0),(0,1),(-1,0),(0,-1)]
entry = F+'3551000246'+'522542225422352666306331054203331443142'
A, B = 'RRLLRLRRRL', 'RLRRRLL'
def walk(s,x=0,y=0):
    out = []
    h = 0
    for b in turns(s):
        out.append((x,y,b))
        h = (h+(-1 if b=='L' else 1))%4
        x,y = x+D[h][0],y+D[h][1]
    return out,(x,y,h)

def reduce_words(words):
    return sorted(a for a in words if not any(a!=b and a in b for b in words))

def constraints(path):
    sites = defaultdict(str)
    for x,y,b in path:
        sites[x,y]+=b
    return reduce_words(set(sites.values()))

def contains(rule,factor):
    return factor in (rule*((len(factor)-1)//len(rule)+2))

def test():
    path,end = walk(W)
    assert end==(1,1,0)
    assert all(turns(W)[k:]+turns(W)[:k]!=turns(W) for k in range(1,42))
    lead,pose = walk(entry,-2,2)
    assert pose==(0,0,0)
    assert len({(x,y) for x,y,b in lead})==30
    lanes = defaultdict(list)
    for j,(x,y,b) in enumerate(path):
        i = max(x,y-5)
        lanes[y-x].append((j-42*i,b))
    for k in range(9):
        events = sorted(lanes[k])
        f = ''.join(b for j,b in events)
        ok = [i for i in range(7) if ('LRRRLLR'*3).startswith(f,i)]
        assert A.startswith(f)
        print(k,f,ok,[j for j,b in events])
    assert max((j for L in lanes.values() for j,b in L))==113
    for n in (1,2,3,4):
        g = walk(W*n)[0]
        print(n,constraints(g),constraints(lead+g))
        if n>=3:
            assert constraints(g)==[A] and constraints(lead+g)==sorted([A,B])
    assert not contains('LRRRRRRLLLLLRRLR','LLRLR')
    print('length   named   primitive cycles   direct cycles   named with LR prefix')
    for l in range(1,17):
        names = cycles = direct = prefix = 0
        for letters in product('LR',repeat=l):
            w = ''.join(letters)
            if not contains(w,A):
                continue
            names+=1
            prefix+=w.startswith('LR')
            if any(w>=w[j:]+w[:j] for j in range(1,l)):
                continue
            cycles+=1
            direct+=contains(w,B)
        if names:
            print(l,names,cycles,direct,prefix)
if __name__=='__main__':
    test()
