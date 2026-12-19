"""Direct forward-ray checks for two blank diagonal controls."""
from collections import Counter


def orbit(w):
    p,d,cells = 0,1j,Counter()
    for _ in range(300):
        a = w[cells[p] % len(w)]
        yield p,d,a
        d *= 1j if a == 'L' else -1j
        cells[p] += 1
        p += d


def proves(w, visits, start, period):
    block = visits[start:start+period]
    p,d,_ = block[0]
    q,e,_ = visits[start+period]
    drift = q-p
    if d != e or not drift.real or drift.real != drift.imag:
        return
    prefix = Counter(z for z,_,_ in visits[:start])
    total = Counter(z for z,_,_ in block)
    # Once a forward ray passes the full observed x span, prefix reads
    # vanish and the sum of visits from all earlier copies has stabilised.
    span = [z.real for z in set(prefix) | set(total)]
    limit = int((max(span)-min(span))//abs(drift.real))+1
    earlier = Counter()
    for z,_,turn in block:
        count = earlier[z]
        for k in range(limit+1):
            site = z+k*drift
            if k:
                count += total[site]
            if w[(count+prefix[site])%len(w)] != turn:
                return
        earlier[z] += 1
    h = [z.real-z.imag for z in total]
    return int(drift.real),int(drift.imag),int(min(h)),int(max(h))


for word,period in [('LLR',18),('LLLR',52)]:
    walk = list(orbit(word))
    for onset in range(len(walk)-period):
        result = proves(word,walk,onset,period)
        if result:
            dx,dy,lo,hi = result
            if hi-lo != 4:
                raise ValueError('unexpected width')
            print(word,onset,period,dx,dy,lo,hi)
            break
    else:
        raise ValueError('no certificate')
