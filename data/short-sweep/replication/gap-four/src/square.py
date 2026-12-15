"""Finite checks for the order-14 and order-15 squares. Python 3.10+, standard library.
The induction using these checks is given in SQUARE.md. No shell simulations.
"""
from collections import Counter, defaultdict
from pathlib import Path
from dataclasses import dataclass
from itertools import groupby
from math import isqrt
import hashlib
import csv
import sys

if not __debug__:
    raise SystemExit("Run with assertions enabled")

DIR = [(0, 1), (1, 0), (0, -1), (-1, 0)]
@dataclass(frozen=True)
class Profile:
    word: str
    clock: int
    area: int
    start: tuple
    finish: tuple
    box: tuple
    final_box: tuple
    duration: int
    sites: int
    headings: tuple
    max_raw: int
    radius: int
    demand: tuple
    trace_sites: int
    closure: int
    max_start: int
    comparisons: int

CASES = {
    15: Profile("LRRRLRRRRRRRRRR",12434411,64954,(128,-119,1),(130,-121,1),
                (-128,128,-126,127),(-130,130,-128,129),16196,2056,(0,3,2,1),
                10,117,(8,8,8,8),4735,6597,8,6697),
    14: Profile("LLLRLLLLLLLLLR",512319,64772,(128,125,1),(130,127,1),
                (-128,128,-127,127),(-130,130,-129,129),16316,2052,(2,3,0,1),
                8,126,(8,14,8,8),3573,4870,7,4946),
    "15-K11": Profile("LLLRLLLLLLLLLLR",519304,64769,(-124,128,0),(-126,130,0),
                (-126,128,-128,128),(-128,130,-130,130),16316,2052,(1,2,3,0),
                8,125,(8,8,14,8),3574,4874,7,4950)
}
NAMES = ("north", "south", "east", "west")


def side(x, y):
    if 0 <= x < 4:
        assert y < 0 or y >= 4
        return 0 if y > 0 else 1
    if 0 <= y < 4:
        return 2 if x > 0 else 3
    return -1


def rigid(x, y, ax, ay):
    return x + (-2 if x < 0 else 2)*ax, y + (-2 if y < 0 else 2)*ay


def images(x, y):
    def one(v):
        if v < 0:
            return (v-2,)
        if v >= 4:
            return (v+2,)
        return v-2, v+2
    return [(a, b) for a in one(x) for b in one(y)]


def move(x, y, h, z, word):
    h = (h + (1 if word[z % len(word)] == "R" else 3)) % 4
    dx, dy = DIR[h]
    return x+dx, y+dy, h


def blank(n=15):
    profile=CASES[n]
    # Deliberately use literal single steps through the full prelude.
    x, y, h = 0, 0, 0
    board = {}
    length=len(profile.word)
    for _ in range(profile.clock):
        z = board.get((x, y), 0)
        board[x, y] = z + 1
        h = (h + (1 if (z % 15 not in (0, 4) if n==15 else z % length in (3,length-1)) else -1)) & 3
        x += DIR[h][0]
        y += DIR[h][1]
    assert (x, y, h) == profile.start
    return board


def bounds(cells):
    xs, ys = zip(*cells)
    return min(xs), max(xs), min(ys), max(ys)


def file_data(grid):
    return "".join(f"{x},{y},{grid[x,y]}\n" for x,y in sorted(grid)).encode()


def read_cpp(path,n=15):
    profile=CASES[n]
    with Path(path).open() as f:
        t, x, y, h, *box = map(int, f.readline().split())
        assert (t, x, y, h) == (profile.clock, *profile.start) and tuple(box) == profile.box
        return {(x,y):z for x,y,z in (map(int,s.split()) for s in f)}


@dataclass(frozen=True)
class Cut:
    a: int
    b: int
    entry: tuple
    exit: tuple


