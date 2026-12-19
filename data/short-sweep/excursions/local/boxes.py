#!/usr/bin/env python3
"""Upper bounds on the length of a prefix with all departures in a square."""
import csv
import sys
from functools import lru_cache


@lru_cache(None)
def tails(w, bad, blank):
    """Maximum residual length for each residual allowance of bad turns."""
    n = len(w)
    phases = [0] if blank else range(n)
    return tuple(max(k for k in range(n)
                     if any((w+w)[p:p+k].count(bad) <= q for p in phases))
                 for q in range(w.count(bad)))


def inverse(w, bad, q, blank):
    periods, rest = divmod(q, w.count(bad))
    return periods * len(w) + tails(w,bad,blank)[rest]


def bounds(w, radius, blank, closed):
    """Site and edge capacities. Start at origin facing north."""
    caps = {}
    north = []
    for sx in (-1,1):
        for sy in (-1,1):
            edges = {}
            for i in range(radius,-1,-1):
                for j in range(radius,-1,-1):
                    if not closed and not (i or j) and sy < 0:
                        # Do not count the virtual initial edge as outward.
                        continue
                    p = (sx*i, sy*j)
                    bad = 'R' if ((i+j)%2 == 0) == (sx == sy) else 'L'
                    h = edges.get((i+1,j), (0,0))[0]
                    v = edges.get((i,j+1), (0,0))[1]
                    k = inverse(w, bad, h+v+int(not closed), blank)
                    edges[i,j] = (k-h,k-v)
                    caps[p] = min(caps.get(p,k), k)
                    if closed and not (i or j):
                        north.append(k-v if sy == 1 else v)
    return sum(caps.values()), min(north,default=None)


def main():
    with open('cases.txt') as file:
        words = [line.split()[0] for line in file]
    out = csv.writer(sys.stdout, lineterminator='\n')
    out.writerow(['rule','radius','arbitrary_moves','blank_moves',
                  'arbitrary_closed_moves','blank_closed_moves',
                  'arbitrary_closed_north','blank_closed_north'])
    for w in words:
        for radius in range(0,11):
            a = bounds(w,radius,False,False)[0]
            b = bounds(w,radius,True,False)[0]
            c, cn = bounds(w,radius,False,True)
            d, dn = bounds(w,radius,True,True)
            if min(a,b,c,d,cn,dn) < 0 or not (a >= b >= d and a >= c >= d and cn >= dn):
                raise ValueError('capacity inconsistency')
            out.writerow([w,radius,a,b,c,d,cn,dn])


if __name__ == '__main__':
    main()
