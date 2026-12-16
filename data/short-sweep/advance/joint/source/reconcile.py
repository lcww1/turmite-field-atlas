"""Verify the physical joins, old inputs, complete-gap census and all aggregate tests."""
from pathlib import Path
import csv,gzip,hashlib,collections,sys

if not __debug__:raise RuntimeError("Use assertions")
keys="area opening closing V H sites32 I W B WB".split()
def stream(path):
    with (gzip.open(path,"rt") if path.endswith(".gz") else open(path)) as f:
        for row in csv.DictReader(f):
            yield {k:int(x) for k,x in row.items()}

def same(x,y):
    assert all(x[k]==y[k] for k in keys),(x,y)

def verified():
    new={z["area"]:z for z in stream("output/new.csv")}
    assert len(new)==len(list(stream("output/new.csv")))
    first=129999622124
    close=first-1
    area=6679851
    count=npos=0
    for row in stream("output/complete.csv.gz"):
        assert row["opening"]==close+1 and row["area"]==area+1
        close=row["closing"];area=row["area"]
        assert row["opening"]<=close<=180000000000
        if row["V"]:
            same(new[area],row)
            npos+=1
        else:
            assert row["H"]==0 and area not in new
        count+=1
    assert len(new)==npos
    receipt=Path("checks/horizon.log").read_text().splitlines()[-1]
    assert receipt.startswith(f"finished {first} 180000000000 first {first} final {close} complete {count} positive {npos} partial ")
    assert Path("checks/independent.log").read_text().splitlines()[-1]==f"closed {count}"
    print("Two complete replays",first,close,count,npos,"final area",area)
    hist={r["area"]:r for s in ("census","later") for r in stream("plans/"+s+".csv.gz")}
    assert len(hist)==55435
    for r in stream("output/recovered.csv"):
        a=r["area"]
        if a==6376630:
            same(r,next(stream("output/bridge.csv")))
            assert r["opening"]<120000000000<r["closing"] and r["closing"]+1==120001028624
        else:
            same(r,hist[a])
            assert r["W"]<hist[a]["joint"]
        hist[a]=r
    assert len(hist)==55436
    print("Earlier positives including 120B join",len(hist))
    assert not hist.keys()&new.keys()
    return dict(sorted((hist|new).items()))

def parent(r):
    v,h=r["V"],r["H"]
    l=v-h
    assert 0<=h<=v
    return (35*(3*l*l+4*h*h)+131)//132

def audit(data):
    results=[];fallback=[]
    for a,row in data.items():
        j=parent(row)
        v=row["V"];h=row["H"];s=row["sites32"];l=v-h
        b=row["B"];whole=row["W"]
        assert 0<j and max(whole,b)<=row["WB"]<=s
        assert row["I"]<=whole and row["opening"]<=row["closing"]
        results.append(dict(area=a,closing=row["closing"],V=v,H=h,L=l,sites32=s,W=whole,B=b,joint=j,
            ratio_direct=5*v*v/(11*s),ratio_joint=35*(3*l*l+4*h*h)/(132*s),
            spatial=j/max(whole,b),direct_slack=11*s-5*v*v))
        if whole<j:
            f={k:row[k] for k in "area V H W B core width height empty_edges min_ring".split()}
            f.update(joint=j,projection=2*max(f["width"],f["height"]))
            fallback.append(f)
    for p,subset in [
        ("historical",[z for z in results if z["area"]<6679852]),
        ("new",[z for z in results if z["area"]>=6679852]),
        ("all",results)]:
        bad=[z for z in subset if z["joint"]>max(z["W"],z["B"])]
        print(p,len(subset),"whole fails",sum(z["joint"]>z["W"] for z in subset),"spatial failures",[z["area"] for z in bad],
              "joint total fails",sum(z["joint"]>z["sites32"] for z in subset),"direct total fails",sum(z["direct_slack"]<0 for z in subset),
              "peak direct",max((z["ratio_direct"],z["area"]) for z in subset))
    ok=[z for z in fallback if z["B"]>=z["joint"]]
    missed=[z["area"] for z in ok if z["H"]!=z["V"] or z["H"]>10 or z["B"]<4*z["joint"]]
    assert all(z["projection"]<=z["B"] or z["empty_edges"] for z in fallback)
    print("Fallbacks",len(ok),"strong exceptions",missed)
    print("Missing edges",sum(z["empty_edges"]!=0 for z in ok),
          "least doubled span/J",min((z["projection"]/z["joint"],z["area"]) for z in ok))
    for path,rows in (("fallback.csv",fallback),("scores.csv.gz",results)):
        out="output/"+path
        with (gzip.open(out,"wt",newline="") if out.endswith(".gz") else open(out,"w",newline=""))as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n")
            w.writeheader();w.writerows(rows)

def terminal(data):
    spans={}
    for part in ["boundary","future"]:
        rows=list(stream(f"output/{part}.csv.gz"))
        missed=[];direct=[];whole=[];unclipped=[]
        counts=collections.Counter()
        for r in rows:
            a=r["area"]
            full=data[a]
            assert a not in spans and all(r[k]==full[k] for k in ("opening","closing","V","H"))
            spans[a]=r
            v0,h0,s0,v,h,s=(r[k]for k in "V0 H0 s0 V H s".split())
            assert s==full["sites32"] and s0+r["added"]==s+r["promoted"]
            vbar=v0+r["E"];hbar=h0+r["EH"]+r["converted"]
            assert hbar==h+r["lostH"] and vbar==v+r["lostV"]
            assert 0<=r["lostH"]<=r["lostV"]<=r["cap"]
            assert r["converted"]<=r["offers"]<=16*r["promoted"]
            j=parent(dict(V=vbar,H=hbar))
            assert j>=parent(r)
            if 5*v0*v0>11*s0:missed.append(a)
            if 5*vbar*vbar>11*s:direct.append(a)
            if j>s:whole.append(a)
            if j>max(full["W"],full["B"]):unclipped.append(a)
            for k in ("lostV","lostH","converted","promoted","changed","E"):
                counts[k]+=int(r[k]>0)
        print(part,len(rows),"prefix direct failed",len(missed),missed[:20],"direct upper",direct,"joint upper",whole,"upper on local pools",unclipped[:20],len(unclipped))
        print("Positive adjustments",counts)
    assert data.keys()==spans.keys()
    return spans

if __name__=="__main__":
    data=verified()
    audit(data)
    if "--early" not in sys.argv:terminal(data)
