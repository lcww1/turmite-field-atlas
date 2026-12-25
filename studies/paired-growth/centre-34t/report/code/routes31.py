"""Exploratory cut vertices. Compress the unrestricted exterior to one node.
Only forbid protected headings and changes at the still protected ports."""
from collections import deque
from sites30 import *
from ast import literal_eval
from walk21 import advance,opposite,digitfield,cuts,seed,orbit
from paths31 import chains

H=(0,0,0)
OUT=None


def graph(blocked,ports,width=2):
    zone={z[:2] for z in blocked}|{p[:2] for p in ports}|{(0,0)}
    for _ in range(width):
        zone |= {(x+dx,y+dy) for x,y in zone for dx,dy in D}
    G=defaultdict(list)
    R=defaultdict(list)
    def add(u,v):
        G[u].append(v)
        R[v].append(u)
    for x,y in zone:
        for h in range((x+y)%2,4,2):
            p=x,y,h
            if p in blocked:
                continue
            dx,dy=D[h]
            if (x-dx,y-dy) not in zone:
                add(OUT,p)
            for c in ([ports[p][0]] if p in ports else [0,1]):
                q=advance(p,c)
                if q in blocked:
                    continue
                add(p,q if q[:2] in zone else OUT)
    return G,R


def forced(G,bits):
    # Intersection of port masks along walks. New walks can only remove bits.
    queue=deque([H])
    seen={H:bits.get(H,0)}
    while queue:
        u=queue.popleft()
        for v in G[u]:
            inc=seen[u]|bits.get(v,0)
            if v in seen:
                inc &= seen[v]
                if inc==seen[v]:
                    continue
            seen[v]=inc
            queue.append(v)
    return seen


def avoiding(G,removed):
    if H in removed:
        return set()
    queue=[H]
    seen={H}
    for u in queue:
        for v in G[u]:
            if v not in removed and v not in seen:
                queue.append(v)
                seen.add(v)
    return seen


def test(blocked,ports,width=2):
    need(H not in blocked and all(z not in blocked and opposite(z) in blocked for z in ports))
    G,R=graph(blocked,ports,width)
    keys=sorted(ports)
    bits={z:1<<i for i,z in enumerate(keys)}
    enter,leave=forced(G,bits),forced(R,bits)
    memo={}
    # Also test if *any* port is compulsory on entry, even when no
    # individual upstream port is compulsory. None is allowed before first visit.
    opened=avoiding(G,set(ports))
    first={v for v in keys if v==H or any(z in opened for z in R[v])}
    output={}
    for v in keys:
        if v not in enter:
            output[v]="unreachable"
            continue
        n=ports[v][1]
        for name,mask,A in (("before",enter,G),("after",leave,R)):
            if v not in mask:
                # With no return path there is no earlier completed visit.
                if n>1:
                    output[v]="no return"
                continue
            subset=mask[v]&~bits[v]
            while subset:
                bit=subset&-subset
                subset-=bit
                u=keys[bit.bit_length()-1]
                if ports[u][1]>n or (name=="after" and ports[u][1]==n):
                    continue
                output[v]=(name,u)
                break
            if v in output:
                break
    return first,output,G,R


def evaluate(blocked,ports,base,width=2):
    ixp=lambda z:ix(*z[:2])
    byid={ixp(z):z for z in ports}
    need(len(byid)==len(ports))
    a=chains({ixp(z):(z[2],v,n) for z,(v,n) in ports.items()})
    lead={byid[j] for j in a["winners"]}
    roots={byid[p[0]] for p in a["paths"]}
    first,loss,G,R=test(blocked,ports,width)
    need(first<=roots)
    survivors=lead-set(loss)
    # Cross-check extra exclusions by deleting the specified vertex
    # and rerunning ordinary graph reachability.
    extras=[]
    memo={}
    for v in sorted(lead-survivors):
        rule=loss[v]
        if isinstance(rule,tuple):
            name,u=rule
            if rule not in memo:
                memo[rule]=avoiding(G if name=="before" else R,{u})
            need(v not in memo[rule])
        else:
            name,u=rule,None
        extras.append(base|dict(excluded=v,cost=ports[v][1],how=name,via=u or "",
                             other_cost=ports[u][1] if u else ""))
    count=dict(original=len(ports),roots=len(roots),first=len(first),chain=len(lead),remain=len(survivors))
    return count,first,survivors,extras


def initial(folder):
    d=digitfield(cuts("RLLLLRRRRR",seed())[1])
    for family in ("junction","next-ports"):
        poses0=[(47,10,3),(47,9,0),(47,10,1),(47,11,2)] if family=="junction" else [
            literal_eval(r["seed"]) for r in read(LOCK/"next-loops.csv")]
        protected=set().union(*(set(orbit(z,d)) for z in poses0))
        ports={}
        for r in read(LOCK/(family+".csv")):
            if family=="junction":
                q=literal_eval(r["port"])
                v=int(r["initial"])
            else:
                q=tuple(int(r[c]) for c in ("x","y","h"))
                v=int(r["digit"])
            need(v==d[ix(*q[:2])])
            ports[q]=(v,int(r["visits"]))
        info,first,rest,extra=evaluate(protected,ports,dict(family=family))
        print(family,info,extra[:2])
        dump(folder,"graph-"+family,[dict(pose=q,first=int(q in first),survives=int(q in rest))
                                     for q in sorted(ports)])


def main():
    folder=Path("work/preview") if "--live" in sys.argv else P
    initial(folder)
    cases,extras=[],[]
    frames={(*ident(m),m["stage"]):(m,d) for f in ["frozen","changed"] for m,d in frozen(folder/(f+".bin"))}
    for r in read(folder/"site-cases.csv"):
        if r["cohort"]=="earlier" or r["reason"]!="open":
            continue
        m,d=frames[(*ident(r),r["stage"])]
        protected=set().union(*rings(d,*poses(m)))
        ports={(i%132-55,i//132-76,h):(v,n) for i,h,s,v,n,t,g in m["access"]["sites"]}
        base={k:r[k] for k in ("cohort","group","trial","strict","stage","clock")}
        info,first,rest,extra=evaluate(protected,ports,base)
        extras.extend(extra)
        for event,choices in (("visit",first),("switch",rest)):
            if r[event+"_site"]:
                need(literal_eval(r[event+"_site"]) in {u[:2] for u in choices},base,event)
        cases.append(base|info)
    dump(folder,"graph-cases",cases)
    dump(folder,"graph-extras",extras)
    print(len(cases),"boards",len(extras),"new switch exclusions",
          sum(r["roots"]-r["first"] for r in cases),"additional first-visit exclusions")


if __name__=="__main__":
    main()
