from table import *

events = defaultdict(list)
initial = {}
future = defaultdict(str)
for line in open("ledger"):
    if line[0] == "H":
        continue
    mode, t, *a = line.split()
    t = int(t)
    if mode == "G":
        events[t].append(tuple(map(int, a)))
    elif mode == "S":
        initial[t] = a[0]
    elif mode == "F":
        assert cases[t][7] + len(future[t]) == int(a[0])
        future[t] += a[1]
    else:
        raise ValueError(line)


def slot(i, k):
    return 11 * (i + 1) + k + 1


def forecast_mask(buf):
    return forecast("".join(buf[i : i + 9] for i in range(12, len(buf), 11)))


def run(t):
    x, y, h, f, p, n, b, r, z, d, m, q = cases[t]
    s = initial[t]
    assert forecast_mask(s) == (n, b)
    assert len(future[t]) == 1024
    E = events[t]
    sites = defaultdict(list)
    for j, (time, i, k, dir, c) in enumerate(E):
        if j:
            assert time > E[j - 1][0]
        assert t + 43 <= time < r
        sites[i, k].append(j)
    done = []
    for step in range(n, (len(s) // 11) - 6):
        us = list(unit(b, step))
        w = [(i, k) for i, k, h, c in us]
        head = done[-1] + 20 if done else t + 43
        idx = min(
            (a for site in w for a in sites[site] if E[a][0] >= head), default=None
        )
        raw = [int(s[slot(i, k)]) for i, k in w]
        ready = all(raw[j] == v[3] for j, v in enumerate(us)) if step == n else None
        if step == n:
            start = ready
        if idx is None:
            reason = "return"
            stop = r
            matched = -1
            break
        time = E[idx][0]
        matched = 0
        while (
            matched < 20
            and idx + matched < len(E)
            and E[idx + matched] == (time + matched, *us[matched])
        ):
            matched += 1
        if matched < 20:
            reason = "other" if not matched else "part"
            stop = time
            break
        done.append(time)
    else:
        raise AssertionError(t)
    buf = bytearray(s, "ascii")
    bad = 0
    for i in range(len(s) // 11 - 1):
        if not keep(s[slot(i, 0) : slot(i, 0) + 9]):
            bad |= 1 << i
    high = low = now = n
    firstloss = firstgain = r
    peak = r
    live = []
    j = 0
    lower = 0
    for time, i, k, d0, c in E:
        a = slot(i, k)
        assert buf[a] - 48 == c
        buf[a] = 48 + (c + 1) % 7
        if 0 <= k <= 8 and i >= 0:
            if i < n - int(b == V):
                lower += 1
            if keep(buf[slot(i, 0) : slot(i, 0) + 9].decode()):
                bad &= ~(1 << i)
            else:
                bad |= 1 << i
            if not bad:
                raise AssertionError("monitored strip exhausted")
            k0 = (bad & -bad).bit_length() - 1
            b0 = buf[slot(k0, 0) : slot(k0, 0) + 9].decode()
            now = k0 + int(bool(last(b0)))
            if now < low:
                low = now
                firstloss = min(firstloss, time)
            if now > high:
                high = now
                peak = time
                firstgain = min(firstgain, time)
        if j < len(done) and time == done[j] + 19:
            live.append(now)
            j += 1
    assert now == m and forecast_mask(buf.decode()) == (m, q)
    assert j == len(done)
    return (
        int(start),
        len(done),
        reason,
        stop,
        matched,
        high,
        low,
        firstgain,
        firstloss,
        peak,
        int(all(a == n + k + 1 for k, a in enumerate(live))),
        lower,
        len(E),
        done,
    )
