"""Physical comparisons and the two edited-board enumerations."""
from pathlib import Path
import sys,subprocess
from collections import Counter
from race29 import dump
from named33 import historic,chain,need,A,B
sys.path.insert(0,'report/examples')
from all_digits import all_results
from check import poses,make,certify,transfer,key,C,W,site
from passage34 import edits
H=(0,0,0)
K=(48,10,0)
def segment(tr,start,end):
    a=[z[:3] for z in tr]
    i=a.index(start)
    j=a.index(end,i+1) if end!=H else len(a)
    word=[p[2]for p in a[i+1:j]+[end]]
    dx=end[0]-start[0];dh=(end[2]%2)-(start[2]%2)
    need(len(word)==4*word.count(1)-2*dx-dh)
    return dict(offset=i,moves=len(word),east=word.count(1),squares=sum(
       a[m][:2]==a[m+4][:2] for m in range(i,j-4)))
def physical(prior):
    e,s,d,r,n,end=historic(not prior)
    result=[]
    f=bytearray((A/'pair24.bin').read_bytes())
    t=23613960091888
    for j,size in enumerate((1300,1220)):
        a=chain.home(f)
        need(len(a)==size)
        z=segment(a,K,W)
        need(z['moves']==(269,277)[j] and z['offset']==(284,236)[j])
        result.append(dict(home=t,way='marker-west',**z))
        t+=len(a)
    for v in e:
        if v['target']!='centre' or not v['physical']:continue
        t=v['home']
        a=chain.home(d[t].copy())
        need(v['entry']==segment(a,C,H)['offset'])
        result.append(dict(home=t,way='home-centre',**segment(a,H,C)))
        if W in [p[:3]for p in a[v['entry']:]]:
            result.append(dict(home=t,way='centre-west',**segment(a,C,W)))
    print('Physical',[(w,[x['moves']for x in result if x['way']==w]) for w in ('marker-west','home-centre','centre-west')])
    if not prior:dump(B,'passages34',result)
def main():
    ds,paths,base,patterns=certify()
    transfer(ds,paths)
    cellRows=[]
    for i in range(6):
        k=key(i);a,b=ds
        u=[j for j,(p,_,_) in enumerate(paths[0][:-1])if site(p)==k]
        v=[j for j,(p,_,_) in enumerate(paths[1][:-1])if site(p)==k]
        need(a[k]+len(u)==b[k])
        cellRows.append(dict(gate=i+1,x=k%132-55,y=k//132-76,before=a[k],first=u,after=b[k],second=v))
    dump(B,'switches34',cellRows)
    dump(B,'patterns34',[dict(mask=m,loops=m.bit_count(),moves=t,choices=n)for m,t,n in patterns])
    a=[]
    for j,(d,path) in enumerate(zip(ds,paths)):
        for x,y,c,v,t in edits(d,path):
            a.append(dict(board=j+1,x=x,y=y,old=c,new=v,end=t))
    dump(B,'edits34',a)
    allrows=[]
    for j,r in enumerate(all_results()):
        group=Counter()
        for (s,n,m),v in r.items():
            need(s=='west' and (n-177)%4==0)
            group[n,int(m!=-1)]+=v
        for (n,regular),v in sorted(group.items()):
            allrows.append(dict(board=j+1,moves=n,regular=regular,settings=v))
    dump(B,'million34',allrows)
    actual=subprocess.check_output(['work/million34'],input=b''.join(ds)).decode().splitlines()
    need(actual==[','.join(map(str,r.values())) for r in allrows])
    print('Both complete enumerations agree',len(actual),'bins.')
    physical('--prior' in sys.argv)
if __name__=='__main__':main()
