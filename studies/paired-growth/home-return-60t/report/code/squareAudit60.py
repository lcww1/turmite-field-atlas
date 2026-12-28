"""Independently score the fixed four-move rule against panel starts and physical reads."""
from panel60 import *
from square60 import square
from importlib.util import spec_from_file_location,module_from_spec
def checkSquares(n=500):
    live='--through'in sys.argv
    check((P/'reference/selection60.json').read_bytes()==(P/'reference/roster60.json').read_bytes())
    spec=spec_from_file_location('literal55',P/'examples/four55/replay.py')
    lit=module_from_spec(spec);spec.loader.exec_module(lit)
    groups=defaultdict(list)
    if live:
        tripRows=[r for j in range(1,n+1)for r in json.loads((folder/f'{j}.json').read_bytes())['rows']]
        arrays=[decompress((folder/f'{j}.gz').read_bytes())for j in range(1,n+1)]
    else:
        tripRows=parse(out/'panelTrips60.csv')
        arrays=[decompress((P/'witness/panel60.gz').read_bytes())]
    for r in tripRows:
        if int(r['duration'])==4:groups[int(r['home'])].append(r)
    selected={u+4 for u in groups}
    limit=A+n*gap;log=defaultdict(list)
    with (P/'raw/walk.outer').open()as f:
        next(f)
        for line in f:
            if not line.endswith('\n'):break
            t,x,y,h,c,prev,home=map(int,line.split(','))
            if t>=limit:break
            if home in selected:log[home].append((t,x,y,h,c))
    stats=[];markers=[]
    for u,k,d in iter_unpack('<QQ20064s',b''.join(arrays)):
        if u not in groups:continue
        rows=groups[u]
        # Call the frozen function before any writes.
        digits,s,perm,pieces,chosen,forecast=square(d)
        r,follow=lit.inspect(u,d)
        check([q for q in follow if q[0]<limit]==log[u+4])
        before=ring(d);ports=[opposite(before[i])for i in s]
        check(len(before)==4 and r['trip']==len(forecast))
        check(len(set().union(*pieces))==sum(map(len,pieces)))
        check(len(s)in(2,4))
        if len(s)==2:
            i,j=s
            check(chosen==([0]if perm[0]else [0,1]))
            check(forecast==(before[:i+1]+pieces[0]+before[j+1:]if perm[0]else
                 before[:i+1]+pieces[0]+before[i+1:j+1]+pieces[1]+before[j+1:]))
        # Check the geometric hypotheses of the Lean block decomposition.
        for m,w in enumerate(pieces):
            check(w[-1]==ports[perm[m]] and step(d,ports[m])==w[0])
            check(all(step(d,x)==y for x,y in zip(w,w[1:])))
            check(all(idx(a)not in {idx(b)for b in ports}for a in w[:-1]))
            check(H not in w)
        # Write the square and inspect the whole frozen loop after every write.
        after=bytearray(d);p=H;paths=[]
        for v in before:
            check(v==p);p=step(after,p,True);paths.append(ring(after))
        check(p==H and paths[-1]==forecast)
        actual=[];seen=[]
        for t in range(u+4,u+40132):
            actual.append(p)
            if outer(p):seen.append((t,*p,after[idx(p)]))
            p=step(after,p,True)
            if p==H:break
        check(p==H and actual==forecast and seen==follow)
        for v in rows:
            z=tuple(ast.literal_eval(v['target'])if isinstance(v['target'],str)else v['target'])
            where=[j for j,w in enumerate(pieces)if z in w]
            check(len(where)==1);portion=where[0]
            success=portion in chosen
            check(success==bool(int(v['connected']))==(z in forecast))
            history=''.join(str(int(z in path))for path in paths)
            if s and len(s)==2 and perm[0]==1:
                check(history==''.join(str(int(t>=s[0]and(success or t<s[1]))) for t in range(4)))
            off=forecast.index(z)if success else 0
            check(off==int(v['offset']))
            if success:
                check(int(v['read'])==u+4+off)
                if u+4+off<limit:check(any(q[:4]==(u+4+off,*z)for q in log[u+4]))
            markers.append(dict(home=u,id=int(v['id']),group='prior'if int(v['id'])<=208 else 'new',
              target=z,kind=r['kind'],digits=r['digits'],before=int(v['before']),piece=portion,
              size=len(pieces[portion]),after_writes=history,kept=int(success),offset=off,read=u+4+off if success else ''))
        wins=sum(int(v['connected'])for v in rows)
        stats.append(dict(**r,trip_no=k,chosen=' '.join(map(str,chosen)),markers=len(rows),
            delivered=wins,matched_reads=len(log[u+4]),exact=1))
    check(len(groups)==len(stats))
    print(n,'blocks, exact square orders',len(stats),'markers',len(markers),'delivered',sum(r['kept']for r in markers),
          'following outer reads',sum(r['matched_reads']for r in stats))
    print('Trip outcomes',Counter((r['kind'],int(r['delivered']>0))for r in stats))
    print('Marker outcomes',Counter((r['group'],r['kind'],r['kept'])for r in markers))
    print('Failed squares per marker',Counter(r['id']for r in markers if not r['kept']).most_common(6))
    if not live:
        for name,v in [('squares',stats),('squareMarkers',markers)]:save(name,list(v[0]),v)
if __name__=='__main__':checkSquares(int(sys.argv[sys.argv.index('--through')+1])if '--through'in sys.argv else 500)
