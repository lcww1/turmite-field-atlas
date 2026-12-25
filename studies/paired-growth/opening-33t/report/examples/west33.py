"""Three complete trips from one board. No compiler or external dependencies."""
from pathlib import Path
import json
from links32 import H,check,cycle,initial
C=(44,0,2); W=(-45,46,3)
def replay():
    packet=json.loads(Path(__file__).with_suffix(".json").read_text())
    d=bytearray(map(int,"".join(packet["board"])))
    time=packet["home"];p=H;paths=[];events=[]
    old=[q in cycle(d,H)for q in (C,W)]
    check(old==[False,False] and len(cycle(d,C))==1036 and W in cycle(d,C))
    for length in (108,1100,1212):
        path=[]
        while True:
            x,y,h=p
            check(-55<=x<=76 and -76<=y<=75 and len(path)<length)
            k=132*(76+y)+x+55
            digit=d[k];path.append((p,digit,time))
            d[k]=(digit+1)%10
            if digit in (0,4):
                reachable=set(cycle(d,H))
                new=[q in reachable for q in (C,W)]
                for q,a,b in zip((C,W),old,new):
                    if a!=b:events.append((time,q,b,p))
                old=new
            h=(h+(1 if "RLLLLRRRRR"[digit]=="R" else -1))%4
            p=x+(0,1,0,-1)[h],y+(1,0,-1,0)[h],h
            time+=1
            if p==H:break
        check(len(path)==length)
        paths.append(path)
    check(events==[(32738252713701,C,True,(15,2,1)),(32738252713701,W,True,(15,2,1)),
        (32738252715866,W,False,(45,-1,0)),(32738252715877,C,False,(39,-4,3))])
    check(len(cycle(d,C))==52 and len(cycle(d,W))==828 and W not in cycle(d,C))
    passages=[]
    for tr in paths[1:]:
        pos=[z[0]for z in tr]
        i=pos.index(C);j=pos.index(W)
        check(pos.count(C)==pos.count(W)==1 and j-i==301)
        passages.append(tr[i:j+4])
    x,y=passages
    check([row[1:]for row in (x[0],y[0],x[301],y[301])]==
         [(1,32738252713912),(2,32738252715064),(4,32738252714213),(5,32738252715365)])
    check(x[302][0]==(-45,45,2) and y[302][0]==(-45,47,0) and y[303]==((-46,47,3),2,32738252715367))
    different=[j for j in range(302) if x[j][0]!=y[j][0]]
    check(different==list(range(8,19))+list(range(107,271))+list(range(274,299)))
    check([j for j in range(302) if x[j][0]==y[j][0] and
           (1<=x[j][1]<=4)!=(1<=y[j][1]<=4)]==[7,106,273,301])
    return paths,passages,events,d

if __name__=="__main__":
    tr,a,e,_=replay()
    print("Verified",sum(map(len,tr)),"moves. Two 301-move passages. 200 different poses.")
    for r in a:print("Centre",r[0],"west",r[301],"next two",r[302:304])
    print("Membership changes",e)
