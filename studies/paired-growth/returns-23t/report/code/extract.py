from walk21 import *
import subprocess


def get(t):
    r = min((q for q in scans() if q["side"] == 152), key=lambda q: abs(q["t"] - t))
    s = " ".join(map(str, [r["off"], r["t"], *pose(r), t]))
    raw = subprocess.check_output(
        ["nice", "-n", "16", "work/extract", r["src"]], input=s.encode()
    )
    need(len(raw) == SIZE, "field")
    return raw


def replay(d, t, j, side=0, num=8):
    f = bytearray(d)
    for i in range(num):
        tr = tape(H, f)
        q = tr[: len(tr) // 2]
        where = [k for k, (z, c) in enumerate(q) if z[1 - side] >= j]
        u = [(k, p, c) for k, (p, c) in enumerate(q) if k in where]
        print(
            t,
            i,
            "moves",
            len(tr),
            "upper",
            len(q),
            "strip",
            u[:12],
            "out",
            q[where[-1] + 1] if where and where[-1] + 1 < len(q) else None,
            flush=True,
        )
        t += len(tr)


if __name__ == "__main__":
    t = int(sys.argv[1])
    d = get(t)
    Path(f"work/{t}.bin").write_bytes(d)
    replay(d, t, int(sys.argv[2]), int(sys.argv[3]))
