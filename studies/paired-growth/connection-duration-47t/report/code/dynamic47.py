"""Independent incremental check of individual target losses on natural opening boards."""
from cohort47 import *
from branches47 import update
def run(boards):
    for t,k,d in boards:
        b=bytearray(d);p=H
        for u in range(t,t+40128):
            c=b[idx(p)];loop=[]
            if eligible(p) and c in (0,4):
                Q=ring(b,opposite(p))
                if H not in Q:loop=Q[1:]+Q[:1]
            p=step(b,p,True)
            if loop:
                cuts=[];events=[];longest=0;queries=0
                for z in loop:
                    n,v,c,flips,changes=update(b.copy(),p,z)
                    cuts.append(n);events.extend(j[4]for j in changes)
                    longest=max(longest,len(changes));queries+=len(changes)
                yield dict(home=t,opening=u,size=len(cuts),profile=' '.join(map(str,cuts)),queries=queries,
                     inserts=events.count('insert'),shortcuts=events.count('shorten'),cuts=events.count('cut'),max_queries=longest)
            if p==H:break
        else:raise ValueError(t)
def main():
    import test47
    live='--live'in sys.argv
    if live:
        end=int(Path("work/scorelive.log").read_text().splitlines()[-1].split()[1])
        frames=(r for f in sorted(Path('work/span').glob('[0-9]*'))if int(f.name)<=end for r in iter_unpack('<QQ20064s',f.read_bytes()))
    else:frames=test47.stored()
    rows=list(run(frames))
    print('Incremental',len(rows),{k:sum(z[k]for z in rows)for k in ('size','queries','inserts','shortcuts','cuts')},'max',max(r['max_queries']for r in rows))
    if not live:
        for a,b in zip(rows,parse(out/'duration47.csv'),strict=True):
            check(a['opening']==int(b['opening']) and a['profile']==b['profile'])
        save('dynamic',list(rows[0]),rows)
if __name__=='__main__':main()
