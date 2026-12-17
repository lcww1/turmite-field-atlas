"""Reconstruct both alphabets separately from blank and certify their shared period.
No catalogue files are required. The Atlas supplies the original word and witness clock.
"""
from pathlib import Path
from collections import defaultdict
import sys
import csv
from verify import unfold

w='LLRRRLLLLLLRLL'
start=736299
P=532
dx,dy=-2,-2

def replay(word):
    x=y=h=0
    board={}
    for t in range(start):
        x0,y0,h0=x,y,h
        c=board.get((x,y),0)
        board[x,y]=(c+1)%len(word)
        h=(h+(1 if word[c]=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    x0,y0,h0=x,y,h
    first=board.copy()
    turns=[]
    classes=defaultdict(list)
    trace=[]
    for i in range(P):
        c=board.get((x,y),0)
        board[x,y]=(c+1)%len(word)
        trace.append((i,x,y,h,c))
        # Write (x,y) as b + q*(dx,dy). A class has fixed b.
        q=x//dx
        b=(x-q*dx,y-q*dy)
        classes[b].append((i-q*P,i,q,c))
        turns.append(word[c])
        h=(h+(1 if word[c]=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    assert (x-x0,y-y0,h)==(dx,dy,h0)
    turns=''.join(turns)
    assert (turns*2).find(turns,1)==P
    # The initial tape is zero before any future visit at b+j*v
    # except for sites explicitly present in first. For j >= min q,
    # it must match the count of virtual departures at negative times.
    for (x,y),c in first.items():
        if not c: continue
        j=x//dx
        b=(x-j*dx,y-j*dy)
        if b in classes and j>=min(r[2] for r in classes[b]):
            assert c==sum(q>j for _,_,q,_ in classes[b])%len(word)
    rows=[]
    for b,items in classes.items():
        for j in range(min(r[2] for r in items),max(r[2] for r in items)+1):
            assert first.get((b[0]+j*dx,b[1]+j*dy),0)==sum(q>j for _,_,q,_ in items)%len(word)
        prev=None
        for r,(key,i,q,c) in enumerate(sorted(items)):
            assert c==r%len(word)
            if prev is not None: rows.append((key-prev[0],prev[1],i,r,c))
            prev=(key,i)
    d=max(row for row in rows if row[4]!=0)
    assert d[0]==unfold(word,h0,dx,dy,turns)
    return (x0,y0,h0),turns,d,max(rows),max(map(len,classes.values())),trace

def main(out,atlas=None):
    out.mkdir(exist_ok=True,parents=True)
    saved=[]
    with (out/'palette.txt').open('w') as f:
        for word in (w,w*2):
            pose,turns,active,raw,k,trace=replay(word)
            if word==w and atlas:
                with (atlas/'data/traces'/f'{w}.csv').open() as data:
                    rows=list(csv.reader(data))
                assert [tuple(map(int,row)) for row in rows[1:]]==trace
            saved.append((pose,turns))
            print(f'Palette {len(word)}. Start {start} at {pose}. Period {P}, drift ({dx},{dy}). Maximum rank {k-1}.')
            print('Required maximum (lag, earlier slot, later slot, later rank, old colour)', active)
            print('Maximum before testing old colour',raw)
            print('palette'+str(len(word)),word,pose[2],dx,dy,turns,file=f)
    assert saved[0]==saved[1]
    print('Independent blank replays agree on the block and initial pose. Forward-ray checks passed.')

if __name__=='__main__':
    assert __debug__
    main(*map(Path,sys.argv[1:]))
