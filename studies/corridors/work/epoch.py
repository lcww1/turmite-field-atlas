from examples import *
import re, csv


def prepare():
    west = {
        int(l["level"]): int(l["start"])
        for l in csv.DictReader(open(root / "data/strips.csv"))
        if l["side"] == "2"
    }
    a = Path("word").read_bytes()

    def word(i):
        return a[west[i] - west[6081] : west[i + 1] - west[6081]]

    def part(s, n=4, l=6):
        # Separate long repeated words from literal sections.
        r = re.compile(
            b"(.{" + str(n).encode() + b"})\\1{" + str(l - 1).encode() + b",}"
        )
        m = []
        p = []
        j = 0
        for b in r.finditer(s):
            m.append(s[j : b.start()] + b"@" + b.group(1))
            p.append((b.end() - b.start()) // n)
            j = b.end()
        m.append(s[j:])
        return tuple(m), p

    def pack(i):
        g, p = part(word(i))
        if i % 2 == 0:
            return g, p
        q, f = part(g[20], 34, 3)
        return g[:20] + q + g[21:], p[:20] + f + p[20:]

    def spec(i):
        g, p = pack(i)
        f, q = pack(i + 2)
        assert g == f
        return [
            (t.split(b"@")[0], t.split(b"@")[1], a, b - a) for t, a, b in zip(g, p, q)
        ] + [(g[-1], b"", 0, 0)]

    model = spec(6082), spec(6083)

    def forecast(i):
        k = (i - 6082) // 2
        return b"".join(g + v * (a + d * k) for g, v, a, d in model[i % 2])

    schedule = [[[q.decode(), v.decode(), p, d] for q, v, p, d in m] for m in model]
    (Path("schedule.json")).write_text(json.dumps(schedule, indent=1))

    def turns(x):
        return x.translate(bytes.maketrans(b"0123456", b"LRRRLLR"))

    for i in range(6082, 6871):
        w = word(i)
        p = forecast(i)
        k = (i - 6082) // 2
        assert len(w) == (97326 + 32 * k if i % 2 == 0 else 186394 - 112 * k)
        if i != 6869:
            assert w == p
        else:
            assert turns(w) == turns(p)
            assert [(j, w[j], p[j]) for j in range(len(w)) if w[j] != p[j]] == [
                (58025 + 34 * l, 51, 50) for l in range(92)
            ]
    assert sum(len(word(i)) for i in range(6082, 6868)) == 105339720
    assert sum(len(word(i)) for i in range(6082, 6870)) == 105592000
    p, w = forecast(6871), word(6871)
    assert p[:57507] == w[:57507] and (p[57507], w[57507]) == (51, 52)
    assert turns(forecast(6081)) != turns(word(6081))
    depth = [list(map(int, l.split())) for l in raw("depth").splitlines()]
    groups = [(t, m) for u, t, m, M in depth if west[6082] <= t < west[6870]]
    assert len(groups) == 3152
    for k in range(394):
        v = groups[8 * k : 8 * k + 8]
        assert v[0][0] == west[6082 + 2 * k] and v[4][0] == west[6083 + 2 * k]
        assert (
            min(y for t, y in v[:4]) == 6064 + 2 * k
            and min(y for t, y in v[4:]) == 3597 + 6 * k
        )
    with open("expected", "wb") as f:
        for i in range(6082, 6906):
            f.write(forecast(i))
    print(
        "393 exact colour pairs and 394 movement pairs. First changed turn at",
        west[6871] + 57507,
    )


if __name__ == "__main__":
    prepare()
