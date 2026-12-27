"""Compare deposited first-loss profiles with literal writing walks on restored trip boards."""
from cohort47 import *

def observe(t,d):
    g=bytearray(d);pending=[];p=H;answer=[];n=0
    while True:
        u=t+n;n+=1;c=g[idx(p)];v=p
        if c in (0,4):
            prior=ring(g); detached=ring(g,opposite(p))
        p=step(g,p,True)
        if c in (0,4):
            after=ring(g);live=set(after)
            for j,cells,first,history in pending:
                for z in cells-live:
                    first[z]=(u-j,v)
                cells.intersection_update(live)
                history.update(live.intersection(first))
            if eligible(v)and H not in detached:
                segment=detached[1:]+detached[:1]
                pre=after[:after.index(p)]if p!=H else after
                check(pre[-len(segment):]==segment)
                cells=set(segment);first={};history=set()
                pending.append((u,cells,first,history))
                answer.append((u,v,c,pre,segment,first,history))
        if p==H:break
        check(n<=40128)
    for u,v,c,pre,segment,first,history in answer:
        profile=[];cuts=[];last=None
        for index0,z in enumerate(segment):
            hit,k=first.get(z,(0,None));profile.append(hit)
            if hit==last:continue
            last=hit
            cut=pre.index(opposite(k))if k else -1
            if k:check(cut<pre.index(z))
            cuts.append([index0,hit,list(k)if k else [],cut])
        yield dict(home=t,opening=u,pose=list(v),digit=c,n=len(segment),remaining=t+n-1-u,
                   profile=profile,breaks=cuts,regained=len(history),stem=len(pre)-len(segment))

def score(actual,guess,j,prior):
    check(all(guess[k]==actual[k]for k in ('home','opening','pose','digit','n')))
    span=guess['span'];ok=span['supported']
    success=int(bool(ok) and span['breaks']==actual['breaks'] and span['remaining']==actual['remaining'])
    p=actual['profile'];lost=[x for x in p if x]
    row=dict(block=j,registered=prior,opening=actual['opening'],home=actual['home'],pose=tuple(actual['pose']),
       size=len(p),remaining=actual['remaining'],supported=ok,correct=success,
       first=min(lost,default=''),last=max(lost,default=''),unbroken=p.count(0),ever_lost=len(lost),
       loss_times=len(set(lost)),regained=actual['regained'],stem=actual['stem'],
       profile=' '.join(map(str,p)),cuts=json.dumps(actual['breaks'],separators=(',',':')))
    if ok and not success:
        print('Mismatch',guess,actual,flush=True)
    return row

def one(f,physical,j):
    cap=A+j*gap;packet=P/'forecasts/growth'/f'{cap}.json'
    raw=packet.read_bytes()
    receipt=physical[j-1].split(',')
    check(int(receipt[1])==cap and receipt[2]in ('missing',sha(raw)))
    g=json.loads(raw)
    check(g['cap']==cap)
    seen=[row for t,k,d in f for row in observe(t,d)]
    return [score(r,c,j,int(receipt[2]!='missing')) for r,c in zip(seen,g['rows'],strict=True)]
def report(rows):
    print('blocks',len({r['block']for r in rows}),'openings',len(rows),'registered',sum(r['registered']for r in rows),
        'exact',sum(r['correct']for r in rows),'unsupported',sum(not r['supported']for r in rows),
        'poses',sum(r['size']for r in rows),'losses',sum(r['ever_lost']for r in rows),
        'several cuts',sum(r['loss_times']>=2 for r in rows),'regained',sum(r['regained']for r in rows),
        'slowest',max((r['last']or 0 for r in rows),default=0),flush=True)
def live():
    import os
    dst=Path(os.environ['dst'])
    scores=[];j=0
    while j<100:
        if Path('work/flags/side-153').exists():return
        done=Path('work/scorelive.log').read_text().splitlines()
        if not done or not done[-1][0].isdigit() or int(done[-1].split()[0])<=j:
            time.sleep(6);continue
        j+=1
        f=iter_unpack('<QQ20064s',Path('work/span',str(A+j*gap)).read_bytes())
        stats=one(f,(dst/'block-receipts.csv').read_text().splitlines(),j)
        if any(r['correct']==0 for r in stats):Path('work/flags',f'exception-profile-{j}').touch()
        scores+=stats
        print(j,end=' ');report(scores)
def main():
    import test47
    by=defaultdict(list)
    for u,k,d in test47.stored():by[1+(u-A)//gap].append((u,k,d))
    physical=(P/'raw/block-receipts.csv').read_text().splitlines()
    rows=[r for j in range(1,101) for r in one(by[j],physical,j)]
    for r,v in zip(rows,parse(out/'span47.csv'),strict=True):
        check(int(v['opening'])==r['opening'] and v['profile']==r['profile']and int(v['unbroken'])==r['unbroken'])
    report(rows);save('duration',list(rows[0]),rows)
from collections import defaultdict
if __name__=='__main__':
    if '--live'in sys.argv:live()
    else:main()
