"""Check the paired-turn bounds by propagation and direct integer optimisation."""


def neighbours(letter, a, b):
    return abs(a-2*b if letter == "L" else b-2*a) <= 2


def bound(h, first):
    edges = (first*h)[:h-1]
    caps = [1000]*(h-1)
    for seq in (range(h-1), reversed(range(h-1))):
        a = 0
        for j in seq:
            a = 2*a+2 if edges[j] == "L" else (a+2)//2
            if a >= 1000:
                raise ValueError("increase integer guard")
            caps[j] = min(caps[j], a)
    # Maximise the sum subject only to the adjacent discrepancies.
    # Include both zero exterior edges. These relaxed maxima need not be attainable.
    best = {0:0}
    for letter in edges:
        nxt = {}
        for m in range(2*max(best)+3):
            values = [v+m for p,v in best.items() if neighbours(letter, m, p)]
            if values:
                nxt[m] = max(values)
        best = nxt
    optimum = max(v for p,v in best.items() if neighbours(edges[-1], p, 0))
    if optimum > sum(caps):
        raise ValueError("inconsistent sum")
    return sum(caps), optimum


for h, expected in enumerate((24,30,38,45,54,63,74,84), start=8):
    rows = [bound(h, s) for s in ("LR", "RL")]
    if max(c for c, _ in rows) != expected or max(v for _, v in rows) != expected:
        raise ValueError(f"incorrect row for height {h}")
    print(h, expected, max(v for _, v in rows))
