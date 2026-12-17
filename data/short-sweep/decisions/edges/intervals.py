"""Duration forecasts derived from the saved 5B scans only."""
import csv,sys,hashlib
from pathlib import Path
assert __debug__
words=['LLRLRRLLLRLLLLLLLLLRL','LLRLRRLLLRLLLLRRLLLRR']
# Map each edge to its successor, slope and period. None leaves one time open.
specs=[{1:(0,0,1),0:(3,8,2),3:(1,None,4)},
       {3:(2,0,1),2:(1,8,2),1:(0,8,182),0:(3,None,182)}]
def data(f):
    return [tuple(map(int,r[1:])) for r in csv.reader(open(f)) if r[0]=='edge']
def col(u):return abs(u[3-u[4]%2])
def write(p,rows):
    with open(p,'w') as f:csv.writer(f,lineterminator='\n').writerows(rows)
def predictors(w,spec):
    base=data(w+'.csv')
    laws={};old=[]
    for u,v in zip(base,base[1:]):
        i,j=u[4],v[4];c=col(u)
        if c<400:continue
        h,m,q=spec[i]
        assert h==j
        q=max(q,2)
        dt=None if m is None else v[0]-u[0]-m*c
        default=0 if h==(1 if len(spec)==3 else 3) else (0 if m==0 else 2)
        # The area correction may have a longer period than the duration.
        r=4 if len(spec)==3 else 182
        def vec(p):return p[2],p[3]
        key=i,c%r
        dx,dy=(vec(v)[0]-vec(u)[0],vec(v)[1]-vec(u)[1])
        val=v[1]-u[1]-default*c,default,dx,dy
        if key in laws:
            a,g,x,y,ax,ay= laws[key]
            if ax is None:
                ax,rx=divmod(dx-x,r);ay,ry=divmod(dy-y,r)
                assert rx==ry==0
                prior=c-r
                x-=ax*prior;y-=ay*prior
                laws[key]=(a,g,x,y,ax,ay)
            assert val==(a,g,x+ax*c,y+ay*c)
        else:laws[key]=(*val,None,None)
        if m is not None:
            k=i,c%q,'d'
            assert laws.setdefault(k,dt)==dt
        old.append((i,c,v[0]-u[0]))
    def forecast(u):
        _,A,x,y,i=u
        h,m,q=spec[i]
        c=col(u);r=4 if len(spec)==3 else 182
        a,g,dx,dy,ax,ay=laws[i,c%r]
        dt='' if m is None else m*c+laws[i,c%max(q,2),'d']
        return dt,A+a+g*c,x+dx+ax*c,y+dy+ay*c,h
    for u,v in zip(base,base[1:]):
        if col(u)>=400:
            dt,*z=forecast(u)
            assert tuple(z)==v[1:] and dt in ('',v[0]-u[0])
    return base,forecast
def create():
    rows=[['word','index','from_column','from_heading','duration','to_area','x','y','heading']]
    for w,s in zip(words,specs):
        base,pred=predictors(w,s)
        u=base[-1]
        for k in range(26000):
            v=pred(u)
            rows.append([w,k,col(u),u[4],*v])
            u=v
    write('intervals.csv',rows)
def check():
    for row in Path('intervals.sha256').read_text().splitlines():
        h,p=row.split('  ')
        assert hashlib.sha256(Path(p).read_bytes()).hexdigest()==h
    source=list(csv.DictReader(open('intervals.csv')))
    summary=[['word','from_heading','to_heading','intervals','geometry_ok','clock_issued','clock_ok','observed_min_duration','observed_max_duration']]
    failures=[['word','index','event','expected','observed']]
    for w,s in zip(words,specs):
        values=[r for r in source if r['word']==w]
        base=data(w+'.csv')
        run=data('later/'+w+'.csv')
        assert run[:len(base)]==base
        n=len(run)-len(base)
        assert 0<n<len(values)
        stats={i:[0,0,0,0,10**10,0] for i in s}
        for i,(r,v) in enumerate(zip(values,run[len(base):])):
            u=run[len(base)+i-1]
            out=stats[int(r['from_heading'])]
            out[0]+=1
            dt=v[0]-u[0]
            goal=tuple(int(r[k]) for k in ['to_area','x','y','heading'])
            if goal==v[1:]:out[1]+=1
            else:failures.append([w,i,'geometry',goal,v[1:]])
            if r['duration']:
                out[2]+=1
                if dt==int(r['duration']):out[3]+=1
                else:failures.append([w,i,'time',r['duration'],dt])
            out[4]=min(out[4],dt);out[5]=max(out[5],dt)
        for h,z in stats.items():summary.append([w,h,s[h][0],*z])
    write('timings.csv',summary)
    write('timing-exceptions.csv',failures)
if __name__=='__main__':
    if sys.argv[1:] == ['--score']:check()
    elif not sys.argv[1:]:create()
    else:raise SystemExit('use no arguments to forecast or --score to test')

