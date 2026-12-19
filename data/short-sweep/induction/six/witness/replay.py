#!/usr/bin/env python3
"""Physical quiet windows on two explicitly painted LRL starts."""
import csv
from pathlib import Path


def replay(board,job):
    x,y = -1,0
    dx,dy = 0,-1
    path = []
    previous = {}
    labels,ambiguous = [],set()
    for t in range(2000):
        point = x,y
        path.append(point)
        colour = board.get(point,0)
        prior = previous.get(point,0)
        radius,far = max((max(abs(x-path[i][0]),abs(y-path[i][1])),i)
                         for i in range(prior,t+1))
        if t and radius<=6 and (point not in previous or point in ambiguous):
            labels.append(int(colour!=1))
            if point not in previous and colour!=1:
                ambiguous.add(point)
            else:
                ambiguous.discard(point)
        else:
            ambiguous.discard(point)
        if colour and radius>6:
            if len(labels)<15 or sum(b<<k for k,b in enumerate(labels[:15]))!=job:
                raise ValueError('split index mismatch')
            if point not in previous:
                raise ValueError('first violation is an initial read')
            if min(a for a,b in path[1:])<0:
                raise ValueError('the path leaves the half-plane')
            return (t,max(a for a,b in path),min(b for a,b in path),
                    max(b for a,b in path),x,y,colour,prior,radius,far,*path[far])
        previous[point] = t
        board[point] = (colour+1)%3
        if colour==1:
            dx,dy = dy,-dx
        else:
            dx,dy = -dy,dx
        x += dx
        y += dy
    raise ValueError('no violation in replay guard')


def main():
    seeds = {}
    with Path(__file__).with_name('paint.csv').open() as file:
        for row in csv.DictReader(file):
            job,x,y,c = map(int,(row['job'],row['x'],row['y'],row['phase']))
            tape = seeds.setdefault(job,{})
            if (x,y) in tape or not (0<=x<6 and abs(y)<=8 and c in (1,2)):
                raise ValueError('invalid paint')
            tape[x,y] = c
    if set(seeds)!={3514,15357}:
        raise ValueError('missing example')
    print('job,painted,quiet_moves,max_x,min_y,max_y,read_x,read_y,colour,prior,radius,far_time,far_x,far_y')
    for job,tape in sorted(seeds.items()):
        defects = set()
        for x,y in tape:
            for u in (x-1,x):
                for v in (y-1,y):
                    if u>=0 and (u+v)%2==0:
                        defects.symmetric_difference_update([(u,v)])
        if defects:
            raise ValueError('odd corner parity on a constrained face')
        print(job,len(tape),*replay(tape,job),sep=',')


if __name__=='__main__':
    main()
