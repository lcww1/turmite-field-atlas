"""Forecast immediate membership after every switch on a forced chain.
No clocks, later boards, sampled walks, or future reads enter this function."""
from walk21 import opposite
from observe import need

HOME=(0,0,0)

def forecast(paths,ports,cycles,targets):
    # ports maps a row-major site to (pose, initial cost).
    fixed={}
    for ring in cycles:
        for i,p in enumerate(ring):
            need(p not in fixed and p!=HOME)
            fixed[p]=ring[(i+1)%len(ring)]
    need(all(t in fixed for t in targets))
    result={}
    for part in paths:
        # The unobserved rest of the home cycle runs back to the root.
        # Replace it by one vertex. If the root itself is HOME, the extra
        # vertex subdivides its incoming edge and has identical membership.
        exposed=[ports[i][0] for i in part]
        need(not set(exposed)&set(fixed) and HOME not in exposed[1:])
        cost=[ports[i][1] for i in part]
        n=min(cost)
        special=None
        changed={special:exposed[0]}
        for x,y in zip(exposed,exposed[1:]+[special]):
            changed[x]=y
        predictions=[]
        for k,u in enumerate(exposed):
            if cost[k]!=n:
                continue
            v=opposite(u)
            need(v in fixed and v not in changed)
            changed[u],changed[v]=fixed[v],changed[u]
            visit={special}
            pose=changed[special]
            while pose!=special:
                need(pose not in visit)
                visit.add(pose)
                pose=changed[pose] if pose in changed else fixed[pose]
            predictions.append((k,sum((1<<i) for i,t in enumerate(targets) if t in visit)))
        result[part[cost.index(n)]]=predictions
    return result
