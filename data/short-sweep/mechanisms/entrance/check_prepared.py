"""Direct literal replay and exact future-ray agreement, independent of the route compiler."""
import json,csv
from pathlib import Path
from collections import Counter
records=json.loads(Path('prepared.json').read_text())
def verify(r):
    word=r['word']
    n=r['n']; m=n-2; t=r['entrance']
    assert word.startswith((('L'*m+'RL')*6)[:6*n-3]) and word not in (word+word)[1:-1]
    x,y,h=r['pose']; start=r['short']
    P=80*n-68
    board={(a,b):k for a,b,k in r['seed']}
    assert len(board)==len(r['seed'])==36 and not any(c in board for c in ((0,-5),(1,-5),(1,-4),(2,-4)))
    periods=[];counts=Counter(); hist=Counter(); inlet=[]
    for i in range(t+3*P):
        if i==start:
            assert (x,y,h)==(2,-3,0)
            assert counts['G']==m+3 and counts['F']==m+1+2*int(r['bits'][0])
            assert hist[1,-4]==2*m+6 and hist[2,-4]==5*n-1
        if i<start:
            if h==3 and (x,y)==(0,-4):counts['G']+=1
            if h==3 and (x,y)==(-1,-5):counts['F']+=1
            hist[x,y]+=1
        if i>=t and (i-t)%P==0:
            j=(i-t)//P
            assert (x,y,h)==(2*j,2*j,1)
            if not j: first=board.copy()
            if j==1: second=board.copy()
            periods.append([])
        a=board.get((x,y),0)
        if i>=t:periods[-1].append((x-2*j,y-2*j,h,a))
        board[x,y]=(a+1)%len(word)
        h=(h+(1 if word[a]=='R' else -1))%4
        x+=(0,1,0,-1)[h];y+=(1,0,-1,0)[h]
    assert periods[0]==periods[1]==periods[2] and (x,y,h)==(6,6,1)
    turns=''.join(word[z[3]] for z in periods[0])
    assert turns not in (turns+turns)[1:-1]
    rays={}
    for x,y,h,c in periods[0]:
        k=(x-y,x%2)
        rays[k]=min(rays.get(k,x),x)
    def future(b,shift):
        return {(x-shift,y-shift):v for (x,y),v in b.items() if v and x-shift>=rays.get((x-y,x%2),10**9)}
    assert future(first,0)==future(second,2)
    return [n,r['bits'],len(word),len(first),len(rays),counts['F'],counts['G'],hist[1,-4],hist[2,-4],start,t,P]
assert len(records)==56
with open('checked.csv','w',newline='') as out:
    w=csv.writer(out,lineterminator='\n')
    w.writerow('reference bits length stored_at_entry rays F G V K short full period'.split())
    for r in records:w.writerow(verify(r))
    for a,b in zip(records[::2],records[1::2]):assert a['word']==b['word']
