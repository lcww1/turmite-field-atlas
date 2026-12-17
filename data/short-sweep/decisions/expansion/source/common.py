"""Exact common-seed tests from the earlier cuts, including the whole retained prelude."""
from analysis import *

def check(ex,row,K,after):
    d=json.loads(Path('reduced',row['name']+'.json').read_text())
    counts={(x,y):c for x,y,c in d['cells']}
    assert max(counts.values())<=6
    w=row['word'];original=ex['word']
    assert pref(w,K)==pref(original,K)
    x=y=0;h=ex['north_in_frame'];old={}
    for t in range(ex['first'][0]):
        z=x,y
        a=old.get(z,0);old[z]=(a+1)%21
        if t==int(row['cut']):x0,y0,h0=x,y,h
        if t>=int(row['cut']):
            u,v=x-x0,y-y0
            for _ in range(h0):u,v=-v,u
            j=counts.get((u,v),0)
            assert w[j%len(w)]==original[a]
            counts[u,v]=j+1
        h=(h+(1 if original[a]=='R' else 3))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    assert [x,y,h]==ex['first'][1:]
    for u,v,c in d['cells']:
        for _ in range(h0):u,v=v,-u
        assert (x0+u,y0+v) in old
    for (x,y),r in after.items():
        u,v=x-x0,y-y0
        for _ in range(h0):u,v=-v,u
        c=counts.get((u,v),0)
        assert all(w[(c+j)%len(w)]==original[(old[x,y]+j)%21] for j in range(r))
        counts[u,v]=c+r
    # Sites outside the donor prelude are fresh through the cut and require at most K.
    R=max(K,max(counts.values()))
    return dict(name=row['name'],word=w,source=original,K=K,R=R,paint=row['paint'],prefix=pref(w,R))

def main():
    assert __debug__
    data=[]
    info={r['word']:int(r['K']) for r in rows('output/bounds.csv')}
    targets=rows('output/reduced.csv')+rows('output/twin.csv')
    for w in sorted({r['source'] for r in targets}):
        ex=json.loads(Path('inputs/polygons',w+'.json').read_text())
        forms,blocks,_,_=prepare(ex)
        rank,_,first,R=prelude(ex)
        _,after=touched(ex,forms,blocks,rank,first,R)
        for r in targets:
            if r['source']!=w:continue
            data.append(check(ex,r,info[w],after))
    assert len(data)==9 and max(r['R'] for r in data)==10
    for suff in ['3-20','3-17']:
        a,b=[json.loads(Path('reduced',w+'-'+suff+'.json').read_text())['cells'] for w in ('LLRLRRL','LLRLRRLL')]
        assert a==b
    save('output/common.csv',data)
if __name__=='__main__':main()