class Witness:
    def __init__(self, field,n=15):
        self.n=n
        self.spec=CASES[n]
        assert self.spec.word==("L" + "R"*3 + "L" + "R"*10 if n==15 else "L"*3+"R"+"L"*(len(self.spec.word)-5)+"R")
        assert len(field)+1 == self.spec.area and sum(field.values()) == self.spec.clock and min(field.values()) >= 1
        assert self.spec.start[:2] not in field and bounds(set(field)|{self.spec.start[:2]}) == self.spec.box
        l,r,b,u=bounds(field)
        assert 1+max(r-l,u-b)==256
        self.field = field
        raw = self.raw = field.copy()
        x,y,h = self.spec.start
        seq = self.seq = []
        arrivals = self.arrivals = [0]
        self.changes = []
        l,r,b,u = self.spec.box
        while True:
            z = raw.get((x,y), 0)
            seq.append((x,y,h,z))
            assert len(seq) <= self.spec.duration+1
            if (x,y,h) == self.spec.finish and z == 0:
                break
            raw[x,y] = z+1
            x,y,h = move(x,y,h,z,self.spec.word)
            arrivals.append(int((x,y) not in raw))
            if x<l or x>r or y<b or y>u:
                l,r,b,u = min(l,x),max(r,x),min(b,y),max(u,y)
                self.changes.append((len(seq), x,y,h, (l,r,b,u)))
        assert len(seq)-1 == self.spec.duration and len(raw)+1 == self.spec.area+self.spec.sites
        assert sum(arrivals) == self.spec.sites
        assert [e[3] for e in self.changes] == list(self.spec.headings)*2
        assert (l,r,b,u) == self.spec.final_box
        assert max(v[3] for v in seq) == self.spec.max_raw
        assert min(max(abs(x),abs(y)) for x,y,*_ in seq) == self.spec.radius
        assert all(max(abs(x),abs(y))>100 for x,y,*_ in seq)
        self.visits = self.cuts()
        self.tapes = [self.interface(s) for s in range(4)]
        self.closure()
        self.markers()

    def cuts(self):
        seq = self.seq
        visits = defaultdict(list)
        for h, group in groupby(range(len(seq)-1), key=lambda i:side(*seq[i][:2])):
            span = list(group)
            if h < 0:
                continue
            a,b = span[0],span[-1]+1
            def face(index):
                q = seq[index]
                return q[h//2],q[1-h//2],q[2]
            assert a>0 and b<len(seq) and side(*seq[a-1][:2])==side(*seq[b][:2])==-1
            en, ex = face(a), face(b)
            assert (en[0],DIR[en[2]][h//2]) in {(0,1),(3,-1)}
            assert (ex[0],DIR[ex[2]][h//2]) in {(4,1),(-1,-1)}
            assert face(a-1)[1] == en[1]
            visits[h].append(Cut(a,b,en,ex))
        for h in range(4):
            g=visits[h]
            assert len(g)==self.spec.demand[h]
            assert sum(z.b-z.a for z in g)==64
            assert sum(sum(self.arrivals[z.a:z.b]) for z in g)==8
            # Fresh flags live on the arriving position. All entrances/exits have
            # their original flag because no site is shared with the corner.
        assert all(side(*seq[i][:2]) == side(*seq[i-1][:2]) == -1
                   for i,*_ in self.changes)
        return visits

    def interface(self,h):
        # Each of the exterior visits is checked in order on two copies.
        g = self.visits[h]
        at = [0,0]
        result = []
        for demand in g:
            k,v,d = demand.entry
            copy = 0 if k==0 else 1
            itinerary=[]
            while copy in (0,1):
                j=at[copy]
                assert j < len(g) and (k,v,d)==g[j].entry
                at[copy]+=1
                itinerary.append((copy,j))
                k,v,d = g[j].exit
                copy += 1 if k==4 else -1
                k %= 4
            assert (4 if copy==2 else -1,v,d) == demand.exit
            result.append((itinerary, tuple(at)))
        assert at == [len(g),len(g)]
        return result

    def closure(self):
        # Future copies of initial labels only have to cover these positions.
        seq=self.seq
        p=set(z[:2] for z in seq)
        assert len(p)==self.spec.trace_sites
        queue=list(sorted(p))
        count=0
        for z in queue:
            before=(self.field.get(z,0), z in self.field or z==self.spec.start[:2])
            assert max(map(abs,z))>=self.spec.radius
            for q in images(*z):
                after=(self.raw.get(q,0), q in self.raw or q==self.spec.finish[:2])
                assert after==before,(z,q,after,before)
                count+=1
                if max(map(abs,q))<=130 and q not in p:
                    p.add(q)
                    queue.append(q)
        assert len(p)==self.spec.closure and max(self.field.get(z,0) for z in p)==self.spec.max_start
        self.support=p
        assert count==self.spec.comparisons
        self.comparisons=count

    def markers(self):
        # A cut of the exterior history after j requests is synchronised
        # when the two-copy schedule has used j visits in each copy.
        seq=self.seq
        self.extrema=[]
        self.split=[]
        for i,x,y,h,box in self.changes:
            plus=bonus=0
            separate=[]
            for k in range(4):
                previous=[c for c in self.visits[k] if c.b<=i]
                j=len(previous)
                if j:
                    assert self.tapes[k][j-1][1]==(j,j)
                separate.append(sum(c.b-c.a for c in previous))
                plus+=separate[-1]
                bonus+=sum(sum(self.arrivals[c.a:c.b]) for c in previous)
            self.extrema.append((i,plus,sum(self.arrivals[:i+1]),bonus,x,y,h,*box))
            self.split.append((i,*separate))
        if self.n!=15:
            expected=[4062,4072,4090,4092] if self.n==14 else [4038,4100,4126,4052]
            previous=0
            for j,(t,l,r,b,u) in enumerate(self.split[1::2],1):
                assert l+r==b+u==32*j
                assert t-previous==expected[j-1]
                previous=t

    def ruler(self):
        return [(0,0,0,0,*self.spec.start,*self.spec.box)] + self.extrema[1:7:2]

    def predicted(self,s):
        j,h=divmod(s-257,4)
        assert j>=0
        t,q,a,g,x,y,d,l,r,b,u=self.ruler()[h]
        return (s,begin(j,self.n)+t+j*q,*rigid(x,y,j,j),d,l-2*j,r+2*j,b-2*j,u+2*j,
                area(j,self.n)+a+j*g)

    def write(self,folder):
        p=Path(folder)
        p.mkdir()
        (p/"start.csv").write_bytes(file_data(self.field))
        (p/"support.csv").write_bytes(file_data({z:self.field.get(z,0) for z in self.support}))
        def put(name,keys,rows):
            with (p/name).open("w",newline="")as f:
                w=csv.writer(f,lineterminator="\n")
                w.writerow(keys.split())
                w.writerows(rows)
        put("ports.csv","side visit first stop entry_offset entry_normal entry_heading exit_offset exit_normal exit_heading double_visits consumed_left consumed_right",
            ((NAMES[s],i,c.a,c.b,*c.entry,*c.exit," ".join(f"{k}.{j}" for k,j in plan),*at)
             for s in range(4) for i,(c,(plan,at)) in enumerate(zip(self.visits[s],self.tapes[s]))))
        put("extents.csv","time extra gain bonus x y h west east south north",self.extrema)
        put("copies.csv","time north south east west",self.split)
        put("trace.csv","time x y h raw fresh region",
            ((i,*z,self.arrivals[i],NAMES[side(*z[:2])] if side(*z[:2])>=0 else "corner") for i,z in enumerate(self.seq)))

    def query(self,t):
        assert t>=self.spec.clock
        j=(isqrt((self.spec.duration-128)**2+512*(t-self.spec.clock))-(self.spec.duration-128))//256
        assert begin(j,self.n)<=t<begin(j+1,self.n)
        need=t-begin(j,self.n)
        g=area(j,self.n)
        l,r,b,u=self.spec.box
        for dt,k,_,_,_,_,_,a,c,e,f in self.extrema:
            if dt+j*k>need: break
            l,r,b,u=a,c,e,f
        def result(i,off=None):
            x,y,d,z=self.seq[i]
            axis=side(x,y)
            p=list(rigid(x,y,j,j))
            if axis>=0:
                assert off is not None
                p[axis//2]=(x,y)[axis//2]-2*j+4*off
            return (t,g+self.arrivals[i],r-l+1+4*j,u-b+1+4*j,*p,d,
                    l-2*j,r+2*j,b-2*j,u+2*j,z%len(self.spec.word))
        # g counts all fresh arrival flags strictly before the current index.
        strips={v.a:(s,k) for s in range(4) for k,v in enumerate(self.visits[s])}
        at=[bytearray(j+1) for _ in range(4)]
        bonus=[[sum(self.arrivals[v.a:v.b])for v in self.visits[s]]for s in range(4)]
        i=0
        while i<self.spec.duration:
            if i not in strips:
                if not need:return result(i)
                g+=self.arrivals[i];need-=1;i+=1
                continue
            slab,h=strips[i]; c=self.visits[slab][h]
            k,v,d=c.entry
            copy=0 if k==0 else j
            while 0<=copy<=j:
                rank=at[slab][copy]
                item=self.visits[slab][rank]
                assert item.entry==(k,v,d)
                at[slab][copy]+=1
                length=item.b-item.a
                if need<length:
                    g+=sum(self.arrivals[item.a:item.a+need])
                    return result(item.a+need,copy)
                g+=bonus[slab][rank];need-=length
                k,v,d=item.exit
                copy+=1 if k==4 else -1
                k%=4
            assert c.exit==(4 if copy>j else -1,v,d)
            i=c.b
        raise RuntimeError("clock outside the block")


def begin(j,n=15):
    return CASES[n].clock + CASES[n].duration*j + 128*j*(j-1)


def area(j,n=15):
    return CASES[n].area + CASES[n].sites*j + 16*j*(j-1)


if __name__ == "__main__":
    import argparse
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--length",type=int,choices=[14,15],default=15)
    parser.add_argument("--phase",type=int,choices=[10,11],default=10)
    parser.add_argument("--write",type=Path)
    parser.add_argument("--literal",type=Path)
    parser.add_argument("--sides",type=Path)
    parser.add_argument("--samples",type=Path)
    parser.add_argument("clock",nargs="*",type=int)
    args=parser.parse_args()
    if args.length==14 and args.phase==11:parser.error("choose a K = 10 or length-15 K = 11 certificate")
    key=args.length if args.phase==10 else "15-K11"
    B=blank(key)
    if args.literal:
        assert B==read_cpp(args.literal,key)
    witness=Witness(B,key)
    print("Start",hashlib.sha256(file_data(B)).hexdigest(),
          "closure sites",len(witness.support),"comparisons",witness.comparisons)
    if args.write:witness.write(args.write)
    if args.sides:
        count=0
        for line in csv.reader(args.sides.open()):
            s=int(line[0])
            if s>=257:
                assert tuple(map(int,line[:10]))==witness.predicted(s),s
                count+=1
        print("Exact first arrivals checked",count)
    if args.samples:
        count=0
        for line in args.samples.read_text().splitlines():
            row=tuple(map(int,line.split()[:11]))
            if row[0]>=witness.spec.clock:
                assert row==witness.query(row[0])[:11]
                count+=1
        print("Exact samples checked",count)
    for t in args.clock:
        print(*witness.query(t),sep=",")

