"""Check the even-script boundaries directly, including diagnostic first exits."""
if not __debug__: raise RuntimeError('Enable assertions')
turn='LLRLRRLLLRLLLLLLLLL'
def run(start,k,branch):
    grid={(x,y):v for y,row in [(-2,[start,6,5,4]),(-3,[10,8,5,4])] for x,v in enumerate(row,-7)}
    trips=[(-7,-2,1,-7,-1,0,1)]*k+[(-6,-2,2,-6,-4,2,4),(-5,-3,0,-5,-1,0,12)]
    if branch:
        trips+=[(-6,-2,2,-5,-1,0,2)]*2+[(-6,-2,2,-4,-4,2,4)]
    else:trips+=[(-4,-2,2,-4,-4,2,4)]
    for i,(x,y,h,u,v,a,n) in enumerate(trips):
        j=0
        while (x,y) in grid:
            old=grid[x,y]
            grid[x,y]=(old+1)%19
            h=(h+(1 if turn[old]=='R' else -1))%4
            x+=(0,1,0,-1)[h]
            y+=(1,0,-1,0)[h]
            j+=1
            assert j<1000
        if (x,y,h,j)!=(u,v,a,n):return i,x,y,h,j
    assert [grid[i,-2] for i in (-6,-5,-4)]==([13,10,4] if branch else [10,8,5])
    assert [grid[i,-3] for i in (-6,-5,-4)]==[12,8,5]

for start in (10,11):
    bound=19-start
    for k in range(bound+1):
        for branch in (False,True):
            assert run(start,k,branch) is None
    for j in (1,2,3):
        k=bound+j
        s=run(start,k,False)
        assert s==run(start,k,True)
        if j<3:assert s==(k+1,-7,-1,0,12-4*j)
        else:assert s[0]==k-1
        print('Start',start,'k',k,'first failing call (zero-based), x, y, heading, steps',*s)
