"""Check the eight growth bursts and group 80's ten moves with the Python standard library."""
import base64
import csv
import gzip
import json
import struct
from pathlib import Path

root = Path(__file__).resolve().parents[1]
folder = root / 'data/300t'
page = (root / 'motion/Eight-Growth-Bursts-Player.html').read_text()
line = next(line for line in page.splitlines() if line.startswith('const DATA = '))
payload = json.loads(line.removeprefix('const DATA = ').removesuffix(';'))
record = json.loads((folder / 'field.json').read_text())
with (folder / 'discovery-groups.csv').open() as stream:
    groups = list(csv.DictReader(stream))
with gzip.open(folder / 'first-arrivals.csv.gz', 'rt') as stream:
    arrivals = list(csv.DictReader(stream))
assert [int(g['group']) for g in groups] == list(range(77, 85))
assert len(payload['groups']) == len(groups)
assert payload['initial'] == record['visited_at_200T']
seen = set()
previous_clock = 200 * 10**12
offset = 0
for group, packed in zip(groups, payload['groups']):
    number = int(group['group'])
    first = int(group['first'])
    count = int(group['new_cells'])
    assert (packed['group'], packed['first'], packed['last'], packed['count']) == (number, first, int(group['last']), count)
    rows = arrivals[offset:offset + count]
    offsets = list(struct.iter_unpack('<3H', base64.b64decode(packed['events'])))
    assert len(rows) == len(offsets) == count
    assert int(rows[0]['arrival']) == first and int(rows[-1]['arrival']) == int(group['last'])
    for rank, (row, (delta, column, line)) in enumerate(zip(rows, offsets), 1):
        x, y, clock = int(row['x']), int(row['y']), int(row['arrival'])
        assert number == int(row['group']) and rank == int(row['rank'])
        assert previous_clock < clock == first + delta
        assert x == record['x_min'] + column and y == record['y_max'] - line
        assert record['x_min'] <= x <= record['x_max'] and record['y_min'] <= y <= record['y_max']
        assert (x, y) not in seen
        seen.add((x, y))
        previous_clock = clock
    offset += count
assert offset == len(arrivals) == len(seen) == record['visited'] - record['visited_at_200T'] == 30228
assert previous_clock == record['last_discovery']

with (folder / 'group-80-path.csv').open() as stream:
    path = list(csv.DictReader(stream))
coords = []
for row in path:
    coords.append([int(row['clock']), int(row['x']), int(row['y']), 'NESW'.index(row['incoming_heading']),
                   int(row['first_arrival']), int(row['symbol_on_arrival'])])
assert coords == payload['path'] and len(coords) == 11
for (clock, x, y, heading, _, symbol), nxt in zip(coords, coords[1:]):
    new_heading = (heading + (1 if record['rule'][symbol] == 'R' else -1)) % 4
    assert nxt[:4] == [clock + 1, x + (0, 1, 0, -1)[new_heading], y + (1, 0, -1, 0)[new_heading], new_heading]
hits = [(t, x, y, 'NESW'[d]) for t, x, y, d, flag, _ in coords if flag]
expected = [(int(r['arrival']), int(r['x']), int(r['y']), r['heading']) for r in arrivals if r['group'] == '80']
assert hits == expected
assert [row[0] - coords[0][0] for row in hits] == [1, 2, 3, 10]
with (folder / 'group-80-turns.csv').open() as stream:
    operations = list(csv.DictReader(stream))
assert len(operations) == 10 and payload['rule'] == record['rule']
symbols = {(x, y): symbol for x, y, symbol in payload['initialSymbols']}
assert set(symbols) == {(x, y) for _, x, y, *_ in coords}
for move, (row, pose, nxt) in enumerate(zip(operations, coords, coords[1:]), 1):
    clock, x, y, heading, _, read = pose
    next_clock, nx, ny, new_heading, first, _ = nxt
    assert symbols[x, y] == read == int(row['read'])
    write = (read + 1) % len(record['rule'])
    assert write == int(row['write']) and record['rule'][read] == row['turn']
    assert (move, clock, x, y) == tuple(int(row[k]) for k in ('move', 'departure_clock', 'x', 'y'))
    assert (next_clock, nx, ny) == tuple(int(row[k]) for k in ('arrival_clock', 'arrival_x', 'arrival_y'))
    assert row['heading_in'] == 'NESW'[heading] and row['heading_out'] == 'NESW'[new_heading]
    rank = sum(p[4] for p in coords[:move+1])
    assert row['discovery_on_arrival'] == (str(rank) if first else '')
    symbols[x, y] = write
assert symbols[coords[-1][1], coords[-1][2]] == 0
print('Verified 30,228 discoveries and all ten reads, turns, writes, headings and arrivals in group 80.')
