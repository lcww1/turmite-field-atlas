'use strict';

// The local extracts contain only numbers, plain identifiers and empty fields.
async function table(name, expected) {
  const response = await fetch('../../data/short-sweep/' + name + '.csv');
  if (!response.ok) throw new Error(name);
  const [header, ...lines] = (await response.text()).trim().split(/\r?\n/);
  const keys = header.split(',');
  if (lines.length !== expected) throw new Error(name);
  return lines.map(line => {
    const cells = line.split(',');
    if (cells.length !== keys.length) throw new Error(name);
    return Object.fromEntries(keys.map((key, i) => [key, cells[i]]));
  });
}

async function init() {
  const [words, highways, results, exits, doubles, deeper, held] = await Promise.all([
    table('rules', 236), table('highways', 45),
    table('trillion/late/comparison', 95), table('trillion/late/highways', 3),
    table('two-trillion/forecast/analysis/tables/endpoint', 92),
    table('eight-trillion/depth/analysis/tables/endpoint', 66),
    table('replication/reserve/analysis/tables/endpoint', 206)
  ]);
  const follow = new Map(results.map(r => [r.rule, r]));
  const late = new Map(exits.map(r => [r.rule, r.period]));
  const extended = new Map(doubles.map(r => [r.rule, r]));
  if (extended.get('LLRRRLRR')?.regime !== 'highway') throw new Error('2T exit');
  const toEight = new Map();
  for (const row of deeper) {
    if (row.regime !== 'compact' || extended.get(row.rule)?.regime !== 'compact') throw new Error('8T cohort');
    if (!toEight.has(row.rule)) toEight.set(row.rule, new Map());
    toEight.get(row.rule).set(row.horizon, Number(row.beta));
  }
  if (toEight.size !== 22 || [...toEight.values()].some(m =>
    !['2', '4', '8'].every(t => Number.isFinite(m.get(t))))) throw new Error('8T endpoints');
  late.set('LLRRRLRR', '1940');
  const reserve = new Set();
  for (const row of held) {
    if (extended.get(row.rule)?.regime !== 'compact') throw new Error('Unknown reserve phase');
    reserve.add(row.rule);
    if (row.rule === 'LRRLRLLR' || row.rule === 'LRLRLRRL') continue;
    if (!toEight.has(row.rule)) toEight.set(row.rule, new Map());
    toEight.get(row.rule).set(row.horizon, Number(row.beta));
  }
  if (reserve.size !== 69 || toEight.size !== 89 || [...toEight.values()].some(m =>
    !['2','4','8'].every(t => Number.isFinite(m.get(t))))) throw new Error('Incomplete replication');
  if (!held.some(r => r.rule === 'LRRLRLLR' && r.horizon === '8' && r.regime === 'highway') ||
      held.some(r => r.rule === 'LRLRLRRL' && r.horizon === '8')) throw new Error('Replication stops');
  late.set('LRRLRLLR','1580');
  const periods = new Map(highways.map(row => [row.rule, row.period]));
  const byId = id => document.getElementById(id);
  const word = byId('word'), orbit = byId('orbit'), scope = byId('scope');
  const fmt = new Intl.NumberFormat('en-GB');
  const cycles = [...new Set(words.map(row => row.orbit))];
  cycles.sort((a, b) => a.length - b.length || a.localeCompare(b));
  for (const cycle of cycles) orbit.add(new Option(cycle, cycle));
  function draw() {
    const text = word.value.trim().toUpperCase();
    const filter = scope.value;
    const matches = words.filter(row => {
      if (!row.rule.includes(text) || (orbit.value && row.orbit !== orbit.value)) return false;
      if (filter === 'highway') return periods.has(row.rule) || late.has(row.rule);
      if (filter === 'late') return late.has(row.rule);
      if (filter === 'old-highway') return periods.has(row.rule);
      if (filter === 'cohort') return follow.has(row.rule);
      if (filter === 'finish') return follow.get(row.rule)?.status === 'complete';
      if (filter === 'finish2') return extended.get(row.rule)?.regime === 'compact';
      if (filter === 'held') return reserve.has(row.rule);
      if (filter === 'finish8') return toEight.has(row.rule);
      if (filter === 'proof') return ['LRRRRLLR', 'LRRRLR'].includes(row.rule);
      if (filter === 'changes') return row.baseline !== row.display;
      if (filter === 'interim') return row.baseline !== row.display || (row.stage1 && row.stage1 !== row.baseline);
      return !filter || row.display === filter;
    });
    const body = byId('words');
    body.replaceChildren();
    for (const row of matches) {
      const tr = document.createElement('tr');
      const th = document.createElement('th');
      th.scope = 'row';
      th.textContent = row.rule;
      tr.append(th);
      const value = periods.has(row.rule) ? 'p ' + periods.get(row.rule) :
        row.beta ? Number(row.beta).toFixed(3) : 'cycle';
      const phase = row.K + (row.mirrored === '1' ? 'ᵐ' : '');
      const label = row.display + (row.stop === 'large' ? '*' : '');
      for (const v of [row.orbit, phase, row.baseline, row.stage1 || '—', label, fmt.format(row.moves),
                       fmt.format(row.visited), value]) tr.insertCell().textContent = v;
      const cell = tr.insertCell(3);
      const newer = follow.get(row.rule);
      const last = extended.get(row.rule);
      if (row.rule === 'LRRLRLLR' || row.rule === 'LRLRLRRL') {
        const result = document.createElement('a');
        result.href = row.rule === 'LRRLRLLR' ? 'replication/#exit' : 'replication/#limit';
        result.textContent = row.rule === 'LRRLRLLR' ? 'Highway · p 1580' : 'Site limit · 7.968T';
        cell.append(result);
      } else if (row.rule === 'LRRRLR' || last?.regime === 'highway') {
        const link = document.createElement('a');
        link.href = last ? 'two-trillion/#depth' : 'two-trillion/#square';
        link.textContent = last ? 'Highway · p ' + late.get(row.rule) : 'Square proof';
        cell.append(link);
      } else if (newer || row.rule === 'LRRRRLLR') {
        const link = document.createElement('a');
        const p = late.get(row.rule);
        link.href = p ? 'trillion/#unexpected' : newer ?
          'trillion/?word=' + row.rule + '#compare' : 'trillion/#square';
        link.textContent = p ? 'Highway · p ' + p : newer ? '1T β ' + Number(newer.beta).toFixed(5) : 'Square proof';
        cell.append(link);
        if (last) {
          const more = document.createElement('a');
          more.href = 'two-trillion/#endpoints';
          more.textContent = '2T β ' + Number(last.doubling_beta).toFixed(5);
          cell.append(document.createElement('br'), more);
          const horizons = toEight.get(row.rule);
          if (horizons) {
            const lab = document.createElement('a');
            lab.href = reserve.has(row.rule) ? 'replication/#' + row.rule : 'eight-trillion/?rule=' + row.rule + '#depth-lab';
            lab.append('4T β ' + horizons.get('4').toFixed(5), document.createElement('br'),
                       '8T β ' + horizons.get('8').toFixed(5));
            cell.append(document.createElement('br'), lab);
          }
        }
      } else {
        cell.textContent = '—';
      }
      body.append(tr);
    }
    byId('count').textContent = matches.length ? matches.length + ' of 236 words' :
      'No matches. Try a shorter word or clear the filters.';
    body.closest('.ledger').scrollTop = 0;
  }
  word.addEventListener('input', draw);
  orbit.addEventListener('change', draw);
  scope.addEventListener('change', draw);
  byId('clear').addEventListener('click', () => {
    word.value = orbit.value = scope.value = '';
    draw();
  });
  draw();
  byId('filters').hidden = false;
  byId('fallback').hidden = true;
}

init().catch(() => {
  document.getElementById('fallback').textContent =
    'The interactive table could not load. Download the full CSV below.';
});
