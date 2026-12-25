"""Check alternative subsets of the four writes on each observed four-step
centre episode, compare earlier squares, and export the actual chronology."""
from named33 import *
sys.path.insert(0,'report/examples')
from squares import bridge
from layouts import results
def main():
    e,s,d,ranks,n,end=historic()
    rows=[];controls=[];historic4=[]
    for v in e:
        if v['target']!='centre':continue
        t=v['home']
        if v['moves']==4 and v['joins']:
            f=d[t];seq=chain.home(f.copy())
            truth=[]
            for m in range(16):
                g=f.copy()
                for j,(x,y,h,c)in enumerate(seq):
                    if m>>j&1:g[chain.ix(x,y)]=(c+1)%10
                orbit=chain.ring(g,H)
                if chain.CENTRE in orbit:truth.append(m)
                controls.append(dict(home=t,mask=m,length=len(orbit),offset=orbit.index(chain.CENTRE) if m in truth else 0))
            label='other'
            for k,cond in [('middle',lambda m:m&6),('outer',lambda m:m&9),('blocked',lambda m:m&6 and (m&9)!=9)]:
                if truth==[m for m in range(16)if cond(m)]:label=k
            historic4.append(dict(home=t,reads=''.join(str(z[3])for z in seq),outcome=v['outcome'],pattern=label,attached=len(truth)))
        if t<33*10**12:continue
        ul=[a for a in s if a['home']==t and a['target']=='centre']
        if not ul and not v['physical']:continue
        rows.append(dict(home=t,trip=ranks[t]-ranks0+1,length=v['moves'],radius_in=v['radius_before'],
            radius_out=v['radius_after'],joins=v['joins'],cuts=v['cuts'],first=ul[0]['clock'] if ul else '',
            last=ul[-1]['clock'] if ul else '',outcome=v['outcome'],physical=t+v['entry'] if v['physical']else ''))
    for i,m,a,b,c,h,k,j in bridge():
        t=(33351939859876,33351939859900)[i]
        need(next(z for z in controls if z['home']==t and z['mask']==m)==dict(home=t,mask=m,length=k,offset=j))
    need(sum(r['joins'] for r in rows[:12])==25 and rows[12]['outcome']=='ready'
         and rows[13]['physical']==33351939860164)
    dump(B,'squares34',historic4)
    dump(B,'masks34',controls)
    dump(B,'centre34',rows)
    dump(B,'layouts34',list(results()))
    print('Four-move episodes',len(historic4),'current centre trips',len(rows))
if __name__=='__main__':
    ranks0=sum(int(q['trip_count'])for q in read(A/'prior-blocks33.csv'))
    main()
