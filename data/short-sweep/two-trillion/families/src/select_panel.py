"""Select only by word arithmetic, no outcome data."""
from collections import defaultdict
from hashlib import sha256
from itertools import product
import csv
import sys

def rank(w):
    return sha256(('20261213-turmite-phase-v1|'+w).encode()).hexdigest()

def normalized(w):
    if w[0]=='L':return w
    return w.translate(str.maketrans('LR','RL'))

def phases(w):
    return [normalized(w[k:]+w[:k]) for k in range(len(w))]

def gen():
    rows=[]
    for n in [11,12]:
        strata=defaultdict(set)
        for bits in product('LR',repeat=n):
            w=''.join(bits)
            if w in (w+w)[1:-1]:continue
            minority=min(w.count('L'),w.count('R'))
            edges=sum(v!=u for v,u in zip(w,w[1:]+w[:1]))
            strata[minority,edges].add(min(phases(w)))
        for m,runs in [(2,2),(2,4),(4,2),(4,6),(5,4),(5,8)]:
            choices=strata[m,runs]
            family=min(choices,key=rank)
            words=phases(family)
            assert len(set(words))==n
            for j,w in enumerate(sorted(words,key=rank),1):
                rows.append(dict(length=n,minority=m,runs=runs,choices=len(choices),family=family,
                                 rank=j,k=words.index(w),mirrored=int(family[words.index(w)]=='R'),word=w))
    return rows

if __name__=='__main__':
    rows=gen()
    writer=csv.DictWriter(sys.stdout,fieldnames=rows[0].keys(),lineterminator='\n')
    writer.writeheader();writer.writerows(rows)
