"""Predict first losses before the opening write, using the pre-opening home circuit.
All indices count poses, headings included. Zero means no loss before home.
"""
def index(p):
    x,y,h=p
    return (y+76)*132+x+55

def duration(d,L,i,Q):
    # The fresh segment enters in this order. Use only the pre-write board.
    segment=Q[1:]+Q[:1]
    due={};counts={index(L[i]):1};busy=set()
    for dt,p in enumerate(L[i+1:],1):
        j=index(p);n=counts.get(j,0)
        if j in due:busy.add(j)
        if (d[j]+n)%10 in (0,4):due[j]=(dt,p)
        counts[j]=n+1
    # A later visit after a turn change invalidates the fixed-suffix argument.
    if busy:return dict(supported=0,exceptions=sorted(busy))
    best=None;breaks=[];start=i+1
    for a,p in enumerate(L[:start]+segment):
        if a>=start:
            delay=best[0] if best else 0
            if not breaks or delay!=breaks[-1][1]:
                breaks.append([a-start,delay,list(best[1]) if best else [],best[2] if best else -1])
        pair=due.get(index(p))
        if pair and (not best or pair[0]<best[0]):best=(pair[0],pair[1],a)
    return dict(supported=1,remaining=len(L)-i-1,breaks=breaks)

