"""Additional one-billion spacing. Disjoint by key from all primary cases."""

from prospective28 import *
from positions import locate
from observe import save
from concurrent.futures import ThreadPoolExecutor

STEP = 10**9
FIRST = 28000000000000
BASE = Path("work/intermediate")


def job(a, b):
    need(a["t"] + 10 * STEP == b["t"] and a["side"] == b["side"] == 152)

    def raw(r):
        with r["src"].open("rb") as f:
            f.seek(r["off"])
            return f.read(r["len"])

    def pose(r):
        return f"{ix(r['x'], r['y'])} {r['h']}"

    arg = f"{a['t']} {pose(a)} {pose(b)}\n".encode() + raw(a) + raw(b)
    dest = (
        BASE
        / hashlib.sha256(Path("report/code/stride.cpp").read_bytes() + arg).hexdigest()
    )
    if not dest.is_file():
        z = subprocess.run(
            ["nice", "-n", "18", "work/stride"],
            input=arg,
            check=True,
            capture_output=True,
        )
        need(len(z.stdout) == 9 * 20072)
        dest.write_bytes(z.stdout)
    return dest


def readblock(a):
    b = Path("work/dense-ready", str(a))
    return Path(b.read_text()).read_bytes()


def triallist(a):
    data = readblock(a)
    for i in range(9):
        piece = data[20072 * i : 20072 * (i + 1)]
        t = struct.unpack_from("<Q", piece)[0]
        c = a + (i + 1) * STEP
        need(0 <= c - t < 40128)
        yield from locate({"t": c}, t, piece[8:])


def publish(a, b):
    dest = job(a, b)
    f = Path("work/dense-ready", str(a["t"]))
    tmp = f.with_suffix(".tmp")
    tmp.write_text(str(dest))
    tmp.replace(f)


def produce(live):
    BASE.mkdir(exist_ok=True, parents=True)
    Path("work/dense-ready").mkdir(exist_ok=True)
    jobs = {}
    with ThreadPoolExecutor(max_workers=3) as pool:
        while True:
            rows = list(sim.scans() if live else records("report/raw/walk"))
            if any(r["side"] != 152 for r in rows):
                break
            for a, b in zip(rows, rows[1:]):
                if a["t"] >= FIRST and a["t"] not in jobs:
                    jobs[a["t"]] = pool.submit(publish, a, b)
            for f in jobs.values():
                if f.done():
                    f.result()
            if not live or rows[-1]["t"] == sim.T1:
                break
            time.sleep(4)
        for f in jobs.values():
            f.result()


def tests(live):
    seen = set(previous)
    q = []
    x = 0
    with ThreadPoolExecutor(max_workers=3) as pool:
        for t in range(FIRST, sim.T1, 10 * STEP):
            while not Path("work/dense-ready", str(t)).exists():
                if any(r["side"] != 152 for r in sim.scans()):
                    return
                time.sleep(4)
            batch = []
            for trial in triallist(t):
                k = key(trial[0])
                if k in seen:
                    continue
                seen.add(k)
                batch.append((len(q), trial))
                q.append(trial[0])
            x += sum(pool.map(run, batch))
            print(t, len(q), x, flush=True)
    print("Before overlap exclusion", len(q), x)


if __name__ == "__main__":
    live = "--live" in sys.argv
    if "--blocks" in sys.argv:
        produce(live)
    else:
        tests(live)
