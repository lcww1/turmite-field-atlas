"""The shared tile. Three short physical trips and a one-digit control."""
from pathlib import Path
import json
from blank35 import H,move,must
from links32 import cycle,initial
C,W=(44,0,2),(-45,46,3)
K=132*77+55+45
def literal(d):
    p=H;tr=[];f=d.copy()
    while True:
        x,y,h=p;v=initial(f,p)
        must(-55<=x<=76 and -76<=y<=75 and len(tr)<40128)
        tr.append((*p,v));f[132*(y+76)+x+55]=(v+1)%10
        p=move(p,v)
        if p==H:return tr,f
def status(d):
    a,b=[cycle(d,q)for q in (C,W)]
    return int(H in a),int(H in b),int(C in b),len(a),len(b)
def changes(d,tr):
    f=d.copy();out=[];before=status(f)
    for j,(x,y,h,c) in enumerate(tr):
        i=132*(y+76)+x+55
        must(f[i]==c);f[i]=(c+1)%10
        if c not in (0,4):continue
        now=status(f)
        if before[:3]!=now[:3]:
            out.append((j,*now))
        before=now
    return out,status(f)
def run():
    data=json.loads((Path(__file__).parent/'tile35.json').read_text())
    fields=[bytearray.fromhex(row['digits']) for row in data]
    must([r['home']for r in data]==[34426230198792,34674517095072,34674517095452])
    runs=[literal(d)for d in fields]
    must([len(tr)for tr,_ in runs]==[580,380,380] and runs[1][1]==fields[2])
    must([f[K]for f in fields]==[9,0,0])
    old=[cycle(runs[0][1],p)for p in (C,W)]
    must(old==[cycle(fields[1],p)for p in (C,W)] and list(map(len,old))==[8,828])
    must(set(p[:2]for p in old[0])&set(p[:2]for p in old[1])=={(45,1)})
    trace=[v[:3]for v in runs[2][0]]
    must(trace[182:190]==old[0][2:]+old[0][:2])
    must(runs[0][0][206]==(45,1,2,9) and runs[2][0][186]==(45,1,2,0) and runs[2][0][188]==(*C,6))
    results=[]
    L=K-3*132
    must([f[L]for f in fields]==[9,0,0])
    expect={(9,9):(186,193,199),(7,9):(193,199),(9,7):(186,199),(7,7):(199,)}
    for seed,lower in expect:
        for j,(board,(actual,end)) in enumerate(zip(fields,runs)):
            d=board.copy();d[K]=(seed+int(j>0))%10
            d[L]=(lower+int(j>0))%10
            tr,f=literal(d)
            must([r[:3] for r in tr]==[r[:3] for r in actual])
            must(f[:L]+f[L+1:K]+f[K+1:]==end[:L]+end[L+1:K]+end[K+1:])
            must(f[L]==(lower+1+int(j==2))%10)
            must(f[K]==(seed+1+int(j==2))%10)
            must(changes(board,actual)==changes(d,tr) or j==2)
            if j==2:
                events,final=changes(d,tr)
                must(tuple(e[0]for e in events)==expect[seed,lower])
                goal=(0,0,1,856,856) if seed!=lower else (0,0,0,12,844) if seed==9 else (0,0,0,28,828)
                must(final==goal)
                results.append((seed,lower,events,final))
    return results
if __name__=='__main__':
    for seed,lower,events,final in run():print('Initial digits',seed,lower,'changes',events,'at home',final)
