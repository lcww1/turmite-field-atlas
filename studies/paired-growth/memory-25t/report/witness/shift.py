"""A natural shift to +1 and landing at −4, twice, on the third row."""

from feeding import *

START = 23795380557184


def test():
    board = field(START)
    t = START
    contacts = []
    rows = []
    for j in range(1, 34):
        tr = home(board)
        ins = [k for k, p in enumerate(tr) if p[1:3] == (3, 0)]
        exits = [k for k, p in enumerate(tr) if p[1:3] == (2, 2)]
        require(len(ins) == len(exits) <= 1)
        a = b = clock = land = reads = ""
        if ins:
            i = ins[0]
            m = exits[0]
            a = tr[i][0]
            b = tr[m][0]
            clock = t + i
            land = t + m
            reads = "".join(str(p[3]) for p in tr[i:m])
            contacts.append((j, a, b))
            if j >= 27:
                require(
                    [p[:3] for p in tr[i : i + 3]] == [(1, 3, 0), (0, 3, 3), (0, 4, 0)]
                )
                require(
                    tr[i + 2][3] == {27: 3, 28: 4, 33: 5}[j]
                    and tr[i + 3][0] == (-1 if j < 33 else 1)
                )
        rows.append(
            dict(
                trip=j,
                home=t,
                length=len(tr),
                inlet=a,
                landing=b,
                entry_clock=clock,
                landing_clock=land,
                reads=reads,
            )
        )
        t += len(tr)
    require(
        contacts
        == [(j, -1, -2) for j in (1, 2, 17, 18, 21, 22)]
        + [(27, 1, -4), (28, 1, -4), (33, 1, 2)]
    )
    require(rows[26]["home"] == 23795380557600)
    return rows


if __name__ == "__main__":
    for row in test():
        if row["inlet"] != "":
            print(row)
