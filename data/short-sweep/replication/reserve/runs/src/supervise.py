import csv, os, time, subprocess as sp, sys, re, shutil, hashlib, fcntl, datetime
from pathlib import Path

old = Path(sys.argv[1])
root = Path("work")
live = root / "live"
out = Path("runs")
mid = root / "mid"
start = 2000000000000
block = 200000000000
goal = 8000000000000
db = {r["rule"]: r for r in csv.DictReader(open("freeze/predictions.csv"))}
assert len(db) == 69
for row in csv.DictReader(open("freeze/inputs.csv")):
    w=row["rule"]
    db[w]["sha256"]=row["sha256"]
    db[w]["area2"]=db[w]["area_2T"]
middle=4000000000000
mid_checked=Path("work/4T_audited.txt")
lock = (live / "lock").open("a")
fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)


def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def sha(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def commit(p, text):
    t = p.with_suffix(".part")
    t.write_text(text)
    os.replace(t, p)


def backup(src, dst):
    tmp = dst.with_suffix(".bak")
    tmp.unlink(missing_ok=True)
    os.link(src, tmp)
    os.replace(tmp, dst)


def mem():
    level = sp.check_output(
        ["/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level"], text=True
    ).strip()
    stat = sp.check_output(["/usr/bin/vm_stat"], text=True)
    pages = {k: int(v) for k, v in re.findall("^([^:]+):\\s+(\\d+)", stat, flags=re.M)}
    assert "Pages wired down" in pages
    used = sum(
        pages[k]
        for k in ["Anonymous pages", "Pages wired down", "Pages occupied by compressor"]
    )
    return (
        level,
        round(used / 65536, 2),
        round(shutil.disk_usage(".").free / 2**30, 1),
    )


def log(*xs):
    print(now(), *xs, flush=True)


def dest(w, t):
    return out / "blocks" / f"{w}-{t // block:02d}.txt"


def state(w):
    d = sorted((out / "blocks").glob(w + "-*.txt"))
    if not d:
        return start
    v = d[-1].read_text().split()
    if v[0] in ("complete", "verified_highway", "grid_guard", "cell_guard"):
        return None
    assert v[0] in ("stage", "halfway")
    return int(v[1])


def run(words, t):
    for w in words:
        snap = live / (w + ".zstblocks")
        if t == start:
            # In case of an interrupted first block, recover from the original.
            if snap.exists():
                os.replace(snap,live / (w+".interrupted"))
            assert sha(old / snap.name) == db[w]["sha256"]
        else:
            previous = dest(w, t).read_text().split()[-1]
            back = root / "backup" / snap.name
            if not snap.exists() or sha(snap) != previous:
                assert sha(back) == previous
                backup(back, snap)
            backup(snap, back)
    log("launch", *words, t, "->", t + block, mem())
    with (live / (words[0] + ".log")).open("a") as f:
        return sp.Popen(
            ["build/batch", "freeze/anchors", live, old, str(t + block), *words],
            stdout=f,
            stderr=f,
        )


def accept(words, t):
    for w in words:
        summary = (live / (w + ".done")).read_text()
        v = summary.split()
        stop = int(v[1])
        assert t < stop <= t + block
        if v[0] in ("complete", "stage", "halfway"):
            assert stop == t + block
        else:
            assert v[0] in ("verified_highway", "grid_guard", "cell_guard")
        snap = live / (w + ".zstblocks")
        if stop == 4 * 10**12:
            backup(snap, mid / snap.name)
        commit(dest(w, t + block), summary.strip() + "\n" + sha(snap) + "\n")
        if state(w) is None:
            for ext in (".done", ".samples"):
                shutil.copy(live / (w + ext), out / "records")
        log("finish", w, v[0], stop, v[2])


for file in ["freeze/manifest.sha256", "runs/code.sha256"]:
    sp.run(["/usr/bin/shasum", "-a", "256", "-c", file], check=True, stdout=sp.DEVNULL)
if not (live / "start").exists():
    (live / "start").write_text(str(time.time()))
log("supervisor", os.getpid(), mem())
fail = set()
active = {}
waittime = 0
while True:
    for p, (words, t) in list(active.items()):
        if p.poll() is None:
            continue
        del active[p]
        if p.returncode:
            fail.update(words)
            log("ERROR", p.returncode, *words)
        else:
            accept(words, t)
    pending = {
        w: state(w)
        for w in db
        if w not in fail and all(w not in words for words, t in active.values())
    }
    pending = {w: t for w, t in pending.items() if t is not None}
    # No walk may continue beyond 4T until every first-stage outcome is recorded
    # and the middle snapshots have passed the independent endpoint checks.
    if not mid_checked.exists():
        pending={w:t for w,t in pending.items() if t < middle}
        if not active and not pending:
            if fail:
                raise RuntimeError(fail)
            log("4T checks",mem())
            sp.run([sys.executable,"-B","-u","runs/src/gate.py"],check=True)
            log("4T ready",mem())
            continue
    if not active and not pending:
        break
    limit = max(1, min(16, int(Path("work/workers").read_text())))
    if pending and len(active) < limit:
        t = min(pending.values())
        words = sorted(
            [w for w, v in pending.items() if v == t],
            key=lambda w: (-int(db[w]["area2"]), w),
        )
        level, used, free = mem()
        slots = limit - len(active)
        n = 1 if len(pending) <= slots or len(words) < 2 else 2
        if level == "1" and used < 36 and free > 145:
            chosen = [words[0]] if n == 1 else [words[0], words[-1]]
            active[run(chosen, t)] = (chosen, t)
            time.sleep(1.2)
            continue
        elif time.time() >= waittime:
            log("budget", len(active), level, used, free)
            waittime = time.time() + 100
    time.sleep(1.2)
if fail:
    raise RuntimeError(fail)
assert all(state(w) is None for w in db)
commit(out / "finished.utc", now() + "\n")
log("all complete")
