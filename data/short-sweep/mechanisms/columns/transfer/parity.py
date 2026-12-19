"""After scoring, reduce the locked residue tables and replay the four incoming strips."""
import csv,gzip,json,sys,hashlib
from pathlib import Path
tables=json.load(open('locked.json'))
root=Path(sys.argv[1])
small={}
for k,(word,rows) in enumerate(tables.items()):
    assert rows.pop('all')['size']==0
    assert len(rows)==[4,182][k]
    assert len(set(v['seq']for v in rows.values()))==2
    selected={}
    for distance in [0,1]:
        r=rows[str(distance)]
        others=[v for t,v in rows.items() if int(t)%2==distance]
        assert all(all(v[key]==r[key] for key in ('seq','first','approach','size')) for v in others)
        cells={(a,b):z for a,b,z in r['first']}
        assert len(cells)==len(r['first'])
        x,y,h=r['approach']
        virgin=0
        for z in bytes.fromhex(r['seq']):
            c=cells[x,y]
            assert c==z
            virgin+=c==0
            cells[x,y]=1+c%21
            h=(h+(1 if word[c%21]=='R' else 3))&3
            x+=(0,1,0,-1)[h]
            y+=(1,0,-1,0)[h]
        assert (x,y,h)==(0,0,[1,3][k]) and len(r['seq'])==2048
        selected[distance]=dict(r,n=sum(v['n'] for v in others))
        print(word,distance,'start',r['approach'],'cells',len(cells),'virgins',virgin)
    small[word]=selected
    src=root/word
    test=(src/'test.bin').read_bytes()
    train=(src/'train.bin').read_bytes()
    assert len(train)==1024*sum(v['n'] for v in rows.values())
    T=list(csv.DictReader(open(src/'edges.csv')))
    for which,data in [('1',train),('2',test)]:
        stack=[int(v['distance'])%2 for v in T if v['capture']==which]
        assert b''.join(bytes.fromhex(selected[i]['seq']) for i in stack)==data
    print('test',len(test)//1024,hashlib.sha256(test).hexdigest())
    dest=Path(str(k+1)+'-new.csv.gz')
    dest.write_bytes(gzip.compress(('t,area,x,y,h,prior,distance,begin,capture\n'+''.join(','.join(v.values())+'\n' for v in T if int(v['t'])>7000000000)).encode(),mtime=0))
    Path(str(k+1)+'-timing.log').write_bytes((src/'timing').read_bytes())
Path('parity.json').write_text(json.dumps(small,separators=(',',':'))+'\n')
