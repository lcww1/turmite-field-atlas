"""Independently check the saved splices and the budgets after each block.
Use --collect only in the original work directory or after a fresh --deep run.
The normal check does not require scratch state or simulation binaries."""
import sys,struct,hashlib,gzip,csv,collections
from pathlib import Path
P=Path('report')
sys.path.insert(0,str(P/'examples'))
from return40 import need,index,H,jump,right
from resolve38 import solve
R=Path('work/rejoin')
N=20064;A=N//2
def digest(b):return hashlib.sha256(b).hexdigest()
def unpack(b):return list(struct.unpack('<20064Q',b))
def rows(k):
    with (P/'data'/(k+'.csv')).open()as f:return list(csv.DictReader(f))
def wrap(packed):
    return b''.join(packed[j:j+1056]for j in range(79200,-1,-1056))+packed
def archive():
    buf=bytearray();pool={}
    for r in rows('recovery40'):
        i=r['index'];v=r['reference']
        buf.extend((R/(i+'.home')).read_bytes())
        buf.extend((R/(v+'.ref')).read_bytes())
        buf.extend((R/(i+'.alt')).read_bytes())
    for group in ['33234579148228','33615939207516']:
        for r in rows('beyond'+group):
            key=r['block']+'.'+r['shared_with']
            if key not in pool:
                pool[key]=(R/(key+'.cache')).read_bytes()
                buf.extend(pool[key])
    return gzip.compress(bytes(buf),mtime=0)
def main():
    f=P/'reference/checkpoints40.gz'
    if '--collect' in sys.argv:f.write_bytes(archive())
    if '--compare' in sys.argv:need(gzip.decompress(archive())==gzip.decompress(f.read_bytes()))
    import io
    src=io.BytesIO(gzip.decompress(f.read_bytes()))
    state={};blocks=0
    for row in rows('recovery40'):
        k=row['index'];raw=src.read(8*N)
        need(digest(raw)==row['digest'])
        state[k]=unpack(raw)
        a=state[k].copy()
        j,h=struct.unpack('<QQ',src.read(16));ref=unpack(src.read(8*N))
        clock,pos,heading,t=struct.unpack('<4Q',src.read(32))
        v=unpack(src.read(8*N))
        need((pos,heading)==(j,h) and clock==t+int(row['offset']) and t==sum(ref))
        p=H
        for n in range(int(row['steps'])):
            m=index(p);c=a[m]%10;a[m]+=1;p=jump(p,c)
            need(p!=H)
        need(index(p)==pos and p[2]==heading and sum(a)==clock)
        for j in range(N):
            x,y=j%132-55,j//132-76
            need(a[j]==(v[j] if max(abs(x),y,-1-y)>=18 else ref[j]))
    for group in ['33234579148228','33615939207516']:
        batches=collections.defaultdict(list)
        for r in rows('beyond'+group):batches[r['block'],r['shared_with']].append(r)
        for (block,leader),batch in batches.items():
            raw=src.read(32);moves,trips=struct.unpack('<QQ',src.read(16));top=src.read(8*A)
            prior=state[leader];after=unpack(wrap(top))
            need(raw==digest_bytes(prior))
            changes=[j for j in range(N)if prior[j]!=after[j]]
            need(all(prior[j]>after[j]for j in changes))
            for r in batch:
                k=r['index'];a=state[k].copy()
                need(sum(a)==int(r['start']) and int(r['moves'])==moves and int(r['trips'])==trips)
                for j in changes:
                    need(prior[j]==a[j]);a[j]=after[j]
                need(digest_bytes(a).hex()==r['digest'] and sum(a)==int(r['end']))
                need(all(min(q)>=0 and min(e)>=0 for _,q,e in solve(a)))
                state[k]=a;blocks+=1
    need(src.read()==b'' and blocks==240)
    print('12 home-to-boundary replays and 240 independent edge and turn-budget checks passed.')
def digest_bytes(a):return hashlib.sha256(struct.pack('<20064Q',*a)).digest()
if __name__=='__main__':main()
