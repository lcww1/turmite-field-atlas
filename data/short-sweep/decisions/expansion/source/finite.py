"""Compare finite literal counts with limiting predictions at continuity points."""
from analysis import *
import subprocess,math
def main():
    assert __debug__ and len(sys.argv)==2
    laws=rows('output/laws.csv')
    lookup={r['word']:r['positive_mass'] for r in rows('output/waves.csv')}
    results=[]
    for r in rows('output/reduced.csv')+rows('output/twin.csv'):
        if r['word']!='LLRLRRLL' or r['rate']!='1/6':continue
        s=json.loads(Path('reduced',r['name']+'.json').read_text())
        assert s['head']==[0,0,0,1] and s['rule']==r['word']
        mass=lookup[r['source']]
        mixture=[l for l in laws if l['discovery']=='1/6' and l['positive_mass']==mass]
        inputs=[s['rule'],str(len(s['cells']))]+[' '.join(map(str,c)) for c in s['cells']]
        lines=subprocess.check_output([sys.argv[1]],text=True,input='\n'.join(inputs)+'\n').splitlines()
        assert len(lines)==15
        for line in lines:
            t,area,level,m,f,x,y,h=map(int,line.split())
            q=math.sqrt(1-level/10000)
            total=0.0
            for seg in mixture:
                a,b,w=[float(Fraction(seg[k])) for k in ('u_lo','u_hi','weight')]
                if a==b:
                    assert abs(a-q)>.00001
                    total+=w*(a<q)
                else:
                    total+=w*max(0,min(1,(q-a)/(b-a)))
            results.append(dict(seed=r['name'],steps=t,discoveries=area,delta=Fraction(level,10000),
                misses=m,fifth=f,x=x,y=y,heading=h,observed=f'{m/t:.8f}',limit=f'{total:.8f}'))
    assert len(results)==30
    save('output/finite.csv',results)
if __name__=='__main__':main()
