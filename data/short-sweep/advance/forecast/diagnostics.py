"""Supplementary matched contrasts and survivor area diagnostics.
Descriptive whole-cycle bootstrap, with resampling of the landmark mix."""
import csv, gzip
from collections import defaultdict
import numpy as np
from pathlib import Path

def read(name):
    with (gzip.open if name.endswith(".gz") else open)("output/test-"+name,"rt")as f:
        yield from csv.DictReader(f)

data=defaultdict(lambda:np.zeros((15,6),int))
for z in read("windows.csv.gz"):
    if z["kind"] not in ("control","event"):continue
    col=3*int(z["kind"]=="control")
    data[z["cycle"]][int(z["j"])-1,col:col+3]+=[1,int(z["alarm"]),int(z["flag"])]
arr=np.stack([data[c] for c in sorted(data)])
assert arr.shape==(488,15,6)
def calc(x):
    a=x.sum(axis=1)
    assert (x[:,:,3]>0).all() and (a[:,0]>0).all()
    answer=[]
    for k in (1,2):
        sensitivity=a[:,k]/a[:,0]
        matched=(x[:,:,0]*x[:,:,k+3]/x[:,:,3]).sum(axis=1)/a[:,0]
        answer.extend([sensitivity,matched,sensitivity-matched])
    return np.stack(answer,axis=1)
def summary(y,func,names):
    n=len(y)
    rng=np.random.default_rng(20261216)
    point=func(y.sum(axis=0,keepdims=True))
    values=[]
    for i in range(100):
        m=rng.multinomial(n,np.full(n,1/n),100)
        values.append(func(np.tensordot(m.astype(float),y,axes=1)))
    lo,hi=np.quantile(np.concatenate(values),(.025,.975),axis=0)
    for name,x,l,h in zip(names,point[0],lo,hi,strict=True):
        print(name,f"{x:.9f}",f"{l:.9f}",f"{h:.9f}")
summary(arr,calc,["alarm","alarm-matched","alarm-gap","flag","flag-matched","flag-gap"])
area=defaultdict(list)
for r in read("area.csv"):
    area[r["cycle"]].append([float(r[k])for k in ("pooled","fixed","own")])
a=np.stack([np.mean(area[k],axis=0)for k in sorted(area)])
def contrast(x):
    y=x/len(a)
    return np.column_stack((y,y[:,0]-y[:,1],y[:,0]-y[:,2]))
summary(a,contrast,["pooled","fixed","own","pool-minus-fixed","pool-minus-own"])

