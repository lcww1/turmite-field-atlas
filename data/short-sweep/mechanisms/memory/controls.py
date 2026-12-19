"""Put three published preparations on each of two literal words and check early trajectories."""
import csv
import json
import sys
from pathlib import Path
from collections import defaultdict

if not __debug__:
    raise RuntimeError("Run with assertions enabled")
t = Path(sys.argv[1]).resolve()
p = t/'expansion'
sys.path.insert(0,str(t/'selection/graph'))
import routes

def read(path):
    return json.loads(path.read_text())
def turn(word,x,y,h,board):
    a = board.get((x,y),0)
    v = word[a]
    board[x,y]=(a+1)%len(word)
    h=(h+(1 if v=='R' else -1))%4
    return x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h,a,v

def letters(ex,num):
    for n in range(num):
        for row in ex['rows']:
            for i,s in enumerate(row):
                for digit in s*(n if i%2 else 1):
                    yield ex['word'][int(digit,21)]
def linear():
    # The 49-cell preparation starts before the geometry becomes regular.
    rec=next(r for r in csv.DictReader((p/'output/reduced.csv').open()) if r['name']=='LLRLRRL-3-20')
    ex=read(p/'inputs/polygons'/(rec['source']+'.json'))
    assert ex['word'].startswith('LLRLRRLLL')
    board={}
    x=y=0
    h=ex['north_in_frame']
    for i in range(ex['first'][0]):
        x,y,h,a,v=turn(ex['word'],x,y,h,board)
        if i>=int(rec['cut']):
            yield v
    assert [x,y,h]==ex['first'][1:]
    yield from letters(ex,4)

def save(word,regime,cells,stream):
    target=Path('starts')/f'{len(word)}-{regime}.json'
    spec={'format':'turmite-golly-state-v1','rule':word,'step':0,'head':[0,0,0,1],'cells':cells}
    target.write_text(json.dumps(spec,separators=(',',':'))+'\n')
    inp=read(target)
    board={(x,y):v for x,y,v in inp['cells']}
    assert len(cells)==len(board) and all(0<v<len(word) for v in board.values())
    x=y=h=0
    last={}
    largest=0
    for i,letter in enumerate(stream):
        z=x,y
        x,y,h,old,v=turn(word,x,y,h,board)
        assert v==letter,(i,v,letter)
        if old and z in last:
            largest=max(largest,i-last[z])
        last[z]=i
    print(target, len(cells),'painted,',i+1,'moves, final pose',x,y,h,'max recorded lookback',largest)
    return x,y,h,largest

def highway(word):
    graph=routes.Routes(routes.profile(word))
    rows,_=graph.select(168,0)
    seed=routes.seed(word,rows)
    assert seed['period']==168 and seed['drift']==[2,-2]
    assert len(seed['cells'])==51
    # Eventual predecessor is the previous time in a drift class, once all copies exist.
    rays=defaultdict(list)
    x=y=h=0
    for i,v in enumerate(seed['turns']):
        rays[x+y,x%2].append((i-168*(x//2),seed['reads'][i]))
        h=(h+(1 if v=='R' else -1))%4
        x+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    assert (x,y,h)==(2,-2,0)
    ages=[]
    for line in rays.values():
        line.sort()
        assert [a for _,a in line]==list(range(len(line)))
        ages.extend(b-a for (a,_),(b,_) in zip(line,line[1:]))
    assert max(ages)==300
    assert save(word,'bounded',seed['cells'],seed['turns']*8)==(16,-16,0,300)
    return seed['cells']

Path('starts').mkdir(exist_ok=True)
base=read(p/'reduced/LLRLRRL-3-20.json')
assert len(base['cells'])==49
hws=[]
for fork in csv.DictReader((p/'output/forks.csv').open()):
    if fork['rate'] not in ('1/12','1/4'):
        continue
    ex=read(p/'inputs/forks'/(fork['source']+'.json'))
    root=read(p/'fork_seeds'/('fork-'+fork['source']+'.json'))
    word=root['rule']
    assert word==fork['shortest'] and word.startswith('LLRLRRLLL')
    assert (word*2)[:int(fork['K'])]==fork['prepared_prefix']
    assert len(root['cells'])==int(fork['paint'])
    hws.append(highway(word))
    x,y,h,_=save(word,'sqrt',root['cells'],letters(ex,2))
    assert (x,y,h)==tuple(int(fork[key]) for key in ('x','y','heading'))
    save(word,'linear',base['cells'],linear())
assert len(hws)==2 and hws[0]==hws[1]
