"""Keep the target and vary the prescribed inlet order by up to two relocations."""
from filter import *
def neighbours(s):
    for i,c in enumerate(s):
        if c not in 'FG' or i and s[i-1]==c:continue
        t=s[:i]+s[i+1:]
        for j in range(len(s)):
            if j and t[j-1]==c:continue
            z=t[:j]+c+t[j:]
            if z!=s:yield z
with open('repairs.csv','w',newline='') as f:
    tab=csv.writer(f,lineterminator='\n')
    tab.writerow(['n','bits','moves','new_strings','target_preserved','pass','example'])
    for n in [5,6,7,8,9,10]:
        test=engine(n)
        d=(0,0,0)
        goal=returns.approach.history(n,d)
        for bits in ['01','11']:
            seed,_=returns.schedule(n,d,bits,plans)
            frontier=[seed]
            seen={seed}
            for k in (1,2):
                if k==2 and n not in (5,10):break
                old=len(seen)
                new=[]
                ok=[]
                cache={}
                for y in frontier:
                    for s in neighbours(y):
                        if s in seen:continue
                        seen.add(s)
                        try:h,r=boundary.simulate(n,s)
                        except ValueError:continue
                        if h!=goal:continue
                        new.append(s)
                        z='.'+translate(r)
                        if z not in cache:cache[z]=test(z)[1]
                        if cache[z]:ok.append(s)
                tab.writerow([n,bits,k,len(seen)-old,len(new),len(ok),next(iter(ok),'')])
                f.flush()
                frontier=new
