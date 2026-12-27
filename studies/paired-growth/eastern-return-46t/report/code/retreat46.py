"""Exploratory analysis of the 20 failed eastern approaches."""
from wait46 import *
import eastern46
def compare(frames):
    rows=[]
    summary,events=eastern46.run(frames)
    for i,((u,k,d),(t,j,b))in enumerate(zip(frames,frames[1:]),1):
        if i>20:break
        rec,_,f,orbit,steps=eastern46.trace(u,k,d,set())
        check(H not in orbit and orbit==ring(b,eastern46.Z))
        start=rec['end'];target=next(r for r in events if r[0]>=t and r[1]=='join')
        hit=tuple(target[2:5])
        check(hit not in orbit and opposite(hit)in orbit)
        distances=approach(f,orbit)
        charge=counts(f,distances,hit)
        turns=price45.search(f,set(orbit),False)
        check(charge['price_min']==price45.search(f,set(orbit),True))
        rows.append(dict(trip=i,close=start,after=len(orbit),radius=rec['radius_after'],
            next_trip=t,trip_gap=j-k,wait=target[0]-start,next_pose=hit,
            next_digit=target[5],turns=turns,**charge))
    return rows
def describe(rows):
    for key in ('radius','after','turns','price_min'):
        pos=neg=tie=0
        for i,x in enumerate(rows):
            for y in rows[i+1:]:
                val=(x[key]-y[key])*(x['wait']-y['wait'])
                pos+=val>0;neg+=val<0;tie+=val==0
        print(key,'concordant, discordant, tied',pos,neg,tie)
    print('Predicted entrances',sum(r['price_hit']for r in rows),sum(r['price_ties']==1 and r['price_hit']for r in rows))
def main():
    frames=list(iter_unpack('<QQ20064s',decompress((P/'examples/eastern46.gz').read_bytes())))
    rows=compare(frames)
    save('retreat',list(rows[0]),rows);describe(rows)
if __name__=='__main__':main()
