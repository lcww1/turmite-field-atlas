"""Call Lean 4.34.1's own LeanChecker.replayFromImports on exact module names.

The CLI scans all LEAN_PATH directories for every name prefix. These row
proofs have known, flat names, so exact lookup suffices. The Lean routine
imports the dependencies and replays all constants of each named module in
the kernel. For a CLI replay instead run leanchecker with the same names.
"""
import re
import subprocess
import sys

def replay(names):
    if not names or any(not re.fullmatch('[A-Za-z][A-Za-z0-9_]*', n) for n in names):
        raise ValueError('Expected one or more top-level module names')
    literal = ', '.join(chr(96) + n for n in names)
    source = '''import LeanChecker
#eval do
  for name in [''' + literal + '''] do
    replayFromImports name
    IO.println s!"exact replay {name}"
'''
    import tempfile
    from pathlib import Path
    with tempfile.TemporaryDirectory(prefix="Replay",dir=".") as work:
        src=Path(work, "CheckModule.lean")
        src.write_text(source)
        p = subprocess.run(['lean', '-j1', '-s1048576', '-M42000', str(src)], text=True,
                           stdout=subprocess.PIPE)
    print(p.stdout, end='', flush=True)
    p.check_returncode()
    if p.stdout.splitlines() != ['exact replay ' + name for name in names]:
        raise RuntimeError('Unexpected replay output')

if __name__ == '__main__':
    replay(sys.argv[1:])
