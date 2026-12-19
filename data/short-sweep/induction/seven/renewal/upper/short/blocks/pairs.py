"""Over-approximate all first gaps with C <= 2 using only entry parity."""
import csv
import sys

STEP = [(1, 0), (0, 1), (-1, 0), (0, -1)]
COLUMNS = ["consumed", "gap_reads", "end_y", "column1", "column2", "next_pairs"]


def consistent(initial):
    """Colour the dual graph afresh for the tested initial occupancies."""
    adj = {}
    for (x, y), c in initial.items():
        if (x + y) % 2:
            a, b = (x, y), (x - 1, y - 1)
        else:
            a, b = (x, y - 1), (x - 1, y)
        adj.setdefault(a, []).append((b, c != 0))
        adj.setdefault(b, []).append((a, c != 0))
    label = {}
    for v in adj:
        if v in label:
            continue
        stack = [v]
        label[v] = 0
        while stack:
            u = stack.pop()
            for w, ink in adj[u]:
                need = label[u] ^ ink
                if w not in label:
                    label[w] = need
                    stack.append(w)
                elif label[w] != need:
                    return False
    return True


def options(x, y, tape, initial):
    if (x, y) in tape:
        yield tape[x, y], initial
    else:
        for c in range(3):
            entry = {**initial, (x, y): c}
            if consistent(entry):
                yield c, entry


def next_pairs(y, tape, initial):
    # East must be followed by a turn and then its opposite to avoid x=0.
    for c, entry in options(1, y, tape, initial):
        yy = y - 1 if c == 1 else y + 1
        for e, _ in options(1, yy, tape, entry):
            if (e == 1) != (c == 1):
                yield f"{c}{e}"


def gaps(x, y, heading, used, word, tape, initial):
    if x < 0:
        return
    if len(word) >= 64:
        raise RuntimeError("Depth guard")
    if x == 1 and heading == 0:
        if any(u > 2 and c for (u, v), c in tape.items()):
            raise ValueError("Candidate beyond column two")
        columns = []
        for col in (1, 2):
            columns.append(" ".join(f"{v}={c}" for (u, v), c in sorted(tape.items())
                                    if u == col and c))
        yield (used, word, y, *columns, " ".join(next_pairs(y, tape, initial)))
    for c, entry in options(x, y, tape, initial):
        charged = used + int((x, y) not in tape and c != 0)
        if charged > 2:
            continue
        d = (heading + (-1 if c == 1 else 1)) % 4
        dx, dy = STEP[d]
        yield from gaps(x + dx, y + dy, d, charged, word + str(c),
                        {**tape, (x, y): (c + 1) % 3}, entry)


if __name__ == "__main__":
    writer = csv.writer(sys.stdout, lineterminator="\n")
    writer.writerow(COLUMNS)
    writer.writerows(sorted(gaps(0, 0, 0, 0, "", {}, {})))
