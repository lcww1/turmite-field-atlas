"""Score initial calls as received and separately timed strict-prefix corrections."""
from profile47 import *
from datetime import datetime
def receiptNS(line):
    u=line.strip().split(',',3)[3]
    a,b=u.split(',')
    frac,zone=b[:9],b[9:]
    return int(datetime.fromisoformat(a+zone).timestamp())*10**9+int(frac)
def unpack(segments,n):
    ds=[None]*n
    for start,clock,p,i in segments:
        ds[start:]=[clock]*(n-start)
    check(None not in ds)
    return ds
def compare(j,live,observed,stamps,stat):
    grow=json.loads((P/f'forecasts/growth/{A+j*gap}.json').read_bytes())
    strict=(P/f'forecasts/strict/{A+j*gap}.json').read_bytes()
    calls=json.loads(strict)
    mark,cap,h,t,started=stamps[j-1].strip().split(',')
    check((int(mark),int(cap),h)==(j,A+j*gap,sha(strict)))
    check(grow['home']==calls['home']and grow['rank']==calls['rank']and grow['board']==calls['board'])
    lead=receiptNS(live[j-1])-int(t)
    prior=(lead>0 and int(started)<j)
    rec=dict(block=j,cap=cap,digest=h,lead_ns=lead,started=started,ahead=int(prior),forward=int(prior and j>=41),
             openings=len(calls['rows']),poses=0,exact=0,supported=0,original_exact=0,original_poses=0,corrected_poses=0,boundary_errors=0)
    details=[]
    for x,y,z in zip(grow['rows'],calls['rows'],observed,strict=True):
        old=x.pop('span');new=y.pop('span')
        check(x==y and x['opening']==int(z['opening']) and old['supported']==new['supported'])
        oracle=list(map(int,z['profile'].split()))
        b=json.loads(z['cuts']);s=x['n']
        rec['poses']+=s
        if not new['supported']:continue
        rec['supported']+=1
        a=unpack(old['breaks'],s);c=unpack(new['breaks'],s)
        verify=lambda v:int(v['breaks']==b and v['remaining']==int(z['remaining']))
        rec['original_exact']+=verify(old)
        rec['exact']+=verify(new)
        rec['original_poses']+=sum(p==q for p,q in zip(a,oracle,strict=True))
        rec['corrected_poses']+=sum(p==q for p,q in zip(c,oracle,strict=True))
        for k,(u,v,w)in enumerate(zip(a,c,oracle,strict=True)):
            if u!=w or v!=w:
                rec['boundary_errors']+=int(u!=w)
                details.append(dict(block=j,opening=z['opening'],index=k,initial=u,strict=v,observed=w,
                  own_site=int(k+1<s and a[k]==c[k+1])))
    stat.append(rec)
    return details
def tallies(rows):
    return {k:sum(r[k]for r in rows) for k in ['openings','poses','original_exact','original_poses','supported','exact','corrected_poses','boundary_errors']}
def run(live=False):
    import os
    path=(P/'forecasts/strict-timing.csv')
    stat=[];details=[];j=0
    if live:
        receipts=Path(os.environ['dst'])/'block-receipts.csv'
    else:
        receipts=P/'raw/block-receipts.csv'
        groups=defaultdict(list)
        for r in parse(out/'duration47.csv'):groups[int(r['block'])].append(r)
    while j<100:
        if live:
            if Path('work/flags/side-153').exists():return
            done=Path('work/scorelive.log').read_text().splitlines()
            if not done or int(done[-1].split()[0])<=j or len(path.read_text().splitlines())<=j:
                time.sleep(7);continue
        j+=1
        block=receipts.read_text().splitlines()
        if live:
            f=iter_unpack('<QQ20064s',Path('work/span',str(A+j*gap)).read_bytes())
            observed=one(f,block,j)
        else:observed=groups[j]
        details+=compare(j,block,observed,path.read_text().splitlines(),stat)
        last=stat[-1]
        if live:
            if last['exact']!=last['openings']:Path('work/flags',f'bad-strict-{j}').touch()
            s=tallies(stat)
            print(j,last['ahead'],last['forward'],*(s[k]for k in ('openings','original_exact','exact','poses','boundary_errors')),flush=True)
    if live:return
    save('strictScore',list(stat[0]),stat)
    if details:save('boundaries',list(details[0]),details)
    for mode in ('all','ahead','forward'):
        focus=[r for r in stat if mode=='all'or r[mode]]
        print(mode,len(focus),tallies(focus))
if __name__=='__main__':run('--live'in sys.argv)
