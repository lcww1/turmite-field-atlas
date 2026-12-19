"""Compare the symbolic enumeration to an independent literal scanner."""
from pathlib import Path
import json,csv,subprocess,sys
p=Path(sys.argv[1])/'expansion/inputs/forks'
with open('direct.csv','w',newline='') as out:
    w=csv.writer(out,lineterminator='\n')
    w.writerow('length n moves sites strict load_long load_short max_long max_short'.split())
    for d in (16,18):
        r=json.loads(Path('shell-'+str(d)+'.json').read_text())
        e=json.loads((p/(r['original']+'.json')).read_text())
        strings=[str(i%2)+' '+(text or '-') for row in e['rows'] for i,text in enumerate(row)]
        for n in (500,501,513,1024):
            payload=' '.join(map(str,[e['word'],r['short'],*e['first'][1:],*e['delta'],len(strings),n,r['atom']]))+'\n'+'\n'.join(strings)+'\n'
            data=list(map(int,subprocess.check_output([sys.argv[2]],text=True,input=payload).split()))
            assert data[1]==r['sides']*(n-2*r['L'])+r['corners']
            for j,word in enumerate((e['word'],r['short'])):
                z=r['results'][word]
                a,b,c=z['twice_load']
                assert 2*data[3+j]==a*n*n+b*n+c
                assert data[5+j]==max(h[0]*n+h[1] for h in z['best'].values())
            w.writerow([d,n,*data])
            print(d,n,*data,flush=True)
