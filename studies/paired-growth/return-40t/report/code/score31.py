"""Forecast scores. Compare the fixed lists with the physical events.
Use the same clock for each method. Missing outcomes do not count as misses."""
from sites30 import *
from ast import literal_eval
from forced30 import analyse
from tables30 import blocks
import paths31


def evaluate(base):
    frozen_at = {(*ident(m),m["stage"]):(m,d)
                 for f in ("frozen","changed") for m,d in frozen(base/(f+".bin"))}
    fields = iter(blocks(base / "site-before.bin"))
    records = []
    totals = defaultdict(Counter)
    paths = []
    for r in read(base/"site-cases.csv"):
        pre = bytearray(next(fields)) if r["switch_clock"] else None
        if r["reason"]!="open" or r["cohort"]=="earlier":
            continue
        idx = (*ident(r),r["stage"])
        m,d = frozen_at[idx]
        a = m["access"]
        basic = {k:r[k] for k in ("cohort","group","trial","strict","stage","clock")}
        ports={j:(h,v,n) for j,h,s,v,n,t,g in a["sites"]}
        side={j:s for j,h,s,v,n,t,g in a["sites"]}
        need(paths31.chains(ports)=={k:a[k] for k in ("paths","cycles","prior","winners")})
        before,ruled=analyse(ports)
        roots={path[0] for path in a["paths"]}
        need(roots==set(ports)-before.keys())
        need(set(a["prior"])==set(ports)-ruled.keys())
        need(set(a["winners"])<=set(a["prior"]))
        bysite={}
        for i,part in enumerate(a["paths"]+a["cycles"]):
            for j in part:
                bysite[j]=part
            lead=a["winners"][i] if i<len(a["paths"]) else None
            paths.append(basic|dict(component=i,length=len(part),
                    root=point(part[0]) if lead is not None else "",
                    poses=str([(j%132-55,j//132-76,ports[j][0]) for j in part]),
                    costs=str([ports[j][2] for j in part]),
                    upstream=sum(j in a["prior"] for j in part),
                    winner=point(lead) if lead is not None else ""))
        count=Counter(boards=1,sites=len(ports),prior_left=len(a["prior"]),
                      left=len(a["winners"]),cycles=len(a["cycles"]),
                      chains=len(a["paths"]),long=sum(len(v)>=3 for v in a["paths"]),
                      stricter=int(len(a["prior"])>len(a["winners"])))
        details=dict(n=len(ports),prior=len(a["prior"]),full=len(a["winners"]))
        for act,models in [("visit",("visit","route_visit","order_visit","visit31")),
                           ("switch",("switch","prior31","switch31","route_switch","route31"))]:
            target = ix(*literal_eval(r[act+"_site"])) if r[act+"_clock"] else None
            if target is not None:
                count["switches" if act=="switch" else "visits"]+=1
                need(target in (roots if act=="visit" else set(a["winners"])),idx,act,target)
            details[act+"_site"] = r[act+"_site"]
            for method in models:
                pick=a[method][0] if a[method] else None
                details[method+"_guess"]=point(pick) if pick is not None else ""
                if target is None:
                    continue
                need(pick is not None)
                count[method+"_hit"]+=int(pick==target)
                count[method+"_side"]+=int(side[pick]==side[target])
                count[method+"_top3"]+=int(target in a[method][:3])
            if target is None:
                continue
            for new,old in ([("visit31","order_visit"),("visit31","visit")] if act=="visit" else
                            [("switch31","prior31"),("switch31","switch"),("route31","route_switch")]):
                label=new+"_vs_"+old
                count[label+"_gains"]+=int(a[new][0]==target!=a[old][0])
                count[label+"_losses"]+=int(a[old][0]==target!=a[new][0])
                count[label+"_changed"]+=int(a[new][0]!=a[old][0])
            if act!="switch":
                continue
            # Check every read on the winning path, including the suffix
            # after the first switch. The departure still takes the old turn.
            tr=home(pre.copy())
            path=bysite[target]
            where=path.index(target)
            delta=int(r["switch_clock"])-int(r["switch_home"])
            first=delta-where
            need(0<=first and first+len(path)<=len(tr),idx,delta,where)
            current=ports[target][2]
            changes=[]
            for i,j in enumerate(path):
                x,y,h,v=tr[first+i][:4]
                need(ix(x,y)==j and h==ports[j][0] and v==(ports[j][1]+current-1)%10,
                     idx,point(j),tr[first+i],ports[j],current)
                need((v in (0,4))==(ports[j][2]==current))
                if v in (0,4):
                    changes.append(i)
            need(changes[0]==where)
            count["winner_long"]+=int(len(path)>=3)
            count["winner_downstream"]+=int(where>0)
            count["winner_multiple"]+=int(len(changes)>1)
            count["winner_adjacent"]+=int(where+1 in changes)
            held=int(r["retained"])
            called=int(target in a["hold31"])
            count["held"]+=held
            count["hold_calls"]+=called
            count["hold_true"]+=held*called
            count["hold_correct"]+=int(held==called)
            count["always_lost"]+=int(not held)
            count["lost_then_back"]+=int(held and bool(r["cut_after"]))
            details.update(path_len=len(path),root=point(path[0]),winner_offset=where,
                           amount=current,changes=str(changes),first_cut=r["cut_after"],
                           hold_call=called,held=held,after_six="")
            if delta+7<len(tr):
                g=pre.copy()
                for x,y,h,v,*_ in tr[:delta+7]:
                    j=ix(x,y)
                    need(g[j]==v)
                    g[j]=(v+1)%10
                bit=1 if side[target]==1 else 2
                linked=int(bool(mask(rings(g,*poses(m)))&bit))
                details["after_six"]=linked
                count["delayed"]+=1
                count["delayed_yes"]+=linked
                count["delayed_held"]+=held
                count["delayed_true"]+=linked*held
                count["delayed_correct"]+=int(linked==held)
                count["delayed_baseline"]+=int(not held)
        records.append(basic|details)
        for sample in (["extra"] if r["group"]=="extra" else ["all"]+(["primary"] if int(r["strict"]) else [])):
            totals[r["cohort"],sample,r["stage"]].update(count)
    need(next(fields,None) is None)
    columns=sorted(set().union(*(set(v) for v in totals.values())))
    keys=dict.fromkeys(k for r in records for k in r)
    dump(base,"chain-cases",[keys|r for r in records])
    dump(base,"chain-paths",paths)
    dump(base,"chain-summary",[dict(cohort=c,sample=s,stage=h,**{k:v[k] for k in columns})
                              for (c,s,h),v in sorted(totals.items())])
    print(len(records),"eligible boards",len(paths),"components. Checked all observed path reads.")
    for (c,s,h),v in sorted(totals.items()):
        if h=="C" and s!="all":
            print(c,s,*(v[k] for k in ["sites","prior_left","left","visits","visit31_hit",
                     "switches","switch_hit","prior31_hit","switch31_hit","held","hold_correct","delayed_correct"]))


if __name__=="__main__":
    evaluate(Path("work/preview") if "--live" in sys.argv else P)
