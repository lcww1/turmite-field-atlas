#!/usr/bin/env python3
"""Lengthen selected returning excursions while fixing a square around the origin."""
import csv
import sys
from collections import Counter
from check import advance

# Blank north times used to specify the original finite completion.
ORIGIN = {
    'LLLRR': 120500, 'LLRRL': 100916, 'LLRRR': 99864, 'LRRLL': 24812, 'LRRRL': 60376,
    'LRL': 61936, 'LRR': 74340, 'LRLL': 143792, 'LRRR': 145284,
    'LLRR': 124796, 'LRRLRLLR': 12368,
}
STARTS = {
    'LLLRR': 184296, 'LLRRL': 99188, 'LLRRR': 89244, 'LRRLL': 80860, 'LRRRL': 140884,
    'LRL': 166656, 'LRR': 169368, 'LRLL': 143792, 'LRRR': 165056,
    'LLRR': 190132, 'LRRLRLLR': 80052,
}


def blank_gap(w, start):
    seed, p, d = {}, 0, 1j
    for _ in range(start):
        p, d = advance(w, seed, p, d)
    if (p,d) != (0,1j):
        raise ValueError("not north at gap start")
    cells, points, reads = seed.copy(), [0], []
    for _ in range(200000):
        reads.append(cells.get(p,0))
        p, d = advance(w, cells, p, d)
        points.append(p)
        if (p,d) == (0,1j):
            return seed, points, reads
    raise ValueError("gap exceeds witness limit")


def gates(w, points):
    visits = Counter(points[:-1])
    first = {}
    for i,p in enumerate(points[:-1]):
        first.setdefault(p,i)
    for n in (1j,-1j,1,-1):
        height = max((q*n.conjugate()).real for q in visits)
        for p,k in visits.items():
            if (p*n.conjugate()).real != height:
                continue
            for r in (1j*n,-1j*n):
                if p+r in visits:
                    continue
                i = first[p]
                u = 'L' if points[i+1]-p == (p-points[i-1])*1j else 'R'
                required = ('R' if u == 'L' else 'L')*2 + u*(k-1)
                for c in range(len(w)):
                    if all(w[(c+j)%len(w)] == a for j,a in enumerate(required)):
                        yield int(height)-1, i, n, r, c, k
                        break


def crossing(points, reads, radius, i):
    before = {p:t for t,p in enumerate(points[:i])}
    candidates = []
    for t in range(i+1, len(reads)):
        p = points[t]
        depth = max(abs(p.real),abs(p.imag))
        if p in before:
            a = before.pop(p)
            if depth <= radius and reads[t]:
                candidates.append((depth,a,t))
    if not candidates:
        raise ValueError("no nonzero interior read crossing the insertion")
    _,a,b = min(candidates)
    return a,b


def verify(w, seed, points, reads, gate, a, b, m):
    radius, i, n, r, c, _ = gate
    p = points[i]
    cycle = [p]
    for pair in [(r,n), (-r,n), (-r,-n), (r,-n)]:
        for step in pair*m:
            cycle.append(cycle[-1]+step)
    if points[i-1] == p-r:
        cycle.reverse()
    if cycle[-1] != p or len(set(cycle)) != 8*m:
        raise ValueError("bad cycle")
    cells = seed.copy()
    cells[p] = c
    for j,q in enumerate(cycle[1:-1],1):
        d, e = q-cycle[j-1], cycle[j+1]-q
        cells[q] = w.index('L' if e == d*1j else 'R')
    for q in cycle:
        if max(abs(q.real),abs(q.imag)) <= radius:
            raise ValueError("changed the retained square")
    expanded = points[:i]+cycle+points[i+1:]
    q, d, latest = 0, 1j, None
    for t, expected in enumerate(expanded):
        if q != expected:
            raise ValueError("spliced trajectory differs")
        if q == points[a]:
            if t == b + 8*m and (cells[q] != reads[b] or latest != a):
                raise ValueError("wrong memory age or colour")
            latest = t
        if t and ((q,d) == (0,1j)) != (t == len(expanded)-1):
            raise ValueError("wrong first return")
        q,d = advance(w,cells,q,d)


def main():
    out = csv.writer(sys.stdout,lineterminator='\n')
    out.writerow(['rule','start','stop','fixed_radius','gate_time','gate_x','gate_y',
                  'outward','tangent','new_phase','visits','read_x','read_y',
                  'prior_departure','read_time','read_colour','base_age'])
    for w, start in dict.fromkeys([*ORIGIN.items(), *STARTS.items()]):
        seed, points, reads = blank_gap(w,start)
        for gate in sorted(gates(w,points),key=lambda g:-g[0]):
            radius, i, n, r, c, k = gate
            try:
                a,b = crossing(points,reads,radius,i)
            except ValueError:
                continue
            if points[a] == 0 or (start != ORIGIN[w] and abs(points[a]) < 2):
                break
        else:
            raise ValueError('missing gate')
        for m in (2,3,257):
            verify(w,seed,points,reads,gate,a,b,m)
        p, q = points[i],points[a]
        direction = {1j:'N',1:'E',-1j:'S',-1:'W'}
        out.writerow([w,start,start+len(reads),radius,i,int(p.real),int(p.imag),
                      direction[n],direction[r],c,k,int(q.real),int(q.imag),a,b,reads[b],b-a])


if __name__ == '__main__':
    main()
