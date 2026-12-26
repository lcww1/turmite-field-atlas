"""Necessary home-state checks. No reachability claim for this edited field."""
from bypass37 import *
delta={(x,j):m for x,y,m in [(-34,1,-2),(45,1,-2),(43,19,2),(44,19,2)]for j in (y,-1-y)}
def altered(d):
    z=d.copy()
    for s,v in delta.items():
        j=ix(*s);z[j]=(z[j]+v)%10
    return z
def test():
    a=loadInterval(34);u=loadInterval(36)
    import csv
    with (R/'balanced37.csv').open()as fp:
        totals={(int(z['x']),int(z['y'])):int(z['last']) for z in csv.DictReader(fp)}
    need(set(totals)==set(delta))
    old=bytearray.fromhex(json.loads((R/'west36.json').read_text())['digits'])
    # Insert signed differences in cumulative counts. Preserve their sum,
    # the alternating sums on every line and each departure-count parity.
    need(sum(delta.values())==0 and all(delta[x,-1-y]==m and m%2==0 for (x,y),m in delta.items()))
    for axis in (0,1):
        for z in {s[axis]for s in delta}:
            need(sum(v*(-1)**((x+y)%2) for (x,y),v in delta.items()if (x,y)[axis]==z)==0)
    for s,m in delta.items():
        k=ix(*s);n=u[k]-a[k]
        need(n>0 and a[k]+m>=0 and old[k]==u[k]%10)
        need(totals[s]>=u[k])
        n=totals[s]-a[k]
        for j in range(n):
            need(RIGHT[(a[k]+j)%10]==RIGHT[(a[k]+j+m)%10])
        for j in range(n+1):
            need(((a[k]+j)%10 in (2,4))==((a[k]+j+m)%10 in (2,4)))
    rows=[]
    for name,src in [('measured',old),('control',altered(old))]:
        need(all(src[ix(x,y)]==src[ix(x,-1-y)]for x in range(-55,77)for y in range(76)))
        d=src.copy();events=[];timeline=[];p=H
        for j in range(349):
            if not j or c in (0,4):
                ring=loop(d,H)
                label=('C'if C in ring else '')+('W'if W in ring else '')
            if label:timeline.append((j,label))
            if j==348:break
            k=cells(p);need(k>=0);c=d[k];d[k]=(c+1)%10;events.append((*p,c));p=step(p,c)
        need(p==H and timeline==[(j,'W'if name=='measured'else 'C')for group in times for j in group])
        if name=='measured':base=events
        else:need(base==events)
        rows.append((name,timeline))
    first,west=load()
    for src in (first,west,frozenNext(west)):
        need(literal(src)[0]==literal(altered(src))[0])
    return rows
def frozenNext(w):
    return literal(w)[1]
if __name__=='__main__':print(test())
