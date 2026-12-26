"""Additional necessary conditions from a set of compulsory sites.
A pruning decision includes an explicit vertex cut and an independent reachability check."""
from routes31 import *


def capacity_test(G,ports,targets,reverse=False):
    # Forward paths include the initial departure from H when H is itself
    # exposed. For returns, H is the end pose, so charge no departure there.
    budget={v:n-1 for v,(_,n) in ports.items()}
    if reverse:
        budget.pop(H,None)
    free=avoiding(G,set(budget))
    todo={p for p in targets if p!=H and ports[p][1]>int(reverse)}
    todo-={v for u in free for v in G[u] if v in todo}
    if not todo:
        return {}
    ids={v:i*2 for i,v in enumerate(set(G)|set(ports)|{H}|{v for vs in G.values() for v in vs})}
    adj=[[] for _ in range(2*len(ids))]
    initial=[]
    def arc(u,v,n):
        k=len(initial)
        adj[u].append((v,k))
        adj[v].append((u,k+1))
        initial.extend([n,0])
    for v,i in ids.items():
        arc(i,i+1,budget.get(v,7))
        for u in G[v]:
            arc(i+1,ids[u],7)
    ans={}
    for z in todo:
        needed=ports[z][1]-int(reverse)
        source=ids[H]
        stop=ids[z]
        flow=0
        residual=initial.copy()
        while flow<needed:
            via=[None]*len(adj)
            via[source]=(-1,-1)
            queue=[source]
            for u in queue:
                for v,k in adj[u]:
                    if residual[k] and via[v] is None:
                        via[v]=u,k
                        queue.append(v)
                if via[stop] is not None:
                    break
            if via[stop] is None:
                cut=sorted(v for v in budget if via[ids[v]] is not None and via[ids[v]+1] is None)
                # Independent certificate. No dependence on flow optimality.
                need(sum(budget[v] for v in cut)==flow<needed and z not in cut)
                need(z not in avoiding(G,set(cut)))
                ans[z]=(needed,flow,cut)
                break
            delta=needed-flow
            u=stop
            while u!=source:
                u,k=via[u]
                delta=min(residual[k],delta)
            u=stop
            while u!=source:
                u,k=via[u]
                residual[k]-=delta
                residual[k^1]+=delta
            flow+=delta
    return ans


def assess(blocked,ports,base):
    first,loss,G,R=test(blocked,ports)
    smaller={i:(h,v,n) for (x,y,h),(v,n) in ports.items() for i in [ix(x,y)]}
    result=chains(smaller)
    old={(i%132-55,i//132-76,smaller[i][0]) for i in result["winners"]}
    remain=old-set(loss)
    forward=capacity_test(G,ports,remain)
    backward=capacity_test(R,ports,remain,True)
    final=remain-set(forward)-set(backward)
    rows=[]
    for tag,removed in (("entry",forward),("return",backward)):
        for v,(n,cap,cut) in sorted(removed.items()):
            rows.append(base|dict(direction=tag,target=v,needed=n,capacity=cap,
                                   width=len(cut),certificate=str([(z,ports[z][1]-1) for z in cut])))
    return dict(ports=len(ports),roots=len(old),first=len(first),chain=len(old),
                graph=len(remain),cut=len(final),entry=len(forward),exit=len(backward)),final,rows


def physical(folder,at_end=False):
    from observe import records as snapshots
    root=P if at_end else LOCK
    stamp=next(reversed(list(snapshots("report/raw/walk")))) if at_end else seed()
    d=digitfield(cuts("RLLLLRRRRR",stamp)[1])
    out=[]
    for family in ("junction","next-ports"):
        poses0=[(47,10,3),(47,9,0),(47,10,1),(47,11,2)] if family=="junction" else [
            literal_eval(r["seed"]) for r in read(root/"next-loops.csv")]
        protected=set().union(*(set(orbit(z,d)) for z in poses0))
        ports={}
        for r in read(root/(family+".csv")):
            if family=="junction":
                q=literal_eval(r["port"])
                v=int(r["initial"])
            else:
                q=tuple(int(r[c]) for c in ("x","y","h"))
                v=int(r["digit"])
            need(v==d[ix(*q[:2])])
            ports[q]=(v,int(r["visits"]))
        info,final,cert=assess(protected,ports,dict(family=family))
        print("end" if at_end else "start",family,info)
        out.extend(dict(family=family,pose=q,retained=int(q in final)) for q in sorted(ports))
        if cert:
            dump(folder,("end-" if at_end else "start-")+family+"-cuts",cert)
    dump(folder,("end-" if at_end else "start-")+"survivors",out)


def main():
    folder=Path("work/preview") if "--live" in sys.argv else P
    physical(folder)
    if folder==P:
        physical(folder,True)
    rows,certs=[],[]
    frames={(*ident(m),m["stage"]):(m,d) for f in ["frozen","changed"] for m,d in frozen(folder/(f+".bin"))}
    for r in read(folder/"site-cases.csv"):
        if r["cohort"]=="earlier" or r["reason"]!="open":
            continue
        m,d=frames[(*ident(r),r["stage"])]
        protected=set().union(*rings(d,*poses(m)))
        ports={(i%132-55,i//132-76,h):(v,n) for i,h,s,v,n,t,g in m["access"]["sites"]}
        base={k:r[k] for k in ("cohort","group","trial","strict","stage","clock")}
        info,final,cert=assess(protected,ports,base)
        if r["switch_site"]:
            need(literal_eval(r["switch_site"]) in {u[:2] for u in final},base,r["switch_site"])
        certs.extend(cert)
        rows.append(base|info)
    dump(folder,"capacity-cases",rows)
    dump(folder,"capacity-cuts",certs)
    print(len(rows),"boards",len(certs),"cuts",sum(r["graph"]-r["cut"] for r in rows),
          "further exclusions",Counter(c["direction"] for c in certs))


if __name__=="__main__":
    main()
