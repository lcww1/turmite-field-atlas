"""Post hoc test. Pass -DCOLOUR42 when compiling upper42.cpp to work/colour42."""
from placement42 import *
def compare(i):
    path=Path('work/colours',str(i))
    paired=folder/str(i)
    prefix='work/pilot/walk' if pilot else 'work/run/walk' if live else 'report/raw/walk'
    if live:
        while not paired.exists():time.sleep(8)
    a,b=[v for v in records(prefix)if v['kind']in ('I','C')][i:i+2]
    u,x=cuts(R,a);v,y=cuts(R,b)
    top=lambda f:digitfield(f)[SIZE//2:]
    arg=struct.pack('<QQ',u,v)+top(x)
    if live and path.exists():out=path.read_bytes()
    else:out=subprocess.check_output(['work/colour42'],input=arg)
    text,d=out.split(b'END\n',1);need(d==top(y))
    result=[];sample=[]
    for line in text.splitlines():
        if line.startswith(b'B '):
            cols='same opposite links rank away closed ready keep'.split()
            sample.append(dict(block=i,**dict(zip(cols,map(int,line.split()[1:]),strict=True))))
        else:result.append(line)
    if pilot:
        print('Pilot',result[0],len(sample),'strata')
        return sample
    if live:
        full=paired.read_bytes().split(b'END\n',1)[0].splitlines()
        expected=[l for l in full if not l.startswith(b'W ')]
    else:
        expected=[]
        for kind in ('T','R','S'):
            for z in read('report/data/'+names[kind]+'42.csv'):
                if int(z['block'])==i:expected.append((kind+' '+' '.join(z[h]for h in labels[kind].split())).encode())
    need(expected==result)
    need(sum(r['closed'] for r in sample)==int(result[0].split()[-1]))
    print('Colour check',i,len(sample),sum(r['closed']for r in sample if r['same']==r['opposite']),sum(r['ready']for r in sample),flush=True)
    if live and not path.exists():path.write_bytes(out)
    return sample
if __name__=='__main__':
    if pilot:compare(0)
    else:
        Path('work/colours').mkdir(exist_ok=True,parents=True)
        table=[r for i in range(0,100,10)for r in compare(i)]
        f=Path('report/data/colour42.csv')
        if live:
            with f.open('w',newline='')as out:
                writer=csv.DictWriter(out,fieldnames=table[0],lineterminator='\n')
                writer.writeheader();writer.writerows(table)
        else:need([{k:str(v)for k,v in row.items()}for row in table]==read(f))
        print('All ten colour samples verified.')
