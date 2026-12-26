"""Score the separate second-half test without fitting parameters."""
from cohort44 import *
from corner44 import square
import ast
from guards import build
from observe import records
from axis import cuts,R
from walk21 import digitfield
from paths31 import chains
from plan30 import cost
from discount import improve

MID=A+50*gap
def main():
    spec=(P/'forecasts/second-half-start.txt').read_text().splitlines()
    check(int(spec[1].split(',')[1])<MID)
    for s,n in zip(spec[2:],['advance44','connection44','reads44'],strict=True):
        check(json.loads(s)['call']['checkpoint']<MID and s in (P/f'forecasts/{n}.jsonl').read_text().splitlines())
    summary=[]
    action=parse(out/'span44.csv')
    local=parse(out/'corners44.csv')
    check([z['opening']for z in local]==[z['opening']for z in action])
    for u,v in [(A,MID),(MID,B),(A,B)]:
        rows=[r for r in local if u<=int(r['opening'])<v]
        tests=[r for r in action if u<=int(r['opening'])<v]
        c=Counter((int(r['square']),int(r['two_plus_four']))for r in rows)
        sums={k:sum(int(r[k])for r in tests)for k in ('size','unbroken','back','at_home','outer','outer_live','outer_back','outer_close')}
        summary.append(dict(start=u,stop=v,openings=len(rows),homes=len({r['home']for r in tests}),
            full=sum(r['size']==r['unbroken'] for r in tests),
            partial=sum(0<int(r['unbroken'])<int(r['size'])for r in tests),
            zero=sum(r['unbroken']=='0'for r in tests),
            regained=sum(int(r['back'])>0 for r in tests),
            total_two=sum(int(r['two'])for r in rows),
            tp=c[1,1],fp=c[1,0],fn=c[0,1],tn=c[0,0],**sums))
    save('halves',list(summary[0]),summary)
    for r in summary:print(r)
    q=list(records("report/raw/walk"))[-1];check(q['t']==B)
    t,f=cuts(R,q);d=digitfield(f)
    G=build(d,False,27,[(-46,7,1),Q['east']])
    L=ring(d,Q['east'])
    print('Final eastern orbit',t,len(L),'attached',H in L,'guard',len(G['loops']),len(G['guard']),len(G['ports']),G['failed'])
    if not (set(L)<=G['guard'] and not G['failed'] and not G['outside']):return
    spec={idx(v):(v[2],d[idx(v)],cost[d[idx(v)]])for v in G['ports']}
    check(len(spec)==len(G['ports']))
    test=chains(spec)
    limits={r['pose']:r for r in improve(q,False,27,[(-46,7,1),Q['east']])}
    def label(j):return j%132-55,j//132-76,spec[j][0]
    cand=[]
    for p in G['ports']:
        if opposite(p)not in L:continue
        j=idx(p);z=d[j]
        paths=[(a,w)for a,w in zip(test['paths'],test['winners'])if j in a]
        lead=label(paths[0][1])if paths else ''
        g=d.copy();c=4 if 1<=z<=4 else 0;g[j]=c
        ok,key,cols=square(g,p)
        physical=step(g,p,True)
        v=p;route=[]
        for _ in range(len(L)):
            v=step(g,v);route.append(v)
            if v==Q['east']:break
        check(v==Q['east'])
        cand.append(dict(home=t,pose=p,initial=z,reads=' '.join(str((z+i)%10)for i in range((c-z)%10+1)),
                 bound=limits[p]['dynamic'],leader=lead,can_lead=int(p==lead),
                 physical=physical,frozen_steps=len(route),square_now=int(ok),digits=''.join(map(str,cols))))
    if cand:save('eastNext',list(cand[0]),cand)
    print('Possible first changes before any other switch in this guard family',[(r['pose'],r['bound'],r['reads'])for r in cand if r['can_lead']])
if __name__=='__main__':main()
