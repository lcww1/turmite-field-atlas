"""Compare complete prefixes before loss and after repair, with heading preserved."""
from score60 import *
import ast
def main():
    selected=defaultdict(list)
    for q in parse(out/'survival60.csv'):
        if q['state']=='restored':selected[int(q['home'])].append(q)
    boards={}
    for u,k,d in iter_unpack('<QQ20064s',decompress(STORE.read_bytes())):
        if u in selected:boards[u]=d
    for u,v,k,m,d in iter_unpack('<QQQI20064s',decompress((P/'witness/five60.gz').read_bytes())):
        if u in selected:boards[u]=d
    cases=[];edits=[]
    for u,group in sorted(selected.items()):
        for q in group:
            z=ast.literal_eval(q['z']);t=int(q['opening'])
            b=bytearray(boards[u]);p=H;present=False;breaks=[];restores=[];first=None
            for j in range(u,int(q['close'])):
                v=p;c=b[idx(p)];p=step(b,p,True)
                if j<t or c not in(0,4):continue
                path=ring(b)
                if z in path:
                    route=path[:path.index(z)]
                    if j==t:first=route
                    if not present:
                        if j>t:restores.append(j)
                        last=route
                    check(last==route)
                elif present:breaks.append(j)
                present=z in path
            check(p==H and present and first and len(breaks)==len(restores) and breaks[0]-t==int(q['delay']))
            check([len(first),len(last)]==[int(q['distance']),int(q['at_close'])])
            lead=next((i for i,(a,b)in enumerate(zip(first,last))if a!=b),min(len(first),len(last)))
            tail=0
            while lead+tail<min(len(first),len(last)) and first[-tail-1]==last[-tail-1]:tail+=1
            same=len(last)==len(first)
            if same:
                for i,(a,b)in enumerate(zip(first,last)):
                    if a!=b:edits.append(dict(opening=t,who=q['who'],target=z,offset=i,initial=a,final=b))
            cases.append(dict(who=q['who'],home=u,opening=t,target=z,cut=breaks[0],first_return=restores[0],last_return=restores[-1],
                disruptions=len(breaks),absent=sum(v-w for w,v in zip(breaks,restores)),distance=len(first),final=len(last),
                change=len(last)-len(first),same_length=int(same),same_prefix=int(first==last),
                lead=lead,tail=tail,different=sum(a!=b for a,b in zip(first,last))if same else '',next_read=q['next_read']))
    for n,v in [('restored',cases),('replaced',edits)]:
        if v:save(n,list(v[0]),v)
    print('Restoration lengths, identical routes',Counter((q['who'],q['same_length'],q['same_prefix'])for q in cases))
    print('Most intervening cuts',max(q['disruptions']for q in cases),'absent range',min(q['absent']for q in cases),max(q['absent']for q in cases))
if __name__=='__main__':main()
