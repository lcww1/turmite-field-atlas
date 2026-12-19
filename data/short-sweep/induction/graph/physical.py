"""Independently replay the radius-four false translation, step by step."""
if not __debug__:
    raise RuntimeError("Enable assertions")
key, x = divmod(1164370052, 5)
start = {}
for y in range(4):
    for i in range(5):
        key, c = divmod(key, 3)
        if c:
            start[i,y] = c
assert key == 0 and x == 2


def walk(erasing):
    tape = start.copy()
    x, y, d = 2, 4, 0
    for step in range(117):
        old = tape.get((x,y), 0)
        yield x, y, d, old, tape.get((2,0), 0)
        tape[x,y] = (old+1) % 3
        d = (d + (1 if old == 1 else -1)) % 4
        x += (0,1,0,-1)[d]
        y += (1,0,-1,0)[d]
        if erasing:
            tape = {(i,j):c for (i,j),c in tape.items()
                    if abs(i-x) <= 4 and abs(j-y) <= 4}


real, model = (list(walk(mode)) for mode in (False, True))
assert all(a[:4]==b[:4] for a,b in zip(real[:64], model[:64]))
assert real[45][:3] == model[45][:3] == (-3,2,3)
assert (real[45][-1],model[45][-1]) == (1,0)
assert real[64][:4] == (2,0,2,1) and model[64][:4] == (2,0,2,0)
assert real[65][:3] == (1,0,3) and model[65][:3] == (3,0,1)
assert real[116][:3] == (2,2,2) and model[116][:3] == (0,6,0)
print("First different read at clock 64 and first different pose at clock 65")
