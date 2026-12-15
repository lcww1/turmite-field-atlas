"""Reconstruct all three exact onsets using physical pre-departure codes."""
from future import *
def backwards(base,tail):
    a,code=read_corner(base)
    x,y,h=a['head']
    future=[(int(r['x']),int(r['y']),int(r['incoming']),int(r['read']))for r in csv.DictReader((base/'detected-cycle.csv').open())]
    assert len(future)==P
    last={};obs=[]
    for q,z in enumerate(reversed(tail),1):
        t=T-q
        x-=X[h];y-=Y[h]
        c=z%8;h=(h+(1 if W[c]=='L'else -1))%4
        j=(-q)%P
        xx,yy,hh,cc=future[j]
        future[j]=(x,y,h,c)
        good=(x+8==xx and y-8==yy)
        for what,agrees in [('full',good and h==hh and c==cc),('pose',good and h==hh),('path',good)]:
            if not agrees and what not in last:
                last[what]=t+1
                obs.append(dict(test=what,first=t+1,failure=t,x=x,y=y,heading=h,read=c,other=t+P,tx=xx,ty=yy,th=hh,tc=cc))
        if not good:
            assert len(last)==3
            return last,obs,(x,y,h)
    raise RuntimeError('insufficient recorded tail')
def derive(base,file,dest):
    tail=file.read_bytes()
    assert len(tail)==1<<25
    times,obs,state=backwards(base,tail)
    print('Earliest clocks',times,'start',state,flush=True)
    print(obs,flush=True)
    start=times['path']-1
    body=tail[start-T:]
    assert len(body)==T-start
    (dest/'approach.zlib').write_bytes(zlib.compress(body,9))
    save(dest/'onsets.csv',obs)
    recount(base,body,times,state,dest)
def recount(base,body,times,state,dest):
    info,code=read_corner(base)
    x,y,h=state
    start=T-len(body);begin=times['full']-start
    first={};after={};gen=set();record=[]
    assert len(body)>begin+2*P
    for i,z in enumerate(body):
        if i<begin+P*2:
            record.append(dict(t=start+i,x=x,y=y,heading=h,code=z,read=z%8,turn=W[z%8]))
        if begin<=i<begin+P:gen.add((x,y))
        if (x,y)in after:assert after[x,y]==z
        else:first[x,y]=z
        after[x,y]=(z%8)+1
        x,y,h=move(x,y,h,z)
    assert [x,y,h]==info['head']
    assert set(after)==set(first)
    for (x,y),z in after.items():
        if x>=info['corner'][0]and y<=info['corner'][3]:assert code(x,y)==z
    initial={z:b for z,b in first.items()if b}
    prior=sum(z==0 for z in first.values())
    rays={}
    for x,y in gen:
        tag,q=coordinates(x,y)
        rays[tag]=min(rays.get(tag,q),q)
    n=0
    for (height,res),q in rays.items():
        while True:
            x=q*8+res;y=height-x
            if x>19728 or y< -31748:break
            if (x,y)not in first:
                left=code(x,y)
                if left:initial[x,y]=left
            n+=1
            q+=1
    assert len(rays)==196
    save(dest/'approach-periods.csv',record)
    print('Distinct approach departures',len(first),'virgin',prior,'initially visited',len(initial),'all future ray sites in old box',n)
    compact=dict(clock=start,head=state,departed=info['departed']-prior,onsets=times,raw_bytes=len(body),
                 raw_sha256=hashlib.sha256(body).hexdigest(),visits_in_future_rectangle=n,cells=[[x,y,c]for (x,y),c in sorted(initial.items())])
    (dest/'entrance.json').write_text(json.dumps(compact,indent=1)+'\n')
if __name__=='__main__':
    assert __debug__
    derive(*map(Path,sys.argv[1:]))
