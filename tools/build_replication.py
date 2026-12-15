"""Build the follow-up article from the two reserved-horizon tables and gap-four test.
For the independent numerical checks see data/short-sweep/replication/README.md.
"""
import argparse
import csv
from collections import Counter
from hashlib import sha256
from pathlib import Path
from string import Template

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT/'data/short-sweep/replication'
SITE = ROOT/'studies/short-sweep/replication'
TABLES = 'reserve/analysis/tables/'
BASE = 'https://github.com/lcww1/turmite-field-atlas/tree/main/data/short-sweep/replication'
PROOF = 'https://github.com/lcww1/turmite-lean/tree/311e11f12348f532ba13474dce2472d72ba96df5/studies/short-sweep'
HIGHWAY = 'https://lcww1.github.io/turmite-highway-atlas/'


def read(name):
    with (DATA/name).open(newline='') as f:
        return list(csv.DictReader(f))


def render():
    for line in (DATA/'SHA256SUMS').read_text().splitlines():
        sha, path = line.split('  ', 1)
        assert sha256((DATA/path).read_bytes()).hexdigest() == sha, path
    stops = read(TABLES+'stops.csv')
    assert len(stops) == len({s['rule'] for s in stops}) == 69
    assert Counter(s['status'] for s in stops) == {'complete':67, 'verified_highway':1, 'cell_guard':1}
    assert sum(int(s['moves']) for s in stops) == 409591934437888
    assert len(read(TABLES+'warnings.csv')) == 1162 and all(s['signal_count']=='0' for s in stops)
    obs = {(r['rule'],r['horizon']):r for r in read(TABLES+'endpoint.csv')}
    assert len(obs)==206
    assert sum(r['regime']=='compact' and r['horizon']=='8' for r in obs.values())==67
    w = 'LRRLRLLR'
    assert [int(obs[w,h]['area']) for h in ('4','8')]==[47272716825,543475248449]
    assert len(read('exit/cycle.csv'))==1580
    assert [int(r['first']) for r in read('exit/onsets.csv')]==[3623949267463]*2+[3623949267462]
    assert (DATA/'reserve/freeze/predictions.csv').read_bytes()==(DATA.parent/'eight-trillion/depth/analysis/reserve/predictions.csv').read_bytes()
    rows = []
    for s in sorted(stops, key=lambda x:(len(x['rule']),x['rule'])):
        w = s['rule']
        assert set(w) <= {'L','R'}
        result = {'complete':'Compact','verified_highway':'Highway · proved area',
                  'cell_guard':'Site limit · 8T censored'}[s['status']]
        link = HIGHWAY+'coverage.html#'+w
        row = f'<tr id="{w}"><th scope="row"><a href="{link}">{w}</a></th><td>{result}</td>'
        for h in ('2','4','8'):
            area = f"{int(obs[w,h]['area']):,}" if (w,h) in obs else '—'
            row += f'<td>{area}</td>'
        for model in ('fixed','pooled'):
            err = f"{float(obs[w,'8']['error_'+model]):+.4f}%" if (w,'8') in obs else '—'
            row += f'<td>{err}</td>'
        rows.append(row+'</tr>')
    scores = read(TABLES+'scores.csv')
    lines = []
    for h in ('4','8'):
        for cohort in ('matched','all'):
            data = {r['model']:r for r in scores if r['weighting']=='cycle' and r['horizon']==h and r['cohort']==cohort}
            label = 'Compact' if cohort=='matched' else 'All known'
            line = f'<tr><th scope="row">{h}T · {label}</th><td>{data["fixed"]["words"]}</td>'
            for m in ('fixed','pooled','own','decade'):
                line += f'<td>{float(data[m]["mape"]):.4f}%</td>'
            lines.append(line+'</tr>')
    decision = read(TABLES+'decision.csv')[-1]
    assert decision['cycles']=='21' and decision['strong']=='0' and float(decision['drop_max']) < 0
    panel = read('gap-four/tables/panel.csv')
    assert len(panel)==29 and Counter(x['correct'] for x in panel)=={'0':11,'1':10,'':8}
    return Template((SITE/'article.template').read_text()).substitute(
        rows='\n'.join(rows), scores='\n'.join(lines), base=BASE, lean=PROOF, atlas=HIGHWAY,
        files='../../../data/short-sweep/replication')


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit('Use Python with assertions enabled')
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true')
    args = parser.parse_args()
    out = SITE/'index.html'
    source = render().encode()
    if args.check:
        assert out.read_bytes()==source
    else:
        out.write_bytes(source)
    print('Verified both horizons, 69 reserved starts, 29 gap-four records and article.')
