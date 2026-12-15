"""The 29-start prospective panel. Exact decisions independent of the displayed logarithms."""
from pathlib import Path
from math import log10
import csv
import sys
import subprocess
from crossing import DATA,read,save,mirror
from wide import WORD

if not __debug__:raise SystemExit("Run with assertions enabled")

def roster():
    rows=read(DATA/'gap-four-phases.csv')
    assert [(int(q['length']),int(q['K'])) for q in rows]==[(n,k)for n in (14,15)for k in range(n)]
    for q in rows:
        n,k=int(q['length']),int(q['K'])
        a='L'*(n-5)+'RLLLR'
        assert q['canonical']==a and q['gap']=='4'
        b=a[k:]+a[:k]
        assert int(q['mirror'])==int(b[0]=='R')
        assert q['literal']==(b if b[0]=='L' else mirror(b))
        pred='control' if q['prior_status']!='finite' else ('growing' if n==14 else 'slow')
        assert q['forecast']==pred
    assert len({q['literal'] for q in rows})==29
    return rows

def file(base,w,kind):
    source=('late' if w==WORD else 'second') if w.startswith('LRR') else 'census'
    return base/source/(w+'.'+kind)

def outcome(base,w):
    return file(base,w,'done').read_text().splitlines()

def audits(base,exe,dest):
    dest.mkdir()
    for q in roster():
        w=q['literal']
        result=outcome(base,w)
        label,t=result[0].split()[:2]
        assert label in ('complete','highway')
        more=[]
        if label=='highway':
            more=result[1].split()[:3]+[file(base,w,'period.csv'),dest/(w+'.seed.csv')]
        else:t='1000000'
        subprocess.run([exe,w,t,dest/(w+'.audit'),*more],check=True)

def sideclass(a,b,num,den):
    return 'slow' if b**den < 10**num*a**den else 'growing'

def score(base,dest):
    panel=[]
    samples=[]
    highways=[]
    for source in roster():
        w=source['literal']
        audit=(base/'audit'/(w+'.audit')).read_text().splitlines()
        status=outcome(base,w)
        state,*first=status[0].split()
        assert state in ('complete','highway')
        rows=[list(map(int,k.split()[:11])) for k in file(base,w,'samples').read_text().splitlines()]
        assert list(map(int,first[:11]))==rows[-1]
        assert list(map(int,audit[0].split()))==(rows[-1] if state=='highway' else rows[0])
        if w.startswith('LRR') and w!=WORD:
            assert rows==[list(map(int,k.split()))for k in (base/'late'/(w+'.samples')).read_text().splitlines()]
        if w==WORD:
            assert rows[:-1]==[list(map(int,k.split()[:11]))for k in (base/'early'/(w+'.samples')).read_text().splitlines()]
        history={}
        prev=None
        for t,a,width,height,x,y,h,l,r,b,u in rows:
            assert 1<=a<=min(t+1,width*height)
            assert h in range(4) and h%2==t%2==(x+y)%2
            assert l<=x<=r and b<=y<=u and l<=0<=r and b<=0<=u
            assert width==r-l+1 and height==u-b+1
            if prev:
                assert t>prev[0] and a>=prev[1] and l<=prev[2] and r>=prev[3] and b<=prev[4] and u>=prev[5]
            prev=t,a,l,r,b,u
            fit=int(min(l,b)>=-16383 and max(r,u)<=16384)
            row=dict(rule=w,t=t,visited=a,width=width,height=height,side=max(width,height),x=x,y=y,h=h,
                     west=l,east=r,south=b,north=u,fits_old_board=fit)
            samples.append(row)
            history[t]=row
        baseinfo=dict(n=source['length'],K=source['K'],mirror=source['mirror'],rule=w,
                      prior=source['prior_status'],forecast=source['forecast'],outcome=state,final_t=rows[-1][0])
        if state=='highway':
            p,dx,dy,checks=map(int,status[1].split())
            path,pose,full,rechecks,support=map(int,audit[1].split())
            assert support==len(read(base/'audit'/(w+'.seed.csv')))
            highways.append(dict(rule=w,clock=t,p=p,dx=dx,dy=dy,closure_checks=checks,
                                  from_path=path,from_pose=pose,from_read=full,independent_checks=rechecks,seed=support))
            a=b=exponent=correct=label=s15=s225=''
        else:
            assert set(history)=={10**j for j in range(6,12)}
            a,b=history[10**10]['side'],history[10**11]['side']
            exponent=f'{log10(b/a):.9f}'
            s15,label,s225=[sideclass(a,b,k,l) for k,l in ((3,20),(1,5),(9,40))]
            correct=int(label==source['forecast']) if source['prior_status']=='finite' else ''
        panel.append(dict(**baseinfo,side10=a,side100=b,exponent=exponent,below015_label=s15,
                          label=label,below0225_label=s225,correct=correct,fits_old_board_through_stop=fit))
    summary=[]
    for n in ('14','15','all'):
        for kind in ('finite','excluded','atlas'):
            cohort=[p for p in panel if (n=='all' or p['n']==n) and p['prior']==kind]
            q=[p for p in cohort if p['outcome']=='complete']
            for cutoff,col in [('0.15','below015_label'),('0.20','label'),('0.225','below0225_label')]:
                correct=sum(p[col]==p['forecast'] for p in q) if kind=='finite' else ''
                summary.append(dict(n=n,cohort=kind,cutoff=cutoff,starts=len(cohort),direct=len(q),
                    exits=sum(p['outcome']=='highway' for p in cohort),stops=sum(p['outcome']=='stop' for p in cohort),
                    slow=sum(p[col]=='slow' for p in q),growing=sum(p[col]=='growing' for p in q),correct=correct,
                    fits_old_board_direct=sum(p['fits_old_board_through_stop']for p in q)))
    save(dest/'panel.csv',panel)
    save(dest/'samples.csv',samples)
    save(dest/'highways.csv',highways)
    save(dest/'scores.csv',summary)
    print("Panel",len(panel),"samples",len(samples),"exits",len(highways))

if __name__=='__main__':
    if len(sys.argv)!=3:sys.exit('panel.py RUNS AUDIT_EXE')
    audits(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[1])/'audit')
