"""Check the Sweeper.Good plane predicate with the fixed mirror, no fitting."""
from pathlib import Path
if not __debug__: raise RuntimeError("assertions must be enabled")
def check(t, q, n, ox):
    lines = Path(f"{t}.txt").read_text().splitlines()
    clock,x,y,d = map(int, lines[0].split())
    assert clock == t and -x == ox and d == 1
    data = Path(f"q{q}-n{n}.txt").read_text().splitlines()
    dx,dy,h,rows = map(int, data[0].split())
    assert dx == 0 and (-d)%4 == h
    oy = -y-dy  # unique origin given by the head pose in initQ
    assert rows == len(data)-1
    expected = {}
    for j,row in enumerate(data[1:]):
        assert len(row)==51 and set(row)<=set("012345")
        for i,ch in enumerate(row):
            if ch != "0": expected[ox+i-3,oy+j] = int(ch)
    actual = {}
    for line in lines[1:]:
        i,j,col = map(int,line.split())
        assert -i <= ox+47 and 1<=col<=5 and (-i,-j) not in actual
        actual[-i,-j] = col
    # The plane's entire nonzero support at X <= ox+47 must match.
    diff = [p for p in actual.keys() | expected.keys() if actual.get(p,0)!=expected.get(p,0)]
    inside = sum(ox-3<=i<=ox+47 and oy<=j<oy+rows for i,j in diff)
    print(f"{t}  q={q} n={n}  (ox,oy)=({ox},{oy})  rows={rows}  nonzero actual/expected {len(actual)}/{len(expected)}  mismatch in/out {inside}/{len(diff)-inside}")
    return oy, len(diff)

t0 = 12676237591
steps = sum(12*(4+2*i)+(1058,898,934)[i%3] for i in range(106))
rise = sum((0,1,2)[i%3] for i in range(106))
assert (steps,rise)==(240856,105)
y0,bad = check(t0,1,1,-1552)
y1,late = check(t0+steps,2,107,-1552-3*106)
assert bad>0 and y1==y0-rise and late==0
print("Earlier control rejected. Later window and the full required exterior agree.")
