"""Exploratory edits that preserve the original prescribed turns.
No record after the first natural switch is used by an edited clock.
"""
from wait46 import *
def changed_digit(d,mode):
    if mode=='ready':return 4 if 1<=d<=4 else 0
    if mode=='one':return (d+1)%10 if d not in (0,4)else d
    if mode=='hold':return d
    raise ValueError(mode)
def predict(f,touches,mode):
    edits={};seen=Counter()
    for t,u,p,c,j,quota in touches:
        i=idx(p);z=f[i]
        target=changed_digit(z,mode)
        check((1<=z<=4)==(1<=target<=4))
        if i not in edits:edits[i]=target
        value=edits[i];seen[i]+=1
        check(j==seen[i]and PRICE[z]==quota)
        if value in (0,4):return t,p,value
        edits[i]=(value+1)%10
    return None
def effects(choices,paths):
    rows=[]
    for clock,items in sorted(paths.items()):
        event,g=choices[clock];rec,_,_,old,orbit,f,end=event
        row=dict(opening=clock,close=end,total_exposure=B-end,natural='',winner='',ready='',one='',one_site='',
            saved='',different='',prepared_digit='',final_gap='',first_fraction='',local_needed='')
        answer=predict(f,items,'hold')
        if answer:
            t,u,p,c,j,quota=items[-1]
            check(answer==(t,p,c))
            visits=[s for s,_,v,*_ in items if v==p]
            ready=visits[-2]+1 if j>1 else end
            row.update(natural=t-end,winner=p,prepared_digit=f[idx(p)],final_gap=t-ready,local_needed=int(j>1))
            if t>end:row['first_fraction']=round((items[0][0]-end)/(t-end),7)
        else:check(not iswin(items))
        if items:
            first=predict(f,items,'ready')
            check(first and first[0]==items[0][0])
            row['ready']=first[0]-end
        earlier=predict(f,items,'one')
        if earlier:
            row.update(one=earlier[0]-end,one_site=earlier[1])
            if answer:
                row.update(saved=answer[0]-earlier[0],different=int(earlier[1]!=answer[1]))
                check(row['saved']>=0 and row['ready']<=row['one'])
        else:check(not answer)
        rows.append(row)
    return rows
def main(choices):
    paths=touches(choices,dict(ledger(P/'raw/walk.outer')))
    rows=effects(choices,paths)
    wait=parse(out/'waiting46.csv')
    for a,b in zip(rows,wait,strict=True):
        for x,y in [('opening','opening'),('natural','wait'),('ready','first'),('winner','winner'),('final_gap','last_gap')]:
            check(str(a[x])==b[y],x,a,b)
    save('edits',list(rows[0]),rows)
    completed=[r for r in rows if r['natural']!='']
    print('Same turns, one step closer',len(completed),'resolved',
        sum(r['saved']>0 for r in completed),'earlier',sum(r['different']for r in completed),'new site',
        sum(r['one']!=''and r['natural']==''for r in rows),'resolved before censoring')
    print('Earliest possible switch equals actual',sum(r['natural']==r['ready']for r in completed))
    return rows

