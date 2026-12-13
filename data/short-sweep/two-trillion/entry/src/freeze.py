"""Generate the fixed study roster and check the constructive entrances."""
import csv
import json
from collections import Counter
from pathlib import Path

data = Path('data')
seeds = {d['short']:d for d in json.loads((data/'entrances.json').read_text())}
roles = list(csv.DictReader((data/'design.csv').open()))
assert Counter(q['role'] for q in roles)=={'positive':15,'suffix_flip':165,'shortest_alternative':4}
assert len({r['word'] for r in roles})==184

def number(w):
    if w[-1]=='L':w=w.translate(str.maketrans('LR','RL'))
    return sum((z=='R')<<i for i,z in enumerate(w))

def prepared(w,s):
    tr=list(csv.DictReader((data/(s['short']+'.csv')).open()))
    x=y=0;h=s['heading'];m=len(w)
    x0,y0=int(tr[0]['x']),int(tr[0]['y'])
    before={(x,y):v%m for x,y,v in s['cells'] if v%m}
    board=before.copy();departures=set();turns=''
    for j,q in enumerate(tr):
        assert (x+x0,y+y0,h)==(int(q['x']),int(q['y']),int(q['incoming_heading']))
        z=board.get((x,y),0);departures.add((x,y))
        assert z==s['read_indices'][j]%m
        assert w[z]==s['short'][int(q['read'])]
        turns+=w[z];board[x,y]=(z+1)%m
        h=(h+(1 if w[z]=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    assert (x,y,h)==(s['dx'],s['dy'],s['heading'])
    assert len(turns)==s['period'] and turns not in (turns+turns)[1:-1]
    # Only occupied entries on either side can differ. Test their intersection
    # with the set of all forward reads support + k*(x,y), k >= 0.
    for u,v in set(before)|{(a-x,b-y)for a,b in board}:
        if any((u-a)%x==0 and (u-a)//x>=0 and (u-a)*y==(v-b)*x for a,b in departures):
            assert before.get((u,v),0)==board.get((u+x,v+y),0)
    return turns,len(before)

def generate():
    pool={a['word']:dict(word=a['word'],origin=a['origin'],panel=a['role'],pair='',arm='',limit=10**10)for a in roles}
    prefix=seeds['LRLRL']['prefix']
    for k in range(128):
        for arm in 'LR':
            w=prefix+arm+format(k,'07b').translate(str.maketrans('01','LR'))
            r=pool.setdefault(w,dict(word=w,origin='LRLRL',panel='',limit=10**9))
            assert r['origin']=='LRLRL'
            r.update(pair=k,arm=arm)
    for w,z in pool.items():
        assert w not in (w*2)[1:-1]
        turns,size=prepared(w,seeds[z['origin']])
        yield dict(word=w,number=number(w),origin=z['origin'],panel=z['panel'],pair=z['pair'],arm=z['arm'],limit=z['limit'],prepared_nonzero=size,period=len(turns),turns=turns)

def write():
    roster=list(generate())
    with (data/'roster.csv').open('w') as f:
        writer=csv.DictWriter(f,fieldnames=roster[0].keys(),lineterminator='\n')
        writer.writeheader();writer.writerows(roster)
    print('Distinct words',len(roster),'overlap',sum(bool(z['panel'] and z['arm'])for z in roster))
    print(Counter(z['origin']for z in roster),Counter(z['prepared_nonzero']for z in roster))

if __name__=='__main__':write()
