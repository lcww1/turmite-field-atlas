"""Descriptive follow-up. Follow each retained orbit without assuming a return.
Censor unobservable or unfinished intervals. The first turn-changing departure
on a detached loop identifies a join. A departure at an original pose is
separately recorded. Count repeats only on the same ordered orbit.
"""
from test47 import *
from bisect import bisect_left
def first_after(index,items,u):
    events=[]
    for p in items:
        arr=index.get(p,[])
        i=bisect_left(arr,(u,))
        if i<len(arr):events.append(arr[i])
    return min(events,default=None)

def compare_followups(choices,records,stop=B):
    cells={p[:2]for event,g in choices.values()for p in event[4]}
    moves=defaultdict(list);turns=defaultdict(list)
    for u,part in records:
        for t,x,y,h,c in part:
            if (x,y) not in cells:continue
            moves[(x,y,h)].append((t,u,c))
            if c in (0,4):turns[(x,y)].append((t,u,x,y,h,c))
    # Independent choice-of-clock comparisons. Before first contact the
    # home cycle cannot contain any member of the still-detached orbit.
    rows=[]
    for clock,(event,g)in sorted(choices.items()):
        r,d,b,old,new,f,end=event
        row=dict(opening=clock,home=r['home'],close=end,old_size=len(old),new_size=len(new),
                 horizon=stop-end,tracked=0,next_switch='',next_pose='',wait='',arrival='',
                 delivery_wait='',repeated='',next_size='')
        if all(map(outer,new)):
            row['tracked']=1
            j=first_after(turns,{p[:2] for p in new},end)
            h=first_after(moves,old,end)
            if j:
                t,u,x,y,k,c=j
                check((x,y,k)not in new and (x,y,k^2)in new and t>=end)
                row.update(next_switch=t,next_pose=(x,y,k),wait=t-end,repeated=0)
                if h:
                    check(h[0]>t and h[1]>u)
                    row.update(arrival=h[0],delivery_wait=h[0]-end)
                if t in choices:
                    nxt=choices[t][0]
                    i=new.index(nxt[3][0])
                    check(new[i:]+new[:i]==nxt[3])
                    row.update(repeated=1,next_size=len(nxt[4]))
            else:check(h is None)
        rows.append(row)
    return rows

def main(choices):
    rows=compare_followups(choices,ledger(P/'raw/walk.outer'))
    if rows:save('followups',list(rows[0]),rows)
    matched=[r for r in rows if r['repeated']==1]
    print('Tracked',sum(r['tracked']for r in rows),'reconnected',sum(r['wait']!=''for r in rows),
        'visited',sum(r['arrival']!=''for r in rows),'matched consecutive growths',len(matched))
    print('Repeated examples',[(r['opening'],r['next_switch'],r['old_size'],r['new_size'],r['next_size'])for r in matched][:4])
    return rows
