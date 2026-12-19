"""Exact D(u) by clipping the occupied read intervals of Lutfalla's rectangle."""
import csv, sys
from pathlib import Path
if not __debug__:
    raise RuntimeError("Run with assertions enabled")
p=Path(sys.argv[1])
terms=[]
for row in csv.DictReader((p/'classes.csv').open()):
    if not int(row['old']):
        continue
    terms.append(tuple(int(row[k]) for k in ('A','C','I','gap_slope','gap_intercept')))
def clock(n):
    return n*(64*n+536)
def live(m,phase):
    """Cut u = T_m+phase*m, 0<=phase<=128. Angles are the unsmoothed scale."""
    assert m>=72 and 0<=phase<=128
    t=clock(m)+phase*m
    count=0
    for n in range(m-8,m+9):
        threshold=t-clock(n)
        for A,C,I,L,V in terms:
            end=A*n+I
            start=end-(L*n+V)
            # start+C*h < threshold <= end+C*h
            if C==0:
                count+=int(start<threshold<=end)
            else:
                assert C==8
                lo=max(16,-((end-threshold)//C))
                hi=min(n-16,(threshold-start-1)//C)
                count+=max(0,hi-lo+1)
    return count
for r in csv.DictReader((p/'literal.csv').open()):
    m,u,value=map(int,(r['revolution'],r['theta'],r['live']))
    if m<72:continue
    assert live(m,u)==value
print("All 34 literal cut counts at revolutions 80 and 100 agree")
with open(sys.argv[2],'w',newline='') as f:
    w=csv.writer(f,lineterminator='\n')
    w.writerow(['revolution','theta','cut','live','leading','residual'])
    for n in (1024,1048576,10**12):
        for theta in range(0,129,8):
            count=live(n,theta)
            base=n*(16+abs(theta%64-32)//2)
            w.writerow([n,theta,clock(n)+theta*n,count,base,count-base])
