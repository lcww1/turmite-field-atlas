"""Compare the independent upper predictor with the complete sample tables."""
from placement42 import *
def audit(i):
    prefix='work/pilot/walk'if pilot else 'work/run/walk'if live else 'report/raw/walk'
    file=Path(f'work/placement/{i}')
    if live:
        while len([z for z in records(prefix)if z['kind']in ('I','C')])<i+2:time.sleep(8)
    a,b=[v for v in records(prefix)if v['kind']in ('I','C')][i:i+2]
    u,x=cuts(R,a);v,y=cuts(R,b)
    top=lambda f:digitfield(f)[SIZE//2:]
    arg=struct.pack('<QQ',u,v)
    start=time.monotonic()
    r=subprocess.check_output(['work/upper42'],input=arg+top(x))
    text,d=r.split(b'END\n',1);need(d==top(y))
    if live or pilot:
        while live and not file.exists():time.sleep(5)
        src=file.read_bytes()if live else subprocess.check_output(['work/placement42'],input=arg+digitfield(x))
        full=src.split(b'END\n',1)[0].splitlines()
        expected=[l for l in full if not l.startswith(b'W ')]
    else:
        expected=[]
        for k in ('T','R','S'):
            for z in read('report/data/'+names[k]+'42.csv'):
                if int(z['block'])==i:expected.append((k+' '+' '.join(z[h]for h in labels[k].split())).encode())
    result=text.splitlines()
    if result!=expected:
        print('First differences',[(a,b)for a,b in zip(result,expected)if a!=b][:3])
        raise ValueError('upper prediction')
    print('Matched',i,len(result),result[0],round(time.monotonic()-start,2),flush=True)
if __name__=='__main__':
    if pilot:audit(0)
    else:
        for i in range(0,100,10):audit(i)
