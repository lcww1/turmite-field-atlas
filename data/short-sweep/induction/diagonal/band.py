"""A repeatable one-sided LRL band with prescribed exterior entries."""
from collections import defaultdict
from pathlib import Path

SLOT = [12*u + i for i,u in enumerate((14,16,17,18,0,1,2,3,14,15,29,30))]
PERIOD = 144


def require(ok):
    if not ok:
        raise ValueError("invalid band")


def profile(rows, replay=False):
    vertices = {}
    targets = {}
    predecessors = {}
    cuts = []
    # Each vertex is (depth, physical y modulo 2, visit index).
    for j,pair in enumerate(rows):
        require(len(pair) == 2)
        for y,word in enumerate(pair):
            for k,symbol in enumerate(word):
                require(symbol in '0123')
                a,b = divmod(int(symbol),2)
                require((a^b) == ((k%3==1) ^ bool(j%2)))
                require(j or not (a or b))
                vertices[j,y,k] = (a,b)
        inward = [v for v in vertices if v[0]==j and not vertices[v][0]]
        outward = [v for v in vertices if v[0]==j and not vertices[v][1]]
        require(len(inward)==len(outward)<=12)
        cuts.append(len(inward))
    for j in range(len(rows)-1):
        for y in (0,1):
            for side in (0,1):
                # side 0 is an arrival in the upper row, side 1 a departure.
                z = y + (side != j%2)
                top = [v for v in vertices if v[:2]==(j,y) and not vertices[v][side]]
                lower = [v for v in vertices if v[:2]==(j+1,z%2) and vertices[v][1-side]]
                require(len(top)==len(lower))
                for a,b in zip(top,lower):
                    u,v,jump = (a,b,z//2) if side else (b,a,-(z//2))
                    require(u not in targets and v not in predecessors)
                    targets[u] = (v,jump)
                    predecessors[v] = u
    require([v for v in vertices if v not in predecessors]==inward)
    require([v for v in vertices if v not in targets]==outward)
    label,ports,lengths = {},[],[]
    for i,start in enumerate(inward):
        k,shift,u = 0,0,start
        while True:
            require(u not in label)
            label[u] = (i,shift,k)
            k += 1
            if u not in targets:
                break
            u,delta = targets[u]
            shift += delta
        ports.append((start[1:],u[1:],shift))
        lengths.append(k)
    require(len(label)==len(vertices))
    constraints = {}
    for j,y,k in vertices:
        if not k:
            continue
        i,s,a = label[j,y,k-1]
        h,t,b = label[j,y,k]
        if i==h:
            require(s>t or (s==t and a<b))
        else:
            constraints[i,h] = max(constraints.get((i,h),t-s),t-s)
    require(len(ports)==len(SLOT))
    require(len({q%PERIOD for q in SLOT})==len(SLOT))
    for (i,h),gap in constraints.items():
        require(SLOT[h]-SLOT[i] > PERIOD*gap)
    copies = (len(rows)-9)//4
    require(lengths[7]==43+64*copies and lengths[8]==25+32*copies)
    bottom = len(rows)-1
    require(label[0,1,0]==(7,-3-2*copies,28+24*copies))
    require(label[bottom,0,3]==(7,-1,18))
    require(label[bottom,0,4]==(1,0,0))
    require(label[bottom,0,6]==(3,0,0))
    require(label[bottom,0,7]==(7,-2,lengths[7]-1))
    if copies:
        # Check the entire substitution of the old excursions. The list
        # is indexed by old chain. Each entry gives new chain, copy shift
        # and the new offset of the old start at the first extension.
        if copies==1:
            _,old_lengths,_,old_label = profile(rows[:-4])
            image = [(8,-2,22),(7,-3,70),(7,-3,82),(8,-3,50),
                     (7,-1,4),(8,-1,4),(7,-2,12),(7,-2,24),
                     (8,-2,24),(7,-4,68),(7,-4,88),(7,-4,92)]
            for v,(i,s,t) in old_label.items():
                h,delta,offset = image[i]
                require(label[v]==(h,s+delta,t+offset))
            require(old_lengths[7]+27==image[1][2])
        require(label[bottom-4,0,3]==(7,-3,42))
        require(label[bottom-4,0,4]==(7,-3,70+64*(copies-1)))
    if replay:
        check_steps(rows,label,lengths)
    return (ports,constraints),lengths,cuts,label


def check_steps(rows,label,lengths):
    # Give each site its colour at the cut immediately before slot zero.
    # At each residue only sites touched on both sides of that cut matter.
    by_site = defaultdict(list)
    chains = [[] for _ in SLOT]
    for (j,y,k),(i,shift,step) in label.items():
        by_site[j,y].append(SLOT[i]-PERIOD*shift)
        chains[i].append((step,j,y,shift))
    tape = {}
    for (j,r),times in by_site.items():
        for z in range(-max(times)//PERIOD-1, -min(times)//PERIOD+2):
            old = sum(t+PERIOD*z < 0 for t in times)
            if 0<old<len(times):
                y = r+2*z
                tape[1-j+y,y] = old%3
    start_size = sum(v!=0 for v in tape.values())
    events = sorted((SLOT[i]+PERIOD*z,i,z)
                    for i in range(len(SLOT)) for z in range(-5,6)
                    if 0<=SLOT[i]+PERIOD*z<PERIOD*4)
    require(len(events)==4*len(SLOT))
    moves = 0
    for _,i,z in events:
        dx,dy = 1,0
        k = (len(rows)-9)//4
        witness = None
        for step,j,r,shift in sorted(chains[i]):
            yy = r+2*(z+shift)
            if step==0:
                x,y = 1-j+yy,yy
                require(j==len(rows)-1)
            require((x,y)==(1-j+yy,yy))
            c = tape.get((x,y),0)
            if i==7 and k>0:
                if step==42:
                    require(c==0)
                    witness = (x,y)
                elif step==28+24*k:
                    require((x-witness[0],y-witness[1])==(5,1-4*k))
                elif step==70+64*(k-1):
                    require(witness==(x,y) and c==1)
                elif 42<step<70+64*(k-1):
                    require(witness!=(x,y))
            tape[x,y] = (c+1)%3
            dx,dy = (dy,-dx) if c==1 else (-dy,dx)
            x,y = x+dx,y+dy
            moves += 1
        require(x-y==1-len(rows) and (dx,dy)==(0,1))
    require(moves==4*sum(lengths))
    print('Rows',len(rows),'initial painted sites',start_size,'replayed moves',moves)
    if k:
        print('Within excursion 7, nonzero age',28+64*(k-1),'top displacement',5,1-4*k)



def read():
    data = Path(__file__).with_name('band.txt').read_text().splitlines()
    rows = [line.removesuffix(';').split(';') for line in data]
    require(len(rows)==13)
    return rows


if __name__=='__main__':
    rows = read()
    a,la,ca,_ = profile(rows[:9])
    b,lb,cb,_ = profile(rows)
    require(a==b)
    print('Equal boundary summaries, chains',len(a[0]),'inequalities',len(a[1]))
    print('Base cut counts',*ca)
    print('Appended cut counts',*cb[len(ca):])
    print('Base chain lengths',*la)
    print('Extended chain lengths',*lb)
    for copies in (0,1,2,8):
        signature,_,_,_ = profile(rows[:9]+rows[9:]*copies,replay=True)
        require(signature==a)
