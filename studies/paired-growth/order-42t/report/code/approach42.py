"""Conditional drive, using the actual final ledger. Rows are imposed, never forecast."""
import sys,struct
from pathlib import Path
from itertools import product
sys.path.insert(0,'report/examples')
from approach41 import need, passage, drive, WATCH
from walk21 import records,board,digitfield
start=41720000000000
prefix='work/run/walk'if '--live'in sys.argv else 'report/raw/walk'
raw={v['t']:v for v in records(prefix)if v['kind']=='C'}
current=start if '--live'in sys.argv else 42000000000000
def run():
    d=digitfield(board(raw[current]))
    best,_,_,_=drive(d,tuple(range(0,20,2)),3)
    need(best==[((4,4,4),(48,7,1)),((10,10,10),(48,9,1))])
    cases=[(4,['95','06','183915'],7),(10,['90','018052','17092391310002'],9),
        (6,['88','99','00','1830318902'],9),
        (12,['57','68','79','80','910992','031610'],13)]
    for y,words,last in cases:
        f=d.copy()
        for i,s in enumerate(words):
            p,log=passage(f,y)
            need(''.join(str(a[-1])for a in log)==s)
            if i+1<len(words):need(p[0]==44 and p[2]==3)
            else:need(p==(48,last,1))
        print('Row',y,'reads',*words,'ends',p)
    if '--live' not in sys.argv:
        a,b=board(raw[start]),board(raw[current])
        need(all(a.get((x,y),0)==b.get((x,y),0) for x in range(45,49)for y in range(-76,76)))
    print('Unique shortest words at',current,best)
if __name__=='__main__':run()
