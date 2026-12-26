"""A conditional drive at the western edge of columns 45 to 47.
Only the arrival rows are imposed. A passage stops on returning to 44 or
first reaching 48. No claim about the physical supply of these arrivals.
"""
from seam41 import *
from collections import Counter
FIRST=[(46,11,1,0),(46,10,2,9)]
SECOND=[(46,11,1,1),(46,12,0,6),(47,12,1,1),(47,13,0,0)]
WATCH={z[:2]for z in FIRST+SECOND}
ROWS=(8,10,12,14,16,18)
def passage(d,y):
    p=(45,y,1);log=[]
    while 45<=p[0]<48:
        log.append((*p,d[idx(p)]))
        p=step(d,p,True)
        need(len(log)<2000)
    return p,log
def drive(d,rows=ROWS,depth=6):
    outcomes=Counter();byfirst=Counter();best=[];hits=[]
    def visit(q,word,stage):
        for y in rows:
            f=q.copy();p,log=passage(f,y);w=word+(y,)
            cur=stage
            for a in log:
                if cur==0 and a[:2]in WATCH:
                    cur=1 if a==FIRST[0] else -1
                elif cur==1:
                    cur=2 if a==FIRST[1] else -1
                    if cur==2:byfirst[len(w)]+=1
                elif cur==2 and a[:2]in WATCH-{(46,10)}:
                    cur=3 if a==SECOND[0] else -1
                elif 3<=cur<=5:
                    cur=cur+1 if a==SECOND[cur-2] else -1
            if p[0]==48:
                outcomes[len(w),p[1]]+=1
                if not best or len(w)<len(best[0][0]):best[:]=[(w,p)]
                elif len(w)==len(best[0][0]):best.append((w,p))
                if cur==6:
                    need(p==(48,13,1));hits.append(w)
            elif len(w)<depth:visit(f,w,cur)
    visit(d,(),0)
    return sorted(best),sorted(hits,key=lambda x:(len(x),x)),byfirst,outcomes
def example():
    d=bytearray(decompress(Path(__file__).with_name("seam41.gz").read_bytes()))
    a,b,c,e=drive(d)
    need(a==[((8,)*4,(48,9,1)),((10,)*4,(48,9,1))])
    need(b==[(12,)*6] and c=={4:1,5:17,6:180})
    need(sum(count*len(ROWS)**(6-n)for (n,y),count in e.items())<=len(ROWS)**6)
    print('Shortest',len(a),a[:6],'via row 11 twice',len(b),b[:7],c)
    f=d.copy()
    for _ in range(4):
        p,log=passage(f,10)
        print('row 10 to',p,'in',len(log),'moves')
    need(p==(48,9,1) and log[2:4]==FIRST)
    f=d.copy();seq=[passage(f,12)for i in range(6)]
    need([v for v,z in seq]==[(44,11,3)]*5+[(48,13,1)])
    need([z[1][-1] for v,z in seq]==[7,8,9,0,1,3])
    need(seq[4][1][2:4]==FIRST and seq[5][1][2:]==SECOND)
    for v,z in seq:print('row 12 to',v,'reads',''.join(str(k[3])for k in z))
def wide():
    d=bytearray(decompress(Path(__file__).with_name("seam41.gz").read_bytes()))
    for stage in range(2):
        a,b,c,_=drive(d,tuple(range(0,20,2)),6)
        need(a==[((j,)*4,(48,7 if j==4 else 9,1))for j in ((4,8,10)if stage==0 else (4,6,8,10))])
        need(b==[(12,)*6]and c=={4:1,5:33,6:680})
        print('Wider set after',stage*2,'physical arrivals',a,'two row-11 visits',b)
        if stage==0:
            for j in [6,7]:
                p,log=passage(d,6)
                need(p==(44,5,3) and log==[(45,6,1,j),(45,5,2,j)])
    for c in (8,9,0):
        p,log=passage(d,6)
        need(p==(44,5,3) and log==[(45,6,1,c),(45,5,2,c)])
    p,log=passage(d,6)
    need(p==(48,9,1) and [r[3]for r in log]==[1,8,3,0,3,1,8,9,0,2])
    print('Fourth additional row-6 drive',log,p)
if __name__=='__main__':
    example()
    import sys
    if '--wide' in sys.argv:wide()
