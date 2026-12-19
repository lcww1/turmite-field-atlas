#!/usr/bin/env python3
"""Count the possible charges of coordinate extrema in a quiet window."""
import argparse


def charge(value, span, radius):
    return max(0, abs(2*value-span)-radius)


def count(span, radius, horizontal_parity):
    # A key consists of (which coordinate is extreme, first x, first y).
    # Store each domino's doubled positive extremum weight. At each of
    # its sites store the directed incoming step if this were a short pair.
    costs, pairs = {}, {}
    for x in range(span+1):
        for y in range(span+1):
            horizontal = (x+y)%2 == horizontal_parity
            axis = 0 if horizontal else 1
            v = x if horizontal else y
            weight = charge(v, span, radius)
            if not weight:
                continue
            sign = 1 if 2*v>span else -1
            dx,dy = (sign,0) if horizontal else (0,sign)
            nx,ny = x-dy,y+dx
            if not (0<=nx<=span and 0<=ny<=span):
                continue
            key = axis,x,y
            costs[key] = weight
            for p,step in [((x,y),(dx,dy)), ((nx,ny),(-dy,dx))]:
                row = pairs.setdefault(p,{})
                if axis in row:
                    raise ValueError('overlapping pairs on one axis')
                row[axis] = key,step
    hits = set()
    penalty = 0
    for row in pairs.values():
        if len(row)<2:
            continue
        (a,u),(b,v) = row[0],row[1]
        if u!=v:
            if a in hits or b in hits:
                raise ValueError('conflicts do not form a matching')
            hits.update((a,b))
            penalty += min(costs[a],costs[b])
    raw = sum(costs.values())
    blocks = 1+2*max(0,span-radius)+raw-penalty
    return raw,len(hits)//2,penalty,blocks


if __name__=='__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('span',type=int)
    parser.add_argument('radius',type=int)
    parser.add_argument('small',type=int,help='diameter-r window bound in moves')
    args = parser.parse_args()
    if min(args.radius,args.span)<1 or args.small<0:
        parser.error('requires positive radius and span and nonnegative small-window bound')
    L = max(0,args.span-args.radius)
    capacity = ((args.span+1)//2)*sum(charge(i,args.span,args.radius)
                                      for i in range(args.span+1))
    coarse = 1+2*L+4*((args.span+1)//2)*((L+1)**2//4)
    if coarse != 1+2*L+2*capacity:
        raise ValueError('coarse sum mismatch')
    print('horizontal_parity,coarse_blocks,coarse_window,capacity,conflicts,penalty,blocks,shifts,forcing_window')
    for h in range(2):
        row = count(args.span,args.radius,h)
        if row[0]>2*capacity:
            raise ValueError('candidate capacity too large')
        print(h,coarse,coarse*(args.small+1),*row,row[-1]-1,(args.small+1)*row[-1],sep=',')
