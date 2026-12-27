"""Forward comparison fixed in notes/radius-plan.md before 45.60 trillion."""
from wait47 import *
from itertools import combinations
LOW=A+60*gap
HIGH=B-LIMIT
def tally(rows,era):
    data=dict(era=era,loops=len(rows),events=sum(r['wait']!=''for r in rows),pairs=0,
              overlap=0,both_censored=0,time_tie=0,scored=0)
    for name in ('radius','turns','price','size'):
        for end in ('earlier','later','tie'):data[name+'_'+end]=0
    for cls in ('radius_only','price_only','both_correct','both_wrong','either_tied'):data[cls]=0
    for r,s in combinations(rows,2):
        data['pairs']+=1
        if abs(r['start']-s['start'])<LIMIT:data['overlap']+=1;continue
        if s['wait']==r['wait']=='':
            data['both_censored']+=1;continue
        if r['wait']==s['wait']:
            data['time_tie']+=1;continue
        if r['wait']==''or (s['wait']!=''and s['wait']<r['wait']):r,s=s,r
        data['scored']+=1
        for name in ('radius','turns','price','size'):
            v=(s[name]-r[name])*(-1 if name=='size'else 1)
            data[name+('_earlier'if v>0 else '_later'if v<0 else '_tie')]+=1
        if s['radius']==r['radius']or s['price']==r['price']:data['either_tied']+=1
        else:
            a=r['radius']<s['radius'];b=r['price']<s['price']
            data[['both_wrong','radius_only','price_only','both_correct'][int(a)+2*int(b)]]+=1
    check(data['pairs']==sum(data[k]for k in ['overlap','both_censored','time_tie','scored']))
    print(era,len(rows),'loops',data['scored'],'ordered pairs. Radius only / price only / both correct / both wrong / tied',
        [data[k]for k in ['radius_only','price_only','both_correct','both_wrong','either_tied']])
    return data
def history():
    past=[{k:(v if k=='era' or v=='' else int(v))for k,v in r.items()}for r in parse(P/'reference/radius-45.csv')]
    return [tally([q for q in past if q['era']==str(j)],str(j))for j in range(40,45)]
def main(choices):
    log=(P/'notes/radius-start.txt').read_text().splitlines()
    check(sha((P/'notes/radius-plan.md').read_bytes())==log[1].split()[0]and int(log[2].split(',')[1])<LOW)
    check(int(log[3].split()[0])<LOW and all(int(q.split()[1])<LOW for q in log[4:]))
    trial={int(q['opening']):q for q in parse(out/'paired46.csv')}
    rows=[]
    for obs in parse(out/'waiting46.csv'):
        t=int(obs['close']);u=int(obs['opening'])
        if not LOW<=t<=HIGH:continue
        lag=int(obs['wait'])if obs['wait']else LIMIT
        orbit=choices[u][0][4];g=trial[u]
        check(int(obs['price_min'])==int(g['visits_actual']))
        rows.append(dict(era='45.60-45.90',opening=u,start=t,radius=min(max(abs(x),y,-1-y)for x,y,h in orbit),
            size=len(orbit),turns=int(g['turns_actual']),price=int(g['visits_actual']),wait=lag if lag<LIMIT else ''))
    save('forwardRadius',['era','opening','start','radius','size','turns','price','wait'],rows)
    result=history()+[tally(rows,'45.60-45.90')]
    save('radiusTest',list(result[0]),result)
if __name__=='__main__':history()
