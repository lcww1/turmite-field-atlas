"""Opportunity and full fixed-inset outcomes. See earlier-plan.md for definitions."""
from pathlib import Path
import csv
import hashlib
import gzip
from collections import Counter
from crossing import FIT,END,DATA,events,training,save,classify
from projected import projected
from wide import read_sides,WORD

if not __debug__:raise SystemExit("Run with assertions enabled")

def witness(witness,folder):
    path=folder/(WORD+'.sides')
    A=read_sides(path)
    count=0
    for s,row in A.items():
        if s>=257:
            assert row[:10]==witness.predicted(s)
            count+=1
            if s%2==1:
                i=0 if s%4==1 else 7558
                seq=witness.seq[i:i+8]
                assert all(x>3 and y<0 for x,y,h,z in seq)
                assert row[10][:8]==''.join(str(z)for x,y,h,z in seq)
                if s+1 in A:
                    assert A[s+1][1]-row[1]==4*s-22
    # Explore the backwards continuation of the four affine marker formulae.
    from square import begin,area,rigid
    failed=[]
    for s in range(2,257):
        k,h=divmod(s-257,4)
        t,q,a,g,x,y,d,l,r,b,u=witness.ruler()[h]
        predicted=(s,begin(k)+t+k*q,*rigid(x,y,k,k),d,l-2*k,r+2*k,b-2*k,u+2*k,area(k)+a+k*g)
        if A[s][:10]!=predicted:failed.append((s,A[s][:10],predicted))
    assert failed[-1][0]==98 and failed[-1][1][1]==11996841 and failed[-1][2][1]==11996857
    assert max(s for s in range(3,257,2) if A[s+1][1]-A[s][1]!=4*s-22)==75
    assert max(s for s in range(3,257,2) if A[s][-1][:8]!=('00210013' if s%4==1 else '00230031'))==77
    assert A[77][-1][:8]=='00210014'
    print('First sides from 257 checked at',folder.name,count)
    return A

def score(base,dest,proof):
    early,late=base/'early',base/'late'
    for line in (DATA/'prediction-inputs.sha256').read_text().splitlines():
        value,name=line.split()
        source=(DATA if name=='predictions.csv' else early)/name
        assert hashlib.sha256(source.read_bytes()).hexdigest()==value
    plans,old_pairs=training(early)
    save(DATA/'predictions.csv',plans,check=True)
    assert len(plans)==4 and [p['inset'] for p in plans]==[28,83,'',37]
    opportunities=[]
    fixed=[]
    actual=[]
    scores=[]
    intervals=[]
    for plan in plans:
        w=plan['rule']
        d=plan['inset']
        early_events,leg,past=events(early,w,FIT)
        prev={q['side']:q for q in old_pairs if q['rule']==w}
        s=plan['side10']
        if w==WORD:
            u=witness(proof,early)
            v=witness(proof,late)
            assert u=={k:v[k] for k in u}
            times={key:value[1] for key,value in v.items()}
            pairs=[]
            for i in range(21,max(v)+1,2):
                gap=times.get(i+1,0)-times[i] if i+1 in times else ""
                a=(4*i-2-gap)//4 if gap else -1
                ok=bool(gap and 1<=a<i//2 and 4*i-4*a-2==gap)
                q=dict(rule=w,side=i,even=times[i-1],start=times[i],wait=times[i]-times[i-1],
                       gap=gap,inset=a if ok else "",joint=0,linked=0,streak=0)
                if i in prev:
                    assert all(prev[i][k]==v0 for k,v0 in q.items() if k in prev[i])
                else:
                    assert not d and i>1024
                pairs.append(q)
            final=max(v)
        else:
            new,_,fresh=events(late,w,END)
            assert all(fresh[t]==value for t,value in past.items())
            for i,e in early_events.items():
                f=new[i]
                assert all(getattr(f,k)==getattr(e,k)for k in 'x y h l r b u s t area pre2'.split())
                assert f.trace.startswith(e.trace)
            final=max(new)
            times={k:ev.t for k,ev in new.items()}
            pairs=classify(w,new)
            for q in pairs:
                i=q['side']
                if i in prev:
                    if prev[i]['gap']:assert q==prev[i]
                    else:assert not q['gap'] or q['start']+q['gap']>FIT
            actual.extend(pairs)
        assert s==max(k for k,v0 in times.items() if v0<=FIT)
        assert final==max(times)
        odd=s+1+(s%2)
        assert odd%2 and odd>=21
        first=times.get(odd)
        even=times.get(odd-1)
        follows=times.get(odd+1)
        opportunities.append(dict(rule=w,side10=s,target=odd,predecessor=even or '',
                                  reached=int(bool(first)),arrival=first or '',from_cutoff=(first or END)-FIT,
                                  whole_wait=(first or END)-even if even else '',wait_censored=int(not first),
                                  next_even=follows or '',crossing_duration=(follows or END)-first if first else '',
                                  crossing_censored=int(not follows) if first else ''))
        for bound,size in ((FIT,s),(END,final)):
            intervals.append(dict(rule=w,horizon=bound,last_side=size,last_time=times[size],
                                  open_type='crossing' if size%2 else 'wait',elapsed=bound-times[size],
                                  next_side=size+1))
        after=[q for q in pairs if q['start']>FIT]
        straddle=[q for q in pairs if q['start']<=FIT and q['gap'] and q['start']+q['gap']>FIT]
        closed=[q for q in after if q['gap']]
        obs=[q for q in closed if q['joint']]
        anytimed=[q for q in closed if q['inset']]
        assert len(after)==(final+1)//2-(s+1)//2
        assert len(closed)+len(straddle)==(final//2-s//2)
        attempts=[]
        if d:
            for q in after:
                details=projected(w,new,q,d)
                fixed.append(dict(rule=w,side=q['side'],even=q['even'],start=q['start'],wait=q['wait'],
                                  gap=q['gap'],full_other=int(q['joint'] and q['inset']!=d) if q['gap'] else '',
                                  **details))
                if q['gap']:attempts.append(details)
            assert len(attempts)==len(closed)
        continuation=0
        if d:
            for q in after:
                if (q['joint'] and q['linked'] and q['inset']==d and
                    q['side']==plan['last_side']+2*(continuation+1)):
                    continuation+=1
                else:break
        row=dict(rule=w,d=d,side10=s,side100=final,post_cut= len(after),closed=len(closed),
                 straddling=len(straddle),open_crossings=len(after)-len(closed),
                 timing_any=len(anytimed),joint_any=len(obs),
                 joint_other=sum(q['inset']!=d for q in obs) if d else '',
                 links=sum(q['linked'] for q in closed),continued=continuation if d else '')
        for k in 'duration ordered raw pose within_box field writes arrival hit'.split():
            row['fixed_'+k]=sum(q[k] for q in attempts) if d else ''
        if d:
            row['fixed_timing_only']=row['fixed_duration']-row['fixed_hit']
            assert row['fixed_hit']+row['joint_other']==len(obs)
        else:row['fixed_timing_only']=''
        scores.append(row)
        print(w,first,len(closed),len(anytimed),len(obs),row['fixed_duration'],row['fixed_hit'])
    save(dest/'opportunities.csv',opportunities)
    save(dest/'opportunity-censoring.csv',intervals)
    save(dest/'fixed-tests.csv',fixed)
    save(dest/'compact-pairs.csv',actual)
    save(dest/'crossings.csv',scores)
