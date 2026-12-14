"""Submit precisely two CPU jobs at once. Test the twelve unclassified gap-two cases first."""

from pathlib import Path
import subprocess, csv, os, time, datetime, sys, fcntl, shutil, threading
from concurrent.futures import ThreadPoolExecutor

root = Path(__file__).resolve().parent.parent
d = root / "data"
out = Path(sys.argv[1]).resolve()
exe = Path(sys.argv[2]).resolve()
out.mkdir(parents=True, exist_ok=True)
lock = open(out / "queue.lock", "a")
fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)


def read(name):
    with (d / (name + ".csv")).open() as f:
        return list(csv.DictReader(f))


pr = threading.Lock()


def log(*s):
    with pr:
        print(datetime.datetime.now(datetime.timezone.utc).isoformat(), *s, flush=True)


todo = [r for r in read("two-minority-turns") if not int(r["in_138"])]
anchors = {r["rule"]: r for r in read("anchors")}
initial = [q["rule"] for q in todo if q["length"] == "12" and q["minority_gap"] == "2"]
rest = [
    q["rule"]
    for q in todo
    if q["rule"] not in initial and q["ledger_status"] == "finite"
]
large = [q["rule"] for q in todo if q["ledger_status"] == "excluded"]
known = [q["rule"] for q in todo if q["period"]]
assert [len(v) for v in (initial, rest, large, known)] == [12, 40, 10, 7]


def groups(seq):
    return [seq[j : j + 3] for j in range(0, len(seq), 3)]


first = groups(initial)
more = groups(rest)
plan = [[w] for w in known]
for j, s in enumerate(more):
    plan.append(s)
    if j < len(large):
        plan.append([large[j]])
assert len({w for g in first + plan for w in g}) == 69
file = out / "groups.txt"
file.write_text("".join(" ".join(g) + "\n" for g in first + plan if len(g) == 3))
os.environ["GROUPS_FILE"] = str(file)


def work(group):
    w = group[0]
    prefix = out / w
    if all((out / (x + ".done")).exists() for x in group):
        return
    while shutil.disk_usage(out).free < 240 * 2**30 or (
        sys.platform == "darwin"
        and subprocess.run(
            ["/usr/sbin/sysctl", "-n", "kern.memorystatus_vm_pressure_level"],
            capture_output=True,
            text=True,
        ).stdout.strip()
        in ("2", "4")
    ):
        time.sleep(20)
    if len(group) == 3:
        assert all(anchors[v]["clock"] == "100000000" for v in group)
    started = time.monotonic()
    log("start", *group)
    with (out / (w + ".log")).open("a") as f:
        q = subprocess.run(
            [exe, w, prefix, "100000000000", "5500", anchors[w]["clock"]],
            stdout=f,
            stderr=f,
        )
    assert not q.returncode, (w, q.returncode)
    for v in group:
        log(
            "done",
            v,
            round(time.monotonic() - started, 2),
            (out / (v + ".done")).read_text().replace("\n", " "),
        )


with ThreadPoolExecutor(2) as pool:
    for jobs, name in [(first, "twelve"), (plan, "remaining")]:
        list(pool.map(work, jobs))
        log("finished", name)
