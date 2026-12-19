"""Exact reachability in the three-cell exterior relaxation. Ignore all cells
beyond U=(0,-5), B=(1,-5), V=(1,-4) except prescribed boundary contacts."""
from functools import lru_cache
from pathlib import Path
import sys,csv
from collections import Counter
atlas=Path(sys.argv[1])/'data/family-24'
sys.path.insert(0,str(atlas/'period-732'))
import returns
import boundary
plans=returns.programs()

# 0,1,2 = U B V. Incoming orientation internal S E N or external N W S.
# U comes from G, B from U, V from B on the internal orientation.
# The external orientation at V comes from the protected H exit.
# An incoming K or any unrelated port is unrestricted outside.
def translate(trips):
    z=''
    for inlet,_,o in trips:
        into={(0,-5,2):'u',(1,-4,2):'v'}.get(o,'.')
        if inlet in 'FG':z+=inlet
        elif not z.endswith('.'):z+='.'
        if into!='.':z+=into
        elif not z.endswith('.'):z+='.'
    return z+'.'

def engine(n):
    cap=6*n-3
    @lru_cache(None)
    def visit(s,j,internal):
        rank=s[j]
        nexts=s[:j]+(min(rank+1,cap),)+s[j+1:]
        out=set()
        for right in ([False,True] if rank==cap else [rank%n==n-2]):
            if internal!=right:
                if j==2:out.add(('G',nexts))
                else:out.update(visit(nexts,j+1,True))
            elif j==0:out.add(('F',nexts))
            else:out.add(('.',nexts))
        return frozenset(out)
    # Outside may drive U from below or B from the east in any order.
    @lru_cache(None)
    def follow(s,inp,want):
        if inp!='.':
            out=set()
            for label,u in visit(s,0 if inp=='u' else 2,inp=='u'):
                if label==want:out.add(u)
                elif label=='.':out.update(follow(u,'.',want))
            return frozenset(out)
        out=set()
        if want=='.':out.add(s)
        for i in [0,1]:
            for label,u in visit(s,i,False):
                if label==want:out.add(u)
                if label=='.' and u!=s:out.update(follow(u,'.',want))
        return frozenset(out)
    def test(prog,start=(0,0,0)):
        state={start}
        assert prog[0]=='.'
        z=0
        for i,c in enumerate(prog):
            if c in 'uv':continue
            inp=prog[i-1] if i and prog[i-1] in 'uv' else '.'
            if inp=='.' and c=='.':continue
            state={y for x in state for y in follow(x,inp,c)}
            if not state:return i,0
            z+=1
        return -1,len(state)
    return test

def programme(n,d,fg):
    _,tracks=returns.schedule(n,d,fg,plans)
    return translate(tracks)
if __name__=='__main__':
    for n in [9,10]:
        test=engine(n)
        for code in ['00','01','10','11']:
            p=programme(n,(2,2,4),code)
            print(n,code,p,test(p),flush=True)
