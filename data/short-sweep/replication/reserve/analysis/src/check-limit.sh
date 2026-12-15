#!/bin/bash
set -euo pipefail
w=LRLRLRRL
rec=runs/blocks/$w-40.txt
while [[ ! -s "$rec" && ! -e runs/finished.utc ]];do sleep 20;done
if ! grep '^cell_guard ' "$rec";then echo 'No separate site-limit continuation needed.';exit 0;fi
mkdir -p work/sens analysis/guard
cp work/extra/* analysis/guard/
target="work/sens/$w.zstblocks"
[[ ! -e "$target" ]]
export BRIDGE="$D/work/gbridge"
export VECLIB_MAXIMUM_THREADS=1
read -r name clock cells rest <"$rec"
((clock>7800000000000 && clock<8000000000000 && cells>=2000000000))
test "$(shasum -a 256 "work/live/$w.zstblocks"|awk '{print $1}')" = "$(tail -1 "$rec")"
while [[ $(sysctl -n kern.memorystatus_vm_pressure_level) != 1 ]];do sleep 10;done
clang++ -std=c++17 -Wall -Wextra -O3 -mcpu=native -Iruns/src -I/opt/homebrew/include analysis/guard/continue.cpp -L/opt/homebrew/lib -lzstd -lz -o build/sens
build/audit "$w" "work/live/$w.zstblocks" >analysis/guard/guard.audit
build/sens "work/live/$w.zstblocks" "$target" >analysis/guard/extension.log
shasum -a 256 "$target" |awk '{print $1}' >analysis/guard/endpoint.sha256
build/audit "$w" "$target" >analysis/guard/extra.audit
build/frontier64 "$w" "$target" >work/sens/outer.txt
python analysis/src/bridge_check.py work/sens work/bridge-sens "$w"
cp "work/bridge-sens/$w"/{seed.json,matches.csv} analysis/guard/
PYTHONPATH=analysis/src python - <<'PY'
from pathlib import Path
from outline import pack
raw=Path('work/sens/outer.txt').read_bytes()
head,z=raw.split(b'\n',1)
p=Path('analysis/guard')
(p/'outer.xz').write_bytes(pack(z))
(p/'shape.txt').write_text(' '.join([(p/'endpoint.sha256').read_text().strip(),head.split()[2].decode(),str(len(z.splitlines()))])+'\n')
(p/'endpoint.txt').write_text((p/'extra.audit').read_text().splitlines()[-1]+'\n')
(p/'audit.txt').write_text('\n'.join((p/'extra.audit').read_text().splitlines()[:5])+'\n')
print(head.decode())
PY
date -u
