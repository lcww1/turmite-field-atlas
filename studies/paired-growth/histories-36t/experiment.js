// Four independent groups of sampled states and two destination choices.
function schedule36(bits) {
  const [upper, lower, first, second, third, fourth] = bits;
  const times = [[162,163],[169,172,173],[177,180,181],[187,188]];
  const active = [first,second,third,fourth];
  const pick = times.flatMap((group, i) => active[i] ? group : []);
  return {centre: upper || lower ? pick : [], western: !upper || !lower ? pick : []};
}
if (typeof document !== 'undefined') {
  const fields = [...document.querySelectorAll('#inputs36 input')];
  function paint36() {
    const state = schedule36(fields.map(element => element.checked));
    const summary = [];
    for (const [name, offsets] of Object.entries(state)) {
      const label = name === 'centre' ? 'Centre' : 'West';
      for (const element of document.querySelectorAll('[data-row="' + name + '"] [data-offset]')) {
        element.classList.toggle('lit', offsets.includes(Number(element.dataset.offset)));
      }
      summary.push(label + (offsets.length ? ' at ' + offsets.join(', ') : ' absent'));
    }
    document.getElementById('out36').textContent = summary.join('  ·  ') + '.';
  }
  fields.forEach(el => el.addEventListener('change',paint36));
  document.getElementById('reset36').addEventListener('click',() => {
    fields.forEach(el => el.checked = el.defaultChecked);
    paint36();
  });
  paint36();
} else if (typeof module !== 'undefined') {
  module.exports = schedule36;
}
