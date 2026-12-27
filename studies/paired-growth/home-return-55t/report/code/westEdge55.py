"""Reconcile layer-16 contacts with two independent data sources."""
from guards import *
import sys,csv
def main():
    raw=[q for q in records('report/raw/walk')if q['kind']in ('I','C')]
    f=board(raw[0]);g=board(raw[-1])
    cells=ring(16)
    for i in range(16):need(all(f[x]==g[x]for x in ring(i)),i)
    reg=[];d=f.copy()
    with open('report/raw/walk.outer')as fp:
        for a in csv.DictReader(fp):
            s=int(a['x']),int(a['y'])
            if s not in cells:continue
            c=d[s]%10
            need(int(a['colour'])==c)
            d[s]+=1
            reg.append(dict(**a,after=d[s]%10,flipped=int(R[c]!=R[d[s]%10]),next_switch=int(d[s]%10 in (0,4))))
    need(all(d[x]==g[x]for x in cells))
    file='westEdge55.csv'
    if '--write'in sys.argv:save(file,reg)
    need(read(P/file)==[{k:str(v) for k,v in a.items()}for a in reg])
    print('Layer 16',len(reg),'departures over',len({q['home'] for q in reg}),'trips. Switches',sum(q['flipped']for q in reg),'due next',sum(q['next_switch']for q in reg))
if __name__=='__main__':main()
