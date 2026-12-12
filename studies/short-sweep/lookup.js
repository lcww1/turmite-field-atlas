'use strict';

// Both local extracts contain only numbers, plain identifiers and empty fields.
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
  const [words, highways] = await Promise.all([table('rules', 236), table('highways', 45)]);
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
