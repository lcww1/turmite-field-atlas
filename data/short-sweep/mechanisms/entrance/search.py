from pathlib import Path
from itertools import combinations
import csv,hashlib,sys,subprocess
family=Path(sys.argv[1])/'data/family-24'
p=family/'period-732'
q=family/'central-732'
base=Path(sys.argv[2]).resolve()
sys.path.insert(0,str(p))
import targets
def read(f):
    return list(csv.DictReader(f.open()))
def codes(n):
    if n==10:
        return [row['rule'][:88] for row in read(q/'fixed10.csv') if int(row['length'])>88]
    return [r['rule'] for r in read(p/'anomalies.csv') if r['n']=='9' and r['F']=='10']+[read(q/'east9.csv')[0]['rule']]
def near(n):
    pool=set()
    parents=codes(n)
    assert len(parents)==(17 if n==10 else 3)
    for word in parents:
        assert word.startswith((('L'*(n-2)+'RL')*6)[:6*n-3])
        assert n==10 or len(word) in (82,138)
        for k in range(4):
            low=6*n-3 if k!=3 else len(word)-31
            for I in combinations(range(low,len(word)),k):
                arr=list(word)
                for i in I: arr[i]='R' if word[i]=='L' else 'L'
                w=''.join(arr)
                if w not in (w+w)[1:-1]:pool.add(w)
    return sorted(pool)
def run(n,words,tag,limit):
    wire=('\n'.join(words)+'\n').encode()
    exe=base/('paired'+str(n))
    tfile=base/('targets'+str(n))
    z=subprocess.run([exe,tfile,str(limit)],input=wire,capture_output=True,check=True)
    count,hits,escape,_=z.stderr.split()
    print(tag,n,limit,len(words),hashlib.sha256(wire).hexdigest(),int(hits),int(escape),hashlib.sha256(z.stdout).hexdigest(),flush=True)
    assert int(count)==len(words) and int(escape)==0
    if tag=='control':assert int(hits)==len(words)
    (base/f'{tag}{n}.txt').write_bytes(z.stdout)
if __name__=='__main__':
    for n in [9,10]:
        (base/('targets'+str(n))).write_text(targets.table(n))
        subprocess.run(['clang++','-std=c++17','-O3','-DREF='+str(n),p/'paired.cpp','-o',base/('paired'+str(n))],check=True)
        control=codes(9) if n==9 else [r['rule'] for r in read(q/'witnesses.csv') if len(r['rule'])==88]
        assert len(control)==(3 if n==9 else 7)
        run(n,control,'control',120000)
    for n in [9,10]:
        run(n,near(n),'near',120000)
