"""Use only the locked early columns to form the boundary forecasts."""
from pathlib import Path
from csv import reader,writer,DictReader
from collections import defaultdict
import hashlib
import sys

assert __debug__
G=Path(sys.argv[1]) if len(sys.argv)>1 else Path('../guards')
for row in Path('locked.sha256').read_text().splitlines():
    h,f=row.split('  ')
    src=G/f.split('result/')[-1] if f.startswith('../../') else Path(f)
    assert h==hashlib.sha256(src.read_bytes()).hexdigest(),src
declared={(row['word'],row['edge']):tuple(int(row[k]) for k in ['column','area','discoveries_after_4B','x','y','heading']) for row in DictReader(open('next.csv'))}
names=['east','north','west','south']
with open('scores.csv','w') as summary,open('next-observed.csv','w') as nextout,open('exceptions.csv','w') as errors:
    tab,nt,err=map(lambda f:writer(f,lineterminator='\n'),[summary,nextout,errors])
    tab.writerow(['word','edge','q','slope','segment','first_column','last_column','records','pass','first_clock','last_clock'])
    nt.writerow(['word','edge','column','area','increment','x','y','heading','clock','correct'])
    err.writerow(['word','edge','column','expected_area','expected_x','expected_y','expected_heading','area','x','y','heading','t'])
    for w,q,m in [('LLRLRRLLLRLLLLLLLLLRL',4,2),('LLRLRRLLLRLLLLRRLLLRR',182,4)]:
        dst=Path(w+'.csv')
        def table(path):
            it=reader(open(path));next(it);return it
        prior=defaultdict(dict)
        for row in table(G/'output'/'edges'/dst):
            f,d,u,t,a=map(int,row)
            prior[f][d]=u,t,a
        poses={int(t):(int(a),int(x),int(y),int(h)) for kind,t,a,_,_,x,y,h,*_ in (s.split() for s in (G/'inputs'/(w+'.log')).read_text().splitlines() if s.startswith('read '))}
        edges=defaultdict(list)
        checks=0
        for ev,*data in table(dst):
            t,a,x,y,h=map(int,data)
            if ev=='pose' and t<=4000000000:
                assert poses[t]==(a,x,y,h)
                checks+=1
            if ev=='discovery':
                print(w,'first discovery',t,a,x,y,h)
                assert a==poses[4000000000][0]+1
            if ev!='edge':continue
            f=(1-h)%4
            d,u=x,y
            for _ in range(f):d,u=u,-d
            assert len(edges[f])+1==d
            edges[f].append((t,d,a,x,y,h))
            if d in prior[f]:assert prior[f][d]==(u,t,a)
        assert checks==40
        for f,v in edges.items():
            s=names[f]
            if (w,s) not in declared:
                print(w,'unmodelled edge',s,v[-1][1]);continue
            early=prior[f]
            inc={i%q:early[i+1][2]-early[i][2]-m*i for i in range(400,400+q)}
            grad,rem=divmod(early[402][0]-early[400][0],2)
            assert rem==0
            offset=[early[i][0]-grad*i for i in (400,401)]
            pred=early[400][2]
            records=defaultdict(list)
            for t,d,a,x,y,h in v[399:]:
                i,j=d,grad*d+offset[d%2]
                for _ in range(f):i,j=-j,i
                expected=(pred,i,j,(1-f)%4)
                ok=expected==(a,x,y,h)
                if not ok:err.writerow([w,s,d,*expected,a,x,y,h,t])
                if d>400+q:
                    segment='later' if t>4000000000 else 'prior'
                    if segment=='later' and not records[segment]:
                        actual=(d,a,a-poses[4000000000][0],x,y,h)
                        nt.writerow([w,s,*actual,t,int(actual==declared[w,s])])
                    records[segment].append((t,d,int(ok)))
                pred+=m*d+inc[d%q]
            for segment,r in records.items():
                tab.writerow([w,s,q,m,segment,r[0][1],r[-1][1],len(r),sum(z[2] for z in r),r[0][0],r[-1][0]])
