"""Compare all shared counts and all shared fields byte by byte.
Run from an extracted copy of the study. The working folder holds the replays.
"""
import hashlib, gzip, csv, sys, itertools
from pathlib import Path
if not __debug__:raise RuntimeError('Assertions required')
work=Path('work')
prior=Path(sys.argv[1])/'output'
split=8077184
start=8063730
last=250000000000

def compare(name,*labels):
    print('checkpoint',name,*labels,end=' ')
    with (work/labels[0]).open('rb') as f:
        head=f.readline().decode().strip()
    h=hashlib.sha256()
    for label in labels:
        assert (work/label).stat().st_size==8192**2+len(head)+1
    with (work/labels[0]).open('rb') as first:
        while piece:=first.read(1<<20):h.update(piece)
    for label in labels[1:]:
        with (work/labels[0]).open('rb') as a,(work/label).open('rb') as b:
            while piece:=a.read(1<<20):assert piece==b.read(len(piece))
            assert b.read(1)==b''
    print(head,h.hexdigest())

compare('130','start.bin','raw-129999622123.bin')
compare('157','anchor.bin','raw-157152880611.bin','audit-157152880611.bin')
compare('179','join.bin','raw-179162615624.bin','audit-179162615624.bin')
for clock in ['180','200','220','240']:
    compare(clock,clock+'.bin','audit-'+clock+'.bin')
compare('250','shell-final.bin','audit-final.bin','raw-final.bin')

with (work/'audit-all.csv').open('rb') as audit,(work/'shells.csv').open('rb') as shell,(work/'fresh.csv').open('wb') as fresh:
    header=audit.readline()
    assert header==shell.readline()
    fresh.write(header)
    idx=6679852
    for f in ['earlier.csv.gz','shells.csv.gz']:
        with gzip.open(prior/f,'rb') as old:
            assert header==old.readline()
            for line in old:
                assert audit.readline()==line
                if idx>=start:assert shell.readline()==line
                idx+=1
    assert idx==split
    print('Old rows',idx-6679852,'including shell overlap',idx-start)
    for a,b in itertools.zip_longest(audit,shell):
        assert a==b and a is not None
        fresh.write(a)
        idx+=1
    print('New rows',idx-split)
with (work/'radii.csv').open() as src,(work/'profiles.csv').open('w') as out:
    out.write(next(src))
    for line in src:
        if int(line.split(',',1)[0])>=split:
            out.write(line)

def unfinished(f):
    return [l.split() for l in (work/f).read_text().splitlines() if l.startswith('unfinished ')]
a=unfinished('audit-state.txt')
assert a==unfinished('shells.log') and len(a)==1 and int(a[0][3])==last
assert [a[0][:4]+[a[0][-1]]]==unfinished('raw-state.txt')
print('Unfinished gap',*a[0][1:])
print('All shared clocks, counts and full-state comparisons passed.')

