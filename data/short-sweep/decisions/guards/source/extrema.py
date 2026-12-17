"""Retrospective inverse of the area law for every sustained edge.
Use the first-arrival records only through column 400+q on each side.
Later bounding-box samples are comparison data. All coarse samples have already been seen.
"""
from bisect import bisect_right
from csv import writer
from fit import cases,get
from pathlib import Path

def check():
    root=Path('output')
    names=['east','north','west','south']
    with open(root/'box.csv','w') as f, open(root/'next.csv','w') as o:
        b=writer(f,lineterminator='\n')
        b.writerow(['word','edge','clock','area','inverted','observed','past_threshold','remaining_before_next','detailed_limit'])
        z=writer(o,lineterminator='\n')
        z.writerow(['word','edge','column','area','discoveries_after_4B','x','y','heading'])
        count=beyond=0
        for (w,_,_),(q,m,frames) in zip(cases,[(4,2,[0,1,2]),(182,4,[0,1,2,3])]):
            for h in frames:
                e=get(root/'edges'/(w+'.csv'),h)
                gradient=(e[402][0]-e[400][0])//2
                offset={x%2:e[x][0]-gradient*x for x in range(400,402)}
                corr={x%q:e[x+1][2]-e[x][2]-m*x for x in range(400,400+q)}
                a=[e[400][2]]
                for x in range(400,25000):
                    inc=m*x+corr[x%q]
                    assert inc>0
                    a.append(a[-1]+inc)
                for x in range(400,len(e)):
                    assert e[x][2]==a[x-400] and e[x][0]==gradient*x+offset[x%2]
                for line in Path('inputs',w+'.log').read_text().splitlines():
                    if not line.startswith('read '):continue
                    t,s,_,_,_,_,_,mx,X,my,Y=map(int,line.split()[1:])
                    if s<a[0]:continue
                    d=bisect_right(a,s)+399
                    observed=[X,Y,-mx,-my][h]
                    b.writerow([w,names[h],t,s,d,observed,s-a[d-400],a[d+1-400]-1-s,len(e)-1])
                    assert d==observed
                    count+=1
                    beyond+=int(d>=len(e))
                assert t==4000000000
                c=d+1
                u,v=c,gradient*c+offset[c%2]
                for _ in range(h):u,v=-v,u
                z.writerow([w,names[h],c,a[c-400],a[c-400]-s,u,v,(1-h)%4])
    print(count,'edge locations recovered, including',beyond,'beyond the first record files, on 82 original clocks.')

if __name__=='__main__':
    assert __debug__
    check()
