"""Recompute the published tables from the checkpoint archive without a long simulation."""
from pathlib import Path
from zipfile import ZipFile
import subprocess
import sys
import os
import hashlib
import tempfile
import derive
import panel
import landing

if not __debug__:raise SystemExit("Run with assertions enabled")
ROOT=Path(__file__).resolve().parents[1]

def compare(actual,expected):
    files=lambda d:{f.relative_to(d)for f in d.rglob('*') if f.is_file()}
    assert files(actual)==files(expected),(files(actual)^files(expected))
    for name in sorted(files(expected)):
        assert (actual/name).read_bytes()==(expected/name).read_bytes(),name
    print('Byte-identical derived files',len(files(expected)))

def verify(destination,cpp):
    derive.hashes(ROOT/'SHA256SUMS',ROOT)
    derive.hashes(ROOT/'pre/DESIGN.sha256',ROOT/'pre')
    assert (ROOT/'data/gap-four-phases.csv').read_bytes()==(ROOT/'pre/gap-four-phases.csv').read_bytes()
    destination.mkdir()
    raw=destination/'raw'
    raw.mkdir()
    with ZipFile(ROOT/'observations.zip') as f:
        assert f.testzip() is None
        assert all(not Path(k).is_absolute() and '..' not in Path(k).parts for k in f.namelist())
        assert sum(e.file_size for e in f.infolist())<=512*1024*1024
        f.extractall(raw)
    if cpp:
        binary=destination.resolve()/'audit'
        subprocess.run([os.getenv('CXX','c++'),'-O2','-std=c++17',ROOT/'src/audit.cpp','-o',binary],check=True)
        panel.audits(raw,binary,destination/'audit-output')
        compare(destination/'audit-output',raw/'audit')
        other=destination.resolve()/'continue'
        subprocess.run([os.getenv('CXX','c++'),'-O3','-std=c++17',ROOT/'src/continue.cpp','-o',other],check=True)
        landing.run(raw,other,destination/'overlap-check')
        compare(destination/'overlap-check',raw/'overlap')
    fresh=destination/'tables'
    derive.study(raw,fresh)
    compare(fresh,ROOT/'tables')

if __name__=='__main__':
    if len(sys.argv) not in (2,3) or len(sys.argv)==3 and sys.argv[2]!='--cpp':
        sys.exit('verify.py FRESH_OUTPUT [--cpp]')
    verify(Path(sys.argv[1]),len(sys.argv)==3)
