#!/bin/bash
# bash replay.sh FRESH_DESTINATION [--walk]
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd -P)
mkdir "$1"
cd "$1"
dst=$PWD
mkdir output
(
 cd "$src"
 if [ -f SHA256SUMS ];then shasum -a 256 -c SHA256SUMS >"$dst/manifest.log";fi
 for f in plan boundary inventory link;do
   shasum -a 256 -c "$f.sha256" >>"$dst/registration.log"
 done
)
python3 -B "$src/source/forecast.py" "$src/prior" output
if [ "${2:-}" = --walk ];then
  clang++ -std=c++17 -O3 -Wall -Wextra "$src/source/packed.cpp" -o packed
  python3 -B "$src/source/encode_gates.py" <"$src/prior/gates.json" >gates.txt
  ./packed 138000 capture.bin <gates.txt >walk.csv 2>guard.log
  gzip -n -c walk.csv >output/walk.csv.gz
  gzip -n -c capture.bin >output/capture.bin.gz
else
  cp "$src/output/"{walk.csv,capture.bin}.gz output/
fi
bash "$src/source/derive.sh"
python3 -B - "$src" <<'PY'
import gzip,sys,hashlib
from pathlib import Path
assert __debug__
base=Path(sys.argv[1])
def read(p):return gzip.decompress(p.read_bytes()) if p.suffix=='.gz' else p.read_bytes()
for target in ['checks','output']:
 for p in sorted(Path(target).iterdir()):
  assert read(p)==read(base/p),p
  print('Matches',p)
for line in (base/'prior'/'SHA256SUMS').read_text().splitlines():
 sha,path=line.split('  ',1)
 p=base/'prior'/({'./source/packed.cpp':'previous.cpp'}.get(path,Path(path).name))
 if p.exists() and p.name!='SHA256SUMS':
  assert hashlib.sha256(p.read_bytes()).hexdigest()==sha,p
print('Physical evidence, controls, registrations and derived tables match.')
PY
