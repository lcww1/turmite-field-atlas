"""Enumerate every finite local entry word with two specified exits and state regeneration.
Only the eight-cell box is walked. Exterior connections are free inputs, subject to axis parity.
"""
import csv,gzip,sys
from collections import Counter,defaultdict
from pathlib import Path

if not __debug__: raise RuntimeError("Run with checks enabled")
word="LLRLRRLLLRLLLLLLLLL"
seeds={'E':(10,6,5,4,10,8,5,4),'E+':(11,6,5,4,10,8,5,4),
       'O':(10,8,5,4,12,8,5,4),'O+':(13,10,4,4,12,8,5,4)}
entries={'W':(-7,-2,1),'V':(-7,-3,1),
         **{'D'+str(i):(-i,-2,2) for i in range(4,8)},
         **{'N'+str(i):(-i,-3,0) for i in (5,6)}}

def advance(board,call):
    x,y,h=entries[call]
    cells=list(board)
    elapsed=0
    while -7<=x<=-4 and -3<=y<=-2:
        j=x+7-4*(y+2)
        c=cells[j]
        cells[j]=(c+1)%19
        h=(h+(1 if word[c]=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
        elapsed+=1
        assert elapsed<1000  # abort on a visit that cannot be evaluated
    return tuple(cells),(x,y,h),elapsed

def explore(start):
    odd=start.startswith('O')
    # 0 before first southern exit, 1 awaiting return from below, 2 after return.
    root=(seeds[start],0)
    index={root:0}
    nodes=[root]
    transitions=defaultdict(dict)
    accepting=defaultdict(dict)
    clock=0
    for idx,(board,stage) in enumerate(nodes):  # list grows until all children seen
        options=(['V','D5','D7'] if odd else ['W','D4','D6']) if stage!=1 else ['N6' if odd else 'N5']
        for call in options:
            a,b,d=entries[call]
            assert (odd+a+b)%2==d%2
            out,(x,y,h),elapsed=advance(board,call)
            clock=max(clock,elapsed)
            assert (odd+x+y)%2==h%2
            outcome=f'{-x}{-y}{"NESW"[h]}'
            if y==-1 or x==-8:
                target=0 if stage==0 else 2
            elif y==-4 and stage==0 and -x==6-odd:
                target=1
            elif y==-4 and stage and -x==4+odd:
                shifted=out[1:4]+(4,)+out[5:8]+(4,)
                for end,ref in seeds.items():
                    if start[0]!=end[0] and shifted==ref:
                        accepting[idx][call]=(end,elapsed,outcome)
                continue
            else:
                assert x==-3 or y==-4
                continue
            key=out,target
            if key not in index:
                index[key]=len(nodes)
                nodes.append(key)
            transitions[idx][call]=(index[key],elapsed,outcome)
    # Reverse reachability excludes all prefixes without an accepting continuation.
    back=defaultdict(list)
    for src,arcs in transitions.items():
        for dst,_,_ in arcs.values():
            back[dst].append(src)
    good=set(accepting)
    queue=list(good)
    for dst in queue:
        for src in back[dst]:
            if src not in good:
                good.add(src)
                queue.append(src)
    assert 0 in good
    # Topological sort must remove every productive vertex, including parallel edges.
    indeg={v:sum(u in good for u in back[v]) for v in good}
    order=[i for i in good if indeg[i]==0]
    assert order==[0]
    counts=Counter({0:1})
    for u in order:
        for v,_,_ in transitions[u].values():
            if v in good:
                counts[v]+=counts[u]
                indeg[v]-=1
                if indeg[v]==0:order.append(v)
    assert len(order)==len(good)
    total=sum(counts[u]*len(accepting[u]) for u in good)
    rows=[]
    def visit(i,seq):
        for call,(end,e,outcome) in accepting[i].items():
            path=seq+[(call,e,outcome)]
            rows.append((start,end,len(path),sum(t for _,t,_ in path),
                         ' '.join(c for c,_,_ in path),' '.join(str(t)for _,t,_ in path),
                         ' '.join(q for _,_,q in path)))
        for call,(j,e,outcome) in transitions[i].items():
            if j in good:visit(j,seq+[(call,e,outcome)])
    visit(0,[])
    assert total==len(rows)==len(set(r[4] for r in rows))
    print(start,'reachable',len(nodes),'productive',len(good),'productive DAG yes',
          'words',total,'max calls',max(r[2] for r in rows),'max internal moves',max(r[3] for r in rows),
          'largest single trip explored',clock,'destinations',dict(Counter(r[1] for r in rows)))
    return rows

def main(dest):
    rows=sorted(q for start in seeds for q in explore(start))
    allwords={(row[0],row[4]):row[1] for row in rows}
    lean=[]
    for phase,limit in [('E',9),('E+',8)]:
        for k in range(limit+1):
            for last,end in [(['D4'],'O'),(['D6']*3,'O+')]:
                lean.append((phase,' '.join(['W']*k+['D6','N5']+last),end))
    lean.extend([('O','D7 D7 N6','E'),('O+','D5 N6','E+')])
    for phase,seq,end in lean:assert allwords[phase,seq]==end
    for phase,k in [('E',10),('E+',9)]:
        assert allwords[phase,' '.join(['W']*k+['D6','N5','W','W','D4'])]=='O'
    print('Accepted start-word pairs',len(rows),'including all',len(lean),'Lean scripts and two repairs')
    with gzip.GzipFile(filename=str(dest/'catalogue.csv.gz'),mode='wb',mtime=0) as g:
        import io
        with io.TextIOWrapper(g,encoding='ascii',newline='') as h:
            w=csv.writer(h,lineterminator='\n')
            w.writerow(('phase','next','calls','internal_steps','entries','durations','exits'))
            w.writerows(rows)

if __name__=='__main__':main(Path(sys.argv[1]))
