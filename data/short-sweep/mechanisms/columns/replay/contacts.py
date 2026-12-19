"""Predeclared row contacts on new and archived measurements."""
import csv,gzip,collections,sys,hashlib,json
from pathlib import Path
if not __debug__:raise RuntimeError('Enable assertions')
root=Path(sys.argv[1])
local=Path(sys.argv[2])
templates=json.loads((root/'columns/output/gates.json').read_text())
R={90+3*2**k for k in range(4,17)}
alphabet="0123456789abcdefghi"
dirs='NESW'
word='LLRLRRLLLRLLLLLLLLL'
def recipe(x):
    # The initial board is ordered west to east on row −2 and then row −3.
    if x%2:
        return ('da44c854','5S6N') if x-1 in R else ('a854c854','7S7S6N')
    board='b654a854' if x-2 in R else 'a654a854'
    ext='' if any(-2<=x-b<=8 for b in R) else '7E'*3
    return board,ext+'6S5N'+('6S6S6S' if x in R else '4S')

def test(x):
    initial,commands=recipe(x)
    panel={(u,y):alphabet.index(initial[4*(-y-2)+u+7])
           for y in (-2,-3) for u in range(-7,-3)}
    visits=''
    exits=[]
    for i in range(0,len(commands),2):
        u=-int(commands[i])
        h=dirs.index(commands[i+1])
        y=-3 if h==0 else -2
        while (u,y) in panel:
            c=panel[u,y]
            visits+=f'{-u}{-y}{dirs[h]}{alphabet[c]}'
            panel[u,y]=(c+1)%19
            h=(h+(1 if word[c]=='R' else -1))%4
            u+=(0,1,0,-1)[h]
            y+=(1,0,-1,0)[h]
        if y==-4:exits.append((u,h))
        else:assert y==-1 and h==0
    assert exits==[(-6+x%2,2),(-4-x%2,2)]
    nextboard=''.join(alphabet[panel[u,y]] for y in (-2,-3) for u in range(-6,-2) if u<-3)
    other=recipe(x+1)[0]
    assert other[:3]+other[4:7]==nextboard
    return initial,commands,visits

def projected(x,raw):
    # Preserve physical turns, collecting all contacts after the lead.
    k=8*x+(97,221,101,205,85,165)[(x-140)%6]
    a=templates[(x-140)%6]
    lead=bytes.fromhex(a['begin'])+bytes.fromhex(a['climb'])*((x-140)//2)+bytes.fromhex(a['top'])
    assert len(lead)==k and raw.startswith(lead)
    u,y,h=-6,x-92,2
    entries=visits=''
    last=False
    for c in memoryview(raw)[k:]:
        here=-3<=y<=-2 and -7<=u<=-4
        if here:
            if not last:entries+=f'{-u}{dirs[h]}'
            visits+=f'{-u}{-y}{dirs[h]}{alphabet[c%19]}'
        last=here
        h=(h+(1 if c in (2,4,5,9) else -1))%4
        u+=(0,1,0,-1)[h]
        y+=(1,0,-1,0)[h]
    assert (u,y,h)==(1,40-x,1)
    return entries,visits

captured=set()
raw_hash={}
def check_sample(x,s):
    first=hashlib.sha256(s).hexdigest()
    if x in raw_hash:assert first==raw_hash[x]
    raw_hash[x]=first
    assert projected(x,s)==test(x)[1:],x

with gzip.open(root/'columns/output/edge19.bin.gz','rb') as fp:
    for r in csv.DictReader(gzip.open(root/'columns/output/edge19-stats.csv.gz','rt')):
        if r['captured']!='1':continue
        s=fp.read(int(r['steps']))
        x=int(r['x'])
        if x>=140:
            check_sample(x,s)
            captured.add(x)
    assert fp.read()==b''
print('Archived early stream matches',len(captured),'of which within the 500–8191 test',sum(500<=x<8192 for x in captured))
old=set()
with gzip.open(root/'breaktest/output/capture.bin.gz','rb') as fp:
    for r in csv.DictReader((root/'breaktest/output/tiles.csv').open()):
        s=fp.read(int(r['duration']))
        x=int(r['x'])
        assert hashlib.sha256(s).hexdigest()==r['digest']
        check_sample(x,s)
        old.add(x)
    assert fp.read()==b''
print('Archived break-test matches',len(old))
existing=old|captured
known=collections.Counter()
patterns=collections.Counter()
with gzip.open(local/'strip.csv.gz','rt') as src:
    for pos,r in enumerate(csv.DictReader(src),140):
        x=int(r['x'])
        assert x==pos
        answer=test(x)
        assert tuple(r[i] for i in ('board','entries','contacts'))==answer,x
        if x>=500:
            known['previous capture' if x in existing else 'no previous capture']+=1
            patterns[answer[:2]]+=1
    assert pos==8191
print('All 8052 initial boards, entries and contact tapes match through column',pos)
print('Forecast columns',sum(known.values()),dict(known))
for (board,entries),n in sorted(patterns.items()):
    print(board,entries,n)
if (local/'streams').is_dir():
    new=set()
    for f in sorted((local/'streams').glob('*.bin.gz')):
        x=int(f.name.split('.')[0])
        check_sample(x,gzip.open(f,'rb').read())
        new.add(x)
    print('Direct replay tapes matched',len(new),'overlaps with archived',len(new&existing))
    print('Distinct checked columns including strip, archive and direct run',len(set(range(140,8192))|existing|new))
