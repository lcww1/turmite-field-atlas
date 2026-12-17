"""Optional rerun. Import the validated bridge in a *new* scratch directory.
Usage: python3 -B source/golly.py <bridge-root> <new-output>
The default Golly version is pinned 5.0. No rule generation is needed."""
import sys, csv, hashlib, json
from collections import Counter
from pathlib import Path
if not __debug__:raise RuntimeError("Enable assertions")
root=Path(sys.argv[1]).resolve()
output=Path(sys.argv[2]).resolve()
assert not output.exists()
output.mkdir(parents=True)
sys.path.insert(0,str(root/'src'))
import bridge, validate
rule=root/'rules'/'TurmiteBridge_LLRR.rule'
assert rule.is_file() and Path(bridge.CPU).is_file() and Path(bridge.BGOLLY).is_file()
assert bridge.DEFAULT_GOLLY_VERSION=='5.0'
result=validate.check_case('trace',bridge.blank('LLRR'),list(range(1740)),output,trace=True,golly_version='5.0')
assert result['status']==result['history_status']=='PASS'
assert len(result['checks'])==1740
for z in [Path(bridge.BGOLLY),Path(bridge.CPU),rule,root/'src'/'bridge.py',root/'src'/'validate.py']:
    print(z.name,hashlib.sha256(z.read_bytes()).hexdigest())
trace=json.loads((output/'trace'/'trajectories.json').read_text())
assert trace['cpu']==trace['golly']
P=list(map(tuple,trace['golly']))
seen=set()
first=[]
with (output/'history.csv').open('w',newline='') as f:
    z=csv.writer(f,lineterminator='\n')
    z.writerow(['step','x','y','sha256'])
    for i,(x,y) in enumerate(P):
        if (x,y) not in seen:first.append(i)
        seen.add((x,y))
        data=bridge.read_mc(output/'trace'/('g%d.mc'%i))
        assert data['head'][:2]==[x,y] and data['step']==i and data['rule']=='LLRR'
        z.writerow([i,x,y,bridge.digest(data)])
for m,a,b,span,X,V,Y,M,W,F in [(64,312,1111,8,59,102,1,64,162,243),(94,1165,1739,10,40,72,0,44,112,164)]:
    assert (first[m-1]+1,first[m])==(a,b)
    assert max(len(set(u)) for u in zip(*P[:a]))==span
    lines=Counter()
    east=north=south=0
    for (x,y),(u,v) in zip(P[a:b],P[a+1:b+1]):
        assert abs(u-x)+abs(v-y)==1
        if x==u:
            if y==-1:
                north+=v>y;south+=v<y
            lines['y',y]+=v-y
        else:
            east+=x==0 and u>x
            lines['x',x]+=u-x
    line_total=sum(map(abs,lines.values()))
    lines.pop(('y',-1),0)
    outward=sum(max(0,c if (k>0 if axis=='x' else k>=0) else -c) for (axis,k),c in lines.items())
    assert (east,north+south,outward,max(north,south),line_total)==(X,V,Y,M,F)
    assert X+V+Y==W
    print('area',m,'old interval',a,b,'span',span,'X V Y H',X,V,Y,X+M+Y)
print('Every decoded endpoint compared with the production Swift engine. History derived from each head sequence, including the starting cell.')

