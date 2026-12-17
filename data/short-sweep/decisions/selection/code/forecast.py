"""Historical orders and prospectively locked rank predictions. No test labels."""
from pathlib import Path
from collections import defaultdict
import csv,hashlib,sys,math
import numpy as np

def read(name):
    with open(name) as f:return list(csv.DictReader(f))

def order_table():
    inp=Path("inputs/turns.csv")
    if not inp.exists():
        source=Path(sys.argv[1])
        with inp.open("w",newline='') as f:
            z=csv.writer(f,lineterminator='\n')
            z.writerow(['id','order'])
            for r in read("inputs/orders.csv"):
                w=r['observed_rules'].split()[0]
                s=(source/('tests' if len(w)==19 else 'twenty/tests')/(w+'.proof')).read_text().splitlines()[2]
                z.writerow([r['order_sha256'],min(s[j:]+s[:j] for j in range(len(s)))])
    turns={r['id']:r['order'] for r in read(inp)}
    data={}
    for r in read('inputs/orders.csv'):
        key=r['order_sha256']
        s=turns[key];p=len(s)
        assert hashlib.sha256(s.encode()).hexdigest()==key and p==int(r['period'])
        x=y=h=0
        places=[]
        for c in s:
            places.append((x,y))
            h=(h+(1 if c=='R' else -1))%4
            x+=(0,1,0,-1)[h]
            y+=(1,0,-1,0)[h]
        dx,dy=x,y
        assert dx and h==0
        lines=defaultdict(list)
        for i,(x,y) in enumerate(places):
            q=x//dx
            lines[x-dx*q,y-dy*q].append((i-q*p,s[i]))
        assert max(map(len,lines.values()))==len(r['required_prefix'])<21
        # Count the cells whose visit histories straddle each possible seed cut.
        cut=np.arange(p,dtype=np.int64)-1
        cost=cut*0
        age=0
        for entries in lines.values():
            line=sorted(entries)
            assert r['required_prefix'].startswith(''.join(c for _,c in line))
            if len(line)>1:
                cost+=(cut-line[0][0])//p-(cut-line[-1][0])//p
                age=max(age,max(b[0]-a[0] for a,b in zip(line,line[1:])))
        assert age==int(r['max_nonzero_read_lag'])
        data[key]=dict(prefix=r['required_prefix'],turns=s,period=p,lag=age,paint=int(cost.min()),freq=int(r['observed_from_blank']))
    assert len(data)==44
    return data

def landmarks(w):
    x=y=h=0
    a={}
    hist=''
    for t in range(65536):
        c=a.get((x,y),0)
        a[x,y]=(c+1)%len(w)
        h=(h+(1 if w[c]=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
        hist=(hist+w[c])[-64:]
        if t+1 in (4096,65536):
            # From the landmark only, project at most 64 reads up to first
            # exit from a 17 x 17 square around the current site.
            pred=''
            u,v,j=x,y,h
            b={}
            for _ in range(64):
                if max(abs(u-x),abs(v-y))>8:break
                c=b.get((u,v),a.get((u,v),0))
                b[u,v]=(c+1)%len(w)
                pred+=w[c]
                j=(j+(1 if w[c]=='R' else -1))%4
                u+=(0,1,0,-1)[j];v+=(1,0,-1,0)[j]
            yield (t+1,hist,pred)

def fit(u,v,s):
    # Contiguous agreement across the landmark, both sides required, with
    # unknown cyclic phase. No use of the actual future.
    block=s*3
    best=0
    for i in range(len(s),2*len(s)):
        if block[i]!=v[0] or block[i-1]!=u[-1]:continue
        a=b=1
        while a<len(u) and block[i-a-1]==u[-a-1]:a+=1
        while b<len(v) and block[i+b]==v[b]:b+=1
        best=max(best,a+b)
    return best

def run():
    inventory=order_table()
    with open('plans/properties.csv','w',newline='') as out:
        z=csv.writer(out,lineterminator='\n')
        z.writerow(['key','K','period','lag','exact_paint','frequency'])
        for k,r in inventory.items():z.writerow([k,len(r['prefix']),r['period'],r['lag'],r['paint'],r['freq']])
    with open('plans/forecasts.csv','w',newline='') as out,open('plans/landmarks.csv','w',newline='') as marked:
        tab=csv.writer(out,lineterminator='\n')
        tab.writerow(['word','time','key','fit','frequency','period','lag','paint','joint','local'])
        meta=csv.writer(marked,lineterminator='\n')
        meta.writerow(['word','time','past','projection'])
        for row in read('plans/cases.csv'):
            w=row['word']
            for t,u,v in landmarks(w):
                meta.writerow([w,t,u,v])
                scored={}
                for key,prop in inventory.items():
                    if not w.startswith(prop['prefix']):continue
                    f=fit(u,v,prop['turns'])
                    weight=(1+prop['freq'])**2/(prop['lag']*(1+prop['paint']))
                    scored[key]=[f,prop['freq'],-prop['period'],-prop['lag'],-prop['paint'],weight,weight*2**(max(0,f-16)/4)]
                ranks=[{k:j+1 for j,k in enumerate(sorted(scored,key=lambda k:(-scored[k][col],k)))} for col in range(1,7)]
                for k,values in scored.items():tab.writerow([w,t,k,values[0],*[a[k] for a in ranks]])
if __name__=='__main__':run()
