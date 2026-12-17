"""Check integrity and recompute finite summaries from the recorded traces.
Use a new output directory. No blank integrations except the short exterior proof."""
from pathlib import Path
import sys,hashlib,subprocess,csv,gzip,shutil
assert __debug__
root=Path(__file__).resolve().parents[1]
base=root/'output'
path=Path(sys.argv[1]).resolve();path.mkdir()
out=path/'output';out.mkdir()
prior=path/'prior'/'output';prior.mkdir(parents=True)
shutil.copy(root/'prior'/'entries.csv.gz',prior)
def digest(data):return hashlib.sha256(data).hexdigest()
def get(file):return gzip.decompress(file.read_bytes()) if file.suffix=='.gz' else file.read_bytes()
def same(file):
 assert get(base/file)==get(out/file),file
def run(name,*args,stdout=None):
 with (path/(name+'.log') if stdout is None else stdout).open('wb') as target:
  subprocess.run([sys.executable,'-B',str(root/'source'/name)+'.py',*map(str,args)],check=True,stdout=target)
for lock in sorted(root.glob('*.sha256')):
 for line in lock.read_text().splitlines():
  sha,name=line.split('  ',1)
  if name=='work/pilot-stats.csv':
   data=b''.join(get(base/'edge19-stats.csv.gz').splitlines(True)[:3001])
  elif name=='growth/output/entries.csv.gz':data=(root/'prior'/'entries.csv.gz').read_bytes()
  elif name.startswith('growth/twenty/'):data=(root/'control'/Path(name).name).read_bytes()
  else:data=(root/name).read_bytes()
  assert digest(data)==sha,(lock,name)
print('All local sequencing hashes match.')
for name in ('edge19.csv','edge20.csv','edge19.bin','edge20.bin','edge19-stats.csv','edge20-stats.csv','monitor.csv','scale.csv','ring.csv','packed.csv'):
 (path/name).write_bytes(get(base/(name+'.gz')))
# Avoid rerunning full blank dynamics here. Independently compare archived
# north-up ring measurements next. See replay.sh for all independent walkers.
run('patterns',path/'edge19',out/'pattern.json')
run('gates',path/'edge19',out/'gates.json')
same('pattern.json');same('gates.json')
run('score',path,prior.parent,out,'all','--recorded')
same('results.json')
run('exterior',out/'gates.json',stdout=out/'exterior.log')
same('exterior.log')
run('control',next((root/'control').glob('*.json')),out/'edge20.bin.gz')
run('predict',base/'edge19-stats.csv.gz',stdout=out/'forecast.csv')
same('forecast.csv')
run('scale_check',path,out)
same('scale-results.json');same('scales.csv')
run('profiles',path,out)
same('profiles.csv');same('sequence.txt');same('forecast15.csv.gz')
run('next',out)
same('next.csv.gz')
run('halves',out)
assert (path/'halves.log').read_bytes()==(root/'checks'/'halves.log').read_bytes()
run('test15',path,out)
same('test15.json');same('scores15.csv.gz')
run('resetpath',out,stdout=out/'resetpath.txt')
same('resetpath.txt')
run('resetcheck',out)
assert (path/'resetcheck.log').read_bytes()==(root/'checks'/'resetcheck.log').read_bytes()
print('Two lower passages and doubling-column tile checks agree.')
print('Both sets of gate templates, control reads, exterior reduction, prior overlap, scales and all scores agree.')


run('independent',out)
assert (path/'independent.log').read_bytes()==(root/'checks'/'independent.log').read_bytes()
print('Independent scoring of all locked columns, alternatives and exact profile discrepancies agrees.')
