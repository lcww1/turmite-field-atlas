"""Rebuild all derived evidence from the raw runs, independently of the prose."""
from pathlib import Path
import csv
import hashlib
import io
import sys
from contextlib import redirect_stdout
import landing,onset,square,stress,score_crossings,centrecheck,escape,returns,panel
from crossing import DATA,read

if not __debug__:raise SystemExit("Run with assertions enabled")
ROOT=DATA.parent

def hashes(manifest,base):
    for row in manifest.read_text().splitlines():
        digest,name=row.split()
        assert hashlib.sha256((base/name).read_bytes()).hexdigest()==digest,name

def square_case(runs,dest,n):
    spec=square.CASES[n]
    key={15:"square",14:"square14","15-K11":"square15-K11"}[n]
    literal=square.read_cpp(runs/'second'/f'{key}.{spec.clock}',n)
    assert literal==square.blank(n)
    proof=square.Witness(literal,n)
    assert proof.comparisons==spec.comparisons
    proof.write(dest/key)
    print('Blank field',hashlib.sha256(square.file_data(literal)).hexdigest())
    samples=[tuple(map(int,s.split()[:11]))for s in panel.file(runs,spec.word,'samples').read_text().splitlines()]
    checks=0
    for row in samples:
        if row[0]>=spec.clock:
            assert proof.query(row[0])[:11]==row
            checks+=1
    assert checks==(4 if n==15 else 6)
    rows=[proof.query(t) for t in (spec.clock,10**8,10**9,10**10,10**11,10**12,8*10**12)]
    returns.write(dest/(key+'-queries.csv'),'t visited width height x y h west east south north old',rows)
    trials=[]
    for a,b in ((0,0),(1,0),(0,1),(1,1),(3,7),(8,3),(22,17)):
        for w in (spec.word,spec.word[:spec.max_raw+1]):
            trials.append((w,a,b,5,*stress.stress(dest/key,a,b,5,w)))
    returns.write(dest/(key.replace('square','stretch')+'.csv'),'rule a b blocks checked_moves nonzero_raw_final',trials)
    print('Moves in direct stress checks',sum(q[4] for q in trials))
    if n==15:score_crossings.score(runs,dest,proof)

def study(runs,dest):
    dest.mkdir()
    hashes(DATA/'observation-engine.sha256',ROOT/'src')
    matches={q['rule']:q['status']for q in read(DATA/'atlas-coverage.csv')}
    assert matches=={q['literal']:q['prior_status']for q in panel.roster()}
    assert {q['rule']for q in read(DATA/'atlas-roster.csv')}=={w for w,k in matches.items() if k=='excluded'}
    panel.score(runs,dest)
    square_case(runs,dest,14)
    square_case(runs,dest,15)
    square_case(runs,dest,"15-K11")
    onset.score(runs,dest)
    row=centrecheck.check(runs,dest)
    landing.check(runs,dest)
    keys=[(22,10**7),(23,10**7),(24,10**7),(23,180*10**9)]
    if row[1]>180*10**9 and row[3]==1858:keys.append((23,row[1]))
    returns.study(runs/'centre',dest/'returns')
    escape.study(runs/'centre',dest/'bounds',keys)

if __name__=='__main__':
    if len(sys.argv)!=3:sys.exit('derive.py RAW FRESH_OUTPUT')
    study(Path(sys.argv[1]),Path(sys.argv[2]))
