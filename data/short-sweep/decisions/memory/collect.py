"""Extract periodic turn lists for the Lean executable.
Arguments: advance/ from the field release, the sibling quadratic/ study, output directory.
"""
import csv, hashlib, sys
from pathlib import Path

def read(p):
    with p.open() as handle:
        yield from csv.DictReader(handle)

def main(advance,quadratic,out):
    out.mkdir(exist_ok=True,parents=True)
    lines=[]
    ids=set()
    table=[]
    for path in [advance/'routes/fresh.csv',advance/'routes/twenty/fresh20.csv']:
        for row in read(path):
            if not row['order']: continue
            word=row['rule']
            p=path.parent/'tests'/(word+'.proof')
            h,_,turns,colours,*_=p.read_text().splitlines()
            fields=h.split()
            assert (fields[0],fields[2:5])==(word,[row[k] for k in ['period','dx','dy']])
            assert ''.join(word[int(c,36)] for c in colours)==turns
            key=min(turns[i:]+turns[:i] for i in range(len(turns)))
            assert hashlib.sha256(key.encode()).hexdigest()==row['order']
            ids.add(key)
            lines.append(' '.join([word,word,fields[8],fields[3],fields[4],turns]))
            table.append((word,row['order'],hashlib.sha256(p.read_bytes()).hexdigest()))
    assert len(lines)==130 and len(ids)==44
    kept=0
    for row in read(quadratic/'results/records.csv'):
        if any(int(row[k]) for k in ['p','r','index']) or int(row['k']) not in (0,4,16): continue
        word=row['word']
        tag=f"k{row['k']}-p0-r0-i0-n{len(word)}"
        p=quadratic/'samples'/(tag+'.tape')
        turns,colours=p.read_text().splitlines()
        assert ''.join(word[int(c)] for c in colours)==turns
        assert hashlib.sha256(turns.encode()).hexdigest()==row['order_at_ground']
        lines.append(' '.join([tag,word,'0','2','-2',turns]))
        table.append((tag,'',hashlib.sha256(p.read_bytes()).hexdigest()))
        kept+=1
    assert kept==6
    (out/'periods.txt').write_text(''.join(line+'\n' for line in lines))
    with (out/'sources.csv').open('w') as f:
        w=csv.writer(f,lineterminator='\n')
        w.writerow(['id','cyclic_order_sha256','period_source_sha256'])
        w.writerows(table)

if __name__=='__main__':
    assert __debug__
    main(*map(Path,sys.argv[1:]))
