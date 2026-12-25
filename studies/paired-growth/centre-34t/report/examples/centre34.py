"""Direct trace of the first opening, the last failed trip and the first hit.
Read the small fixture only. No compilation or internet access."""
from pathlib import Path
import hashlib,json
from links32 import H,cycle,check
from passage34 import site,step,C,W
Q={'centre':C,'western':W,'marker':(48,10,0)}
def replay():
    packets=json.loads(Path(__file__).with_suffix('.json').read_text())
    expected=[]
    digest=lambda d:hashlib.sha256(d).hexdigest()
    previous=None
    for packet in packets:
        call=packet['call']
        u=call['home'];t=u
        d=bytearray(map(int,''.join(packet['digits']))) if 'digits'in packet else previous
        check(len(d)==20064 and digest(d)==call['before'])
        current=set(cycle(d,H));p=H
        events=[]
        while True:
            k=site(p);v=d[k]
            for name,q in Q.items():
                if q==p:events.append([name,t,'read',list(p),v])
            d[k]=(v+1)%10
            if v in (0,4):
                after=set(cycle(d,H))
                for name,q in Q.items():
                    if (q in current)!=(q in after):
                        events.append([name,t,'join' if q in after else 'cut',list(p),v])
                current=after
            h=(p[2]+(3 if 1<=v<=4 else 1))%4
            p=step(p,h);t+=1
            check(t-u<=40128)
            if p==H:break
        check(t==call['end'] and digest(d)==call['after'])
        check([int(q in current)for q in Q.values()]==call['at_close'])
        check(sorted(events,key=lambda x:(x[1],x[0]))==call['events'])
        previous=d
        expected.append((u,t-u,[(e[0],e[1]-u,e[2],e[4])for e in events]))
    return expected
if __name__=='__main__':
    for trip in replay():print(trip)
