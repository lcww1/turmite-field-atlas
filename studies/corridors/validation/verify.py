"""Check archived endpoints against the normalized digests in the Golly log."""
import hashlib
import json
from pathlib import Path

here = Path(__file__).resolve().parent
lines = []
for case in ('case_00', 'case_01'):
    for name in ('tip', 'join', 'end'):
        state = json.loads((here / case / (name + '.json')).read_text())
        state['cells'].sort(key=lambda c: (c[1], c[0]))
        raw = json.dumps(state, separators=(',', ':'), sort_keys=True) + '\n'
        digest = hashlib.sha256(raw.encode()).hexdigest()
        lines.append(f"{case} {state['step']} {state['head']} PASS {digest}\n")
assert ''.join(lines) == (here / 'checks').read_text()
print('All six endpoint digests match the archived comparison log.')
