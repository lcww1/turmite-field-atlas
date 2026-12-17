"""Physical test of the sharp blank prefix on all 37 schedules.
The simultaneous walkers use literal words and the actual north-facing origin.
"""
from analysis import rows,pref,save
def trajectory(w,T):
    x=y=h=0;grid={}
    yield x,y,h
    for _ in range(T):
        z=x,y
        a=grid.get(z,0)
        h=(h+(1 if w[a]=='R' else -1))%4
        grid[z]=(a+1)%len(w)
        if h%2:x+=2-h
        else:y+=1-h
        yield x,y,h

def test(row,frame):
    w=row['word'];M=int(row['M'])
    assert M==int(row['prelude_peak'])
    t=int(row['earliest_rank_M_minus_one'])
    assert t<int(row['prelude'])
    p=pref(w,M)
    # Make a genuine change immediately after the required prefix.
    other=lambda c:'L' if c=='R' else 'R'
    ok=p+other(w[M%len(w)])
    fail=p[:-1]+other(p[-1])+ok[-1]
    assert not pref(w,len(ok))==ok
    walks=[trajectory(rule,t+1) for rule in [w,ok,fail]]
    for i,(r,q,b) in enumerate(zip(*walks)):
        assert r==q
        if i<=t:assert r==b
        if i==t:
            x,y=int(row['frame_x']),int(row['frame_y'])
            for _ in range(frame):x,y=-y,x
            assert (x,y)==r[:2]
            h=r[2]
    assert i==t+1 and r[:2]!=b[:2]
    return dict(word=w,M=M,critical_clock=t,read_x=x,read_y=y,heading=h,
                next_x=r[0],next_y=r[1],other_x=b[0],other_y=b[1],
                required_prefix=p,kept=ok,flipped=fail)
if __name__=='__main__':
    assert __debug__
    frames={r['rule']:int(r['rotated_north']) for r in rows('inputs/verified.csv')}
    out=[test(r,frames[r['word']]) for r in rows('output/bounds.csv')]
    save('output/flips.csv',out)
    assert len(out)==37
    print('37 physical controls. All kept variants agree through the control interval. Flipping decision M changes the next position at the predicted clock for each.')
    short=min(out,key=lambda z:z['M'])
    print('Smallest case',short)
